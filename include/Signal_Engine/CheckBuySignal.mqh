//+------------------------------------------------------------------+
//|  CheckBuySignal.mqh                                              |
//|  Atomic Function - Pilar 5: Signal_Engine (Pemicu BUY)           |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CHECK_BUY_SIGNAL_MQH__
#define __CHECK_BUY_SIGNAL_MQH__

//+------------------------------------------------------------------+
//| Evaluasi pemicu BUY (Breakout Pullback Bullish)                  |
//|                                                                  |
//| Kondisi wajib (semua TRUE):                                      |
//|   1. GerbangBrokerDanPasar = TRUE                                |
//|   2. Close[HTF] > EMA50[HTF]   (trend naik di HTF)              |
//|   3. ADX14[HTF] >= 20          (trend cukup kuat)               |
//|   4. Close[2] < Open[2]        (bar 2 bearish - pullback)       |
//|   5. Low[2]   > Low[3]         (higher low - struktur naik)     |
//|   6. Close[1] > High[2]        (breakout ke atas - entry)       |
//|                                                                  |
//| Index convention: bar 1 = bar terakhir selesai, bar 0 = current. |
//+------------------------------------------------------------------+
bool CheckBuySignal(const string            symbolName,
                    const ENUM_TIMEFRAMES   ltf,
                    const ENUM_TIMEFRAMES   htf,
                    const bool              brokerMarketGateOK)
{
   // Gerbang pasar & broker wajib lewat dulu
   if(!brokerMarketGateOK) return(false);

   // Handle EMA50 di HTF
   const int emaHandle = iMA(symbolName, htf, 50, 0, MODE_EMA, PRICE_CLOSE);
   if(emaHandle == INVALID_HANDLE) return(false);

   double ema50HTF[1];
   if(CopyBuffer(emaHandle, 0, 1, 1, ema50HTF) < 1) return(false);
   IndicatorRelease(emaHandle);

   // Handle ADX14 di HTF
   const int adxHandle = iADX(symbolName, htf, 14);
   if(adxHandle == INVALID_HANDLE) return(false);

   double adxMain[1];
   if(CopyBuffer(adxHandle, 0, 1, 1, adxMain) < 1) return(false);
   IndicatorRelease(adxHandle);

   // Kondisi trend HTF
   const double closeHTF = iClose(symbolName, htf, 1);
   if(closeHTF <= ema50HTF[0])      return(false); // close HTF harus di atas EMA50
   if(adxMain[0] < 20.0)             return(false); // ADX minimal 20

   // Pola LTF: Pullback bullish breakout
   const double close2 = iClose(symbolName, ltf, 2);
   const double open2  = iOpen(symbolName, ltf, 2);
   const double low2   = iLow(symbolName, ltf, 2);
   const double low3   = iLow(symbolName, ltf, 3);
   const double close1 = iClose(symbolName, ltf, 1);
   const double high2  = iHigh(symbolName, ltf, 2);

   if(close2 >= open2)   return(false); // bar 2 harus bearish (pullback)
   if(low2 <= low3)      return(false); // struktur higher low
   if(close1 <= high2)   return(false); // close 1 harus breakout high 2

   return(true);
}

#endif // __CHECK_BUY_SIGNAL_MQH__
