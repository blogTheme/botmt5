//+------------------------------------------------------------------+
//|  GetSLMultiplier.mqh                                             |
//|  Atomic Function - Pilar 2: TF_Scaler (Multiplier SL Logaritmik) |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_SL_MULTIPLIER_MQH__
#define __GET_SL_MULTIPLIER_MQH__

//+------------------------------------------------------------------+
//| Hitung multiplier SL berbasis skala logaritmik timeframe         |
//|                                                                  |
//| Formula:                                                         |
//|   multSL = max(1.2, 1.4 + 0.15 * ln(max(0.2, TF_Ratio)))         |
//|                                                                  |
//| Penjelasan:                                                      |
//|   - Skala logaritmik: TF besar (H1/H4) butuh SL lebih lebar      |
//|     karena noise proporsional terhadap akar kuadrat waktu.       |
//|   - Floor 1.2: mencegah multiplier terlalu sempit di TF rendah.  |
//|   - Floor 0.2 pada TF_Ratio: hindari ln(0) atau ln(negatif).     |
//+------------------------------------------------------------------+
double GetSLMultiplier(const double tfRatio)
{
   // Floor rasio pada 0.2 untuk mencegah ln() tak terdefinisi
   const double safeRatio = MathMax(0.2, tfRatio);

   // Multiplier logaritmik: 1.4 + 0.15 * ln(TF_Ratio)
   const double rawMultiplier = 1.4 + (0.15 * MathLog(safeRatio));

   // Floor absolut 1.2 - jangan pernah lebih sempit dari ini
   const double finalMultiplier = MathMax(1.2, rawMultiplier);

   return(finalMultiplier);
}

#endif // __GET_SL_MULTIPLIER_MQH__
