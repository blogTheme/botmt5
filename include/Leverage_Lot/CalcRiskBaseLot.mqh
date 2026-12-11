//+------------------------------------------------------------------+
//|  CalcRiskBaseLot.mqh                                             |
//|  Atomic Function - Pilar 4: Leverage & Lot (Lot_Base Dinamis)    |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CALC_RISK_BASE_LOT_MQH__
#define __CALC_RISK_BASE_LOT_MQH__

//+------------------------------------------------------------------+
//| Hitung Lot_Base berbasis risiko (Mode DINAMIS)                   |
//|                                                                  |
//| Formula:                                                         |
//|   Lot_Base = (Equity * R_%) / (SL_pips * V_pip)                  |
//|                                                                  |
//| Penjelasan:                                                      |
//|   - maxLossUSD = Equity * R_%  (dolar yang siap dirisikokan)     |
//|   - Lot = maxLossUSD / (SL_pips * V_pip)  (1 lot = V_pip/pip)    |
//|                                                                  |
//| Auto-adaptif terhadap modal mikro hingga institusional:          |
//|   $30 @ 3% R, SL 9 pips, V_pip $10 -> Lot = 0.01                 |
//|   $25,000 @ 0.75% R, SL 200 pips -> Lot = 0.94                   |
//+------------------------------------------------------------------+
double CalcRiskBaseLot(const double equityUSD,
                       const double riskPct,
                       const double slPips,
                       const double pipValuePerLot)
{
   if(slPips <= 0.0)        return(0.0);
   if(pipValuePerLot <= 0.0) return(0.0);
   if(equityUSD <= 0.0)     return(0.0);
   if(riskPct <= 0.0)       return(0.0);

   // Dolar maksimal yang siap dirisikokan per transaksi
   const double maxLossUSD = equityUSD * riskPct;

   // Lot berbasis risiko: 1 lot kehilangan (SL_pips * V_pip) USD
   const double lotBase = maxLossUSD / (slPips * pipValuePerLot);

   if(lotBase <= 0.0) return(0.0);

   return(lotBase);
}

#endif // __CALC_RISK_BASE_LOT_MQH__
