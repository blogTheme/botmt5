//+------------------------------------------------------------------+
//|                                            AtomicUniversalBot.mq5|
//|                                  Multi-Broker Adaptive EA Engine |
//|  6 Pilar Atomic: Broker Normalizer + TF Scaler + Equity Risk    |
//|  Decay + Leverage Lot + Signal Engine + Weekly Ratchet           |
//|                                                                  |
//|  ORCHESTRATOR ONLY - tidak ada definisi fungsi di sini.          |
//|  Setiap fungsi atomic di-import dari 1 file .mqh terpisah.       |
//+------------------------------------------------------------------+
#property copyright "Atomic Trading Engine"
#property version   "1.00"
#property strict

//==== Pilar 0: Fondasi ============================================
#include <Foundation\CalcNetExpectancy.mqh>

//==== Pilar 1: Broker Normalizer ==================================
#include <Broker_Normalizer\GetBrokerPipSize.mqh>
#include <Broker_Normalizer\GetBrokerPipValue.mqh>
#include <Broker_Normalizer\GetBrokerSpreadPips.mqh>
#include <Broker_Normalizer\GetBrokerCommissionPips.mqh>
#include <Broker_Normalizer\GetBrokerTotalCostPips.mqh>

//==== Pilar 2: TF Scaler ==========================================
#include <TF_Scaler\GetTFRatio.mqh>
#include <TF_Scaler\GetSLMultiplier.mqh>
#include <TF_Scaler\CalcDynamicSLPips.mqh>
#include <TF_Scaler\CalcDynamicTPPips.mqh>

//==== Pilar 3: Equity Risk Decay ==================================
#include <Equity_Risk_Decay\GetEquityRiskPct.mqh>

//==== Pilar 4: Leverage & Dual-Mode Lot ===========================
#include <Leverage_Lot\CalcRiskBaseLot.mqh>
#include <Leverage_Lot\CalcMarginCapLot.mqh>
#include <Leverage_Lot\NormalizeLotStep.mqh>
#include <Leverage_Lot\ClampLotToBroker.mqh>

//==== Pilar 5: Signal Engine ======================================
#include <Signal_Engine\CalcKaufmanER.mqh>
#include <Signal_Engine\CheckBrokerMarketGate.mqh>
#include <Signal_Engine\ResolveHTF.mqh>
#include <Signal_Engine\CheckBuySignal.mqh>
#include <Signal_Engine\CheckSellSignal.mqh>

//==== Pilar 6: Weekly Ratchet & Asymmetric Exit ===================
#include <Weekly_Ratchet\CheckTimeDecayCut.mqh>
#include <Weekly_Ratchet\CalcBreakEvenSL.mqh>
#include <Weekly_Ratchet\GetMondayEquity.mqh>
#include <Weekly_Ratchet\CheckWeeklyFloorHit.mqh>
#include <Weekly_Ratchet\CheckWeeklyLossLimit.mqh>

//+------------------------------------------------------------------+
//| INPUT PARAMETERS                                                 |
//+------------------------------------------------------------------+
enum ENUM_MODE_LOT { LOT_FIXED = 0, LOT_DINAMIS = 1 };

input ENUM_MODE_LOT InpModeLot          = LOT_DINAMIS; // Mode Lot: Fixed atau Dinamis
input double        InpFixedLot         = 0.01;        // Ukuran Lot Jika Mode Fixed
input double        InpKomisiPerLotUSD  = 0.0;         // Komisi Broker RT per 1.0 Lot (cadangan)
input double        InpBufferSlipPips   = 0.3;         // Buffer Slippage (Pips)
input double        InpTargetMingguPct  = 8.0;         // Target Aktifkan Pengunci Profit Mingguan (%)
input double        InpMaxRugiMingguPct = 6.0;         // Batas Rugi Maksimal Mingguan (%)
input int           InpMagicNumber      = 91207;       // Magic Number EA

