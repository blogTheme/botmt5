//+------------------------------------------------------------------+
//|  CalcNetExpectancy.mqh                                           |
//|  Atomic Function - Pilar 0: Fondasi Net Mathematical Expectancy  |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CALC_NET_EXPECTANCY_MQH__
#define __CALC_NET_EXPECTANCY_MQH__

//+------------------------------------------------------------------+
//| Hitung E_net = (W * R_win) - (L * R_loss) - (C_broker / UnitR)   |
//|                                                                  |
//| Parameter:                                                       |
//|   winProb       - Probabilitas menang W (0.0 - 1.0)              |
//|   avgWinR       - Rata-rata profit dalam satuan R (R_win)        |
//|   avgLossR      - Rata-rata rugi dalam satuan R (R_loss)         |
//|   brokerCostUSD - Total biaya aktual broker per 1R dalam USD     |
//|   unitRiskUSD   - Nilai dolar 1 unit risiko (1R)                 |
//|                                                                  |
//| Return: E_net > 0 berarti sistem memiliki ekspektasi positif     |
//|         setelah dipotong seluruh biaya broker.                   |
//+------------------------------------------------------------------+
double CalcNetExpectancy(const double winProb,
                         const double avgWinR,
                         const double avgLossR,
                         const double brokerCostUSD,
                         const double unitRiskUSD)
{
   // Validasi input dasar - hindari divide by zero
   if(unitRiskUSD <= 0.0) return(0.0);
   if(winProb < 0.0 || winProb > 1.0) return(0.0);

   // Probabilitas rugi adalah komplemen dari probabilitas menang
   const double lossProb = 1.0 - winProb;

   // Komponen ekspektasi kotor (gross)
   const double grossExpectancy = (winProb * avgWinR) - (lossProb * avgLossR);

   // Komponen biaya broker dikonversi ke satuan R
   const double brokerCostInR = brokerCostUSD / unitRiskUSD;

   // Ekspektasi bersih setelah dipotong seluruh biaya aktual broker
   const double netExpectancy = grossExpectancy - brokerCostInR;

   return(netExpectancy);
}

#endif // __CALC_NET_EXPECTANCY_MQH__
