//+------------------------------------------------------------------+
//|  CalcDynamicSLPips.mqh                                           |
//|  Atomic Function - Pilar 2: TF_Scaler (SL_pips Dinamis)          |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CALC_DYNAMIC_SL_PIPS_MQH__
#define __CALC_DYNAMIC_SL_PIPS_MQH__

//+------------------------------------------------------------------+
//| Hitung SL_pips dinamis dengan dua constraint simultaneous:       |
//|                                                                  |
//| Formula:                                                         |
//|   SL_pips = max(3.0 * C_pips, ATR_pips * multSL)                 |
//|                                                                  |
//| Constraint 1 (Floor Biaya):                                      |
//|   SL minimal 3x biaya broker - mencegah kekalahan oleh noise     |
//|   bid-ask yang secara statistik pasti kalah.                     |
//|                                                                  |
//| Constraint 2 (Volatilitas TF):                                   |
//|   SL mengikuti ATR(14) timeframe aktif dikalikan multiplier      |
//|   logaritmik TF_Ratio.                                           |
//+------------------------------------------------------------------+
double CalcDynamicSLPips(const double brokerCostPips,
                         const double atrValuePrice,
                         const double pipSize,
                         const double slMultiplier)
{
   if(pipSize <= 0.0) return(0.0);
   if(atrValuePrice <= 0.0) return(0.0);

   // Konversi ATR dari harga ke Pip
   const double atrPips = atrValuePrice / pipSize;

   // Constraint 1: floor 3x biaya broker
   const double costFloor = 3.0 * brokerCostPips;

   // Constraint 2: ATR * multiplier TF
   const double atrScaled = atrPips * slMultiplier;

   // Ambil yang lebih besar - keduanya wajib dipenuhi
   const double slPips = MathMax(costFloor, atrScaled);

   if(slPips <= 0.0) return(0.0);

   return(slPips);
}

#endif // __CALC_DYNAMIC_SL_PIPS_MQH__
