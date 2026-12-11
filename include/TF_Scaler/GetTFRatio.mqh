//+------------------------------------------------------------------+
//|  GetTFRatio.mqh                                                  |
//|  Atomic Function - Pilar 2: TF_Scaler (TF_Ratio)                 |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_TF_RATIO_MQH__
#define __GET_TF_RATIO_MQH__

//+------------------------------------------------------------------+
//| Hitung rasio timeframe aktif terhadap baseline M5 (300 detik)    |
//|                                                                  |
//| Formula:                                                         |
//|   TF_Ratio = Detik(TF_aktif) / 300                               |
//|                                                                  |
//| Contoh:                                                          |
//|   M1  -> 60/300  = 0.20                                          |
//|   M5  -> 300/300 = 1.00 (baseline)                               |
//|   M15 -> 900/300 = 3.00                                          |
//|   H1  -> 3600/300 = 12.00                                        |
//|   H4  -> 14400/300 = 48.00                                       |
//+------------------------------------------------------------------+
double GetTFRatio(const ENUM_TIMEFRAMES timeframe)
{
   const int seconds = PeriodSeconds(timeframe);
   if(seconds <= 0) return(1.0); // Fallback ke baseline M5

   const double tfRatio = (double)seconds / 300.0;

   if(tfRatio <= 0.0) return(1.0);

   return(tfRatio);
}

#endif // __GET_TF_RATIO_MQH__
