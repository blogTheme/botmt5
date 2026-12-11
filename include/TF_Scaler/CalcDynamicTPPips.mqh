//+------------------------------------------------------------------+
//|  CalcDynamicTPPips.mqh                                           |
//|  Atomic Function - Pilar 2: TF_Scaler (TP_pips Dinamis)          |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CALC_DYNAMIC_TP_PIPS_MQH__
#define __CALC_DYNAMIC_TP_PIPS_MQH__

//+------------------------------------------------------------------+
//| Hitung TP_pips dinamis dengan penambahan biaya broker            |
//|                                                                  |
//| Formula:                                                         |
//|   TP_pips = (1.6 * SL_pips) + C_pips                             |
//|                                                                  |
//| Penjelasan:                                                      |
//|   - Rasio Reward-to-Risk kotor = 1.6 : 1                        |
//|   - Penambahan +C_pips menjamin rasio Reward-to-Risk BERSIH      |
//|     tetap 1.6 : 1 setelah dipotong seluruh biaya broker.         |
//|   - Tanpa +C_pips, scalping 8 pips kehilangan ~27.5% profit      |
//|     di tangan broker (biaya $22/lot = 2.2 pips).                 |
//+------------------------------------------------------------------+
double CalcDynamicTPPips(const double slPips,
                         const double brokerCostPips)
{
   if(slPips <= 0.0) return(0.0);

   // Rasio RR kotor 1.6, ditambah kompensasi biaya broker
   const double tpPips = (1.6 * slPips) + brokerCostPips;

   if(tpPips <= 0.0) return(0.0);

   return(tpPips);
}

#endif // __CALC_DYNAMIC_TP_PIPS_MQH__