//+------------------------------------------------------------------+
//| STATE GLOBAL EA (bukan fungsi, hanya state)                      |
//+------------------------------------------------------------------+
datetime g_lastBarTime   = 0;
datetime g_weekStartTime = 0;
double   g_peakWeeklyEquity = 0.0;
bool     g_weeklyHalt       = false;
int      g_barsSinceOpen    = 0;
ulong    g_openTicket       = 0;

//+------------------------------------------------------------------+
//| Helper: deteksi bar baru (bukan fungsi atomic, util internal)    |
//+------------------------------------------------------------------+
bool IsNewBar()
{
   const datetime currentBarTime = iTime(_Symbol, _Period, 0);
   if(currentBarTime == g_lastBarTime) return(false);
   g_lastBarTime = currentBarTime;
   return(true);
}

//+------------------------------------------------------------------+
//| Helper: deteksi minggu baru (Senin 00:00)                        |
//+------------------------------------------------------------------+
bool IsWeekStart()
{
   const MqlDateTime now;
   TimeToStruct(TimeCurrent(), now);
   // Senin = day_of_week 1, jam 00:00 - 00:05 toleransi
   if(now.day_of_week != 1) return(false);
   if(now.hour != 0)        return(false);
   if(now.min > 5)          return(false);
   return(true);
}

//+------------------------------------------------------------------+
//| Helper: deteksi bar open pertama setelah entry                   |
//+------------------------------------------------------------------+
void UpdateBarsSinceOpen()
{
   if(PositionsTotal() == 0)
   {
      g_openTicket    = 0;
      g_barsSinceOpen = 0;
      return;
   }

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      const ulong ticket = PositionGetTicket(i);
      if(PositionSelectByTicket(ticket))
      {
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
         {
            g_openTicket = ticket;
            return;
         }
      }
   }
   g_openTicket = 0;
}

//+------------------------------------------------------------------+
//| Helper: hitung ATR(14) untuk timeframe aktif                     |
//+------------------------------------------------------------------+
double GetATR14()
{
   const int atrHandle = iATR(_Symbol, _Period, 14);
   if(atrHandle == INVALID_HANDLE) return(0.0);

   double atrValue[1];
   if(CopyBuffer(atrHandle, 0, 1, 1, atrValue) < 1)
   {
      IndicatorRelease(atrHandle);
      return(0.0);
   }

   IndicatorRelease(atrHandle);
   return(atrValue[0]);
}

//+------------------------------------------------------------------+
//| Expert initialization                                            |
//+------------------------------------------------------------------+
int OnInit()
{
   Print("[ATOMIC] Universal Trading Engine initialized on ", _Symbol);
   Print("[ATOMIC] Mode Lot: ", (InpModeLot == LOT_FIXED ? "FIXED" : "DINAMIS"));
   Print("[ATOMIC] Komisi Cadangan: $", InpKomisiPerLotUSD, "/lot");
   Print("[ATOMIC] Target Mingguan: +", InpTargetMingguPct, "%");
   Print("[ATOMIC] Batas Rugi Mingguan: -", InpMaxRugiMingguPct, "%");

   // Inisialisasi Weekly Equity baseline
   const bool weekStart = IsWeekStart();
   const double mondayEquity = GetMondayEquity(weekStart);
   g_peakWeeklyEquity = mondayEquity;

   Print("[ATOMIC] Monday Equity baseline: $", mondayEquity);
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization                                          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   Print("[ATOMIC] Engine deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick handler - ORCHESTRATOR                               |
//| Memanggil fungsi-fungsi atomic secara berurutan tanpa           |
//| mendefinisikan ulang apapun.                                     |
//+------------------------------------------------------------------+
void OnTick()
{
   // === TAHAP 0: Cek Weekly Ratchet & Halt ===
   const bool newWeek = IsWeekStart();
   if(newWeek)
   {
      g_weeklyHalt = false;
      g_peakWeeklyEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   }

   const double equitySenin    = GetMondayEquity(newWeek);
   const double equitySekarang = AccountInfoDouble(ACCOUNT_EQUITY);

   // Update peak equity mingguan
   if(equitySekarang > g_peakWeeklyEquity)
      g_peakWeeklyEquity = equitySekarang;

   // Cek batas rugi mingguan -> halt
   if(CheckWeeklyLossLimit(equitySenin, equitySekarang, InpMaxRugiMingguPct))
   {
      if(!g_weeklyHalt) Print("[ATOMIC] Weekly Loss Limit hit (-", InpMaxRugiMingguPct, "%). Halt until Monday.");
      g_weeklyHalt = true;
   }

   // Cek floor hit -> halt
   if(CheckWeeklyFloorHit(equitySenin, equitySekarang, g_peakWeeklyEquity, InpTargetMingguPct))
   {
      if(!g_weeklyHalt) Print("[ATOMIC] Weekly Floor 75% hit. Halt until Monday.");
      g_weeklyHalt = true;
   }

   if(g_weeklyHalt) return;

   // === TAHAP 1: Manajemen posisi terbuka ===
   if(IsNewBar())
   {
      UpdateBarsSinceOpen();
      if(g_openTicket != 0) g_barsSinceOpen++;
   }

   // Cek Time-Decay Cut
   if(g_openTicket != 0)
   {
      if(PositionSelectByTicket(g_openTicket))
      {
         const double netProfit = PositionGetDouble(POSITION_PROFIT)
                                + PositionGetDouble(POSITION_SWAP)
                                - PositionGetDouble(POSITION_COMMISSION);
         if(CheckTimeDecayCut(g_barsSinceOpen, netProfit))
         {
            Print("[ATOMIC] Time-Decay Cut triggered. Closing position #", g_openTicket);
            MqlTradeRequest req;  MqlTradeResult res;
            ZeroMemory(req);      ZeroMemory(res);
            req.action    = TRADE_ACTION_DEAL;
            req.position  = g_openTicket;
            req.symbol    = _Symbol;
            req.volume    = PositionGetDouble(POSITION_VOLUME);
            req.deviation = 10;
            req.magic     = InpMagicNumber;
            req.type      = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY)
                            ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
            req.price     = (req.type == ORDER_TYPE_SELL)
                            ? SymbolInfoDouble(_Symbol, SYMBOL_BID)
                            : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
            OrderSend(req, res);
         }
      }
   }

   // === TAHAP 2: Tidak ada posisi -> evaluasi entry ===
   if(g_openTicket != 0) return;
   if(!IsNewBar())       return;

   // Pilar 1: Hitung Broker Normalizer (3 konstanta fisik)
   const double pipSize = GetBrokerPipSize(_Symbol);
   const double pipVal  = GetBrokerPipValue(_Symbol, pipSize);
   const double spreadPips   = GetBrokerSpreadPips(_Symbol, pipSize);
   const double commissionPips = GetBrokerCommissionPips(InpKomisiPerLotUSD, pipVal);
   const double costPips = GetBrokerTotalCostPips(spreadPips, commissionPips, InpBufferSlipPips);

   if(pipSize <= 0.0 || pipVal <= 0.0 || costPips <= 0.0) return;

   // ATR(14) timeframe aktif
   const double atrValue = GetATR14();
   if(atrValue <= 0.0) return;

   // Pilar 5a: Hitung Kaufman ER
   const double efficiencyRatio = CalcKaufmanER(_Symbol, _Period);

   // Pilar 5b: Cek Gerbang Broker & Pasar
   const double currentHigh = iHigh(_Symbol, _Period, 0);
   const double currentLow  = iLow(_Symbol,  _Period, 0);
   const bool gateOK = CheckBrokerMarketGate(efficiencyRatio, costPips, atrValue,
                                             pipSize, currentHigh, currentLow);
   if(!gateOK) return;

   // Pilar 5c: Resolve HTF otomatis
   const ENUM_TIMEFRAMES htf = ResolveHTF(_Period);

   // Pilar 5d: Cek sinyal BUY/SELL
   const bool buySignal  = CheckBuySignal(_Symbol,  _Period, htf, gateOK);
   const bool sellSignal = CheckSellSignal(_Symbol, _Period, htf, gateOK);

   if(!buySignal && !sellSignal) return;

   // Pilar 2: TF Scaler - hitung SL & TP dinamis
   const double tfRatio      = GetTFRatio(_Period);
   const double slMultiplier = GetSLMultiplier(tfRatio);
   const double slPips       = CalcDynamicSLPips(costPips, atrValue, pipSize, slMultiplier);
   const double tpPips       = CalcDynamicTPPips(slPips, costPips);

   if(slPips <= 0.0 || tpPips <= 0.0) return;

   // Pilar 3: Equity Risk Decay
   const double riskPct = GetEquityRiskPct(equitySekarang);

   // Tentukan arah & harga entry
   const ENUM_ORDER_TYPE orderType = buySignal ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   const double entryPrice = (orderType == ORDER_TYPE_BUY)
                            ? SymbolInfoDouble(_Symbol, SYMBOL_ASK)
                            : SymbolInfoDouble(_Symbol, SYMBOL_BID);

   // Pilar 4a: Hitung Lot_Base (Fixed atau Dinamis)
   double lotBase = InpFixedLot;
   if(InpModeLot == LOT_DINAMIS)
      lotBase = CalcRiskBaseLot(equitySekarang, riskPct, slPips, pipVal);

   if(lotBase <= 0.0) return;

   // Pilar 4b: Normalisasi Step
   const double stepLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double lotStepped = NormalizeLotStep(lotBase, stepLot);

   // Pilar 4c: Clamp ke [VolumeMin, VolumeMax]
   const double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   const double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotClamped = ClampLotToBroker(lotStepped, minLot, maxLot);

   // Pilar 4d: Plafon Leverage (30% Free Margin)
   const double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   const double marginCap = CalcMarginCapLot(orderType, _Symbol, entryPrice, freeMargin);
   if(marginCap > 0.0 && lotClamped > marginCap)
      lotClamped = ClampLotToBroker(NormalizeLotStep(marginCap, stepLot), minLot, maxLot);

   if(lotClamped < minLot) return;

   // Hitung SL & TP dalam harga
   const int    digits  = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   const double slPrice = (orderType == ORDER_TYPE_BUY)
                          ? entryPrice - (slPips * pipSize)
                          : entryPrice + (slPips * pipSize);
   const double tpPrice = (orderType == ORDER_TYPE_BUY)
                          ? entryPrice + (tpPips * pipSize)
                          : entryPrice - (tpPips * pipSize);

   // Eksekusi order
   MqlTradeRequest request; MqlTradeResult result;
   ZeroMemory(request);     ZeroMemory(result);

   request.action       = TRADE_ACTION_DEAL;
   request.symbol       = _Symbol;
   request.volume       = NormalizeDouble(lotClamped, 2);
   request.type         = orderType;
   request.price        = entryPrice;
   request.sl           = NormalizeDouble(slPrice, digits);
   request.tp           = NormalizeDouble(tpPrice, digits);
   request.deviation    = 10;
   request.magic        = InpMagicNumber;
   request.type_filling = ORDER_FILLING_FOK;

   if(OrderSend(request, result))
   {
      if(result.retcode == TRADE_RETCODE_DONE || result.retcode == TRADE_RETCODE_PLACED)
      {
         g_openTicket = result.order;
         g_barsSinceOpen = 0;
         Print("[ATOMIC] ", (orderType == ORDER_TYPE_BUY ? "BUY" : "SELL"),
               " ", lotClamped, " lot @ ", entryPrice,
               " SL=", slPips, "pips TP=", tpPips, "pips",
               " Cost=", costPips, "pips ER=", efficiencyRatio);
      }
   }
}
//+------------------------------------------------------------------+
