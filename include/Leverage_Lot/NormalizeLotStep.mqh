//+------------------------------------------------------------------+
//|  NormalizeLotStep.mqh                                            |
//|  Atomic Function - Pilar 4: Leverage & Lot (VolumeStep)          |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __NORMALIZE_LOT_STEP_MQH__
#define __NORMALIZE_LOT_STEP_MQH__

//+------------------------------------------------------------------+
//| Normalisasi lot ke kelipatan VolumeStep broker                   |
//|                                                                  |
//| Formula:                                                         |
//|   Lot_Stepped = floor(Lot_Base / VolumeStep) * VolumeStep         |
//|                                                                  |
//| Mengapa floor (bukan round)?                                     |
//|   - floor memastikan lot tidak melebihi risiko yang ditetapkan.  |
//|   - round dapat membulatkan ke atas -> risiko sedikit melebihi.  |
//|                                                                  |
//| Contoh adaptasi broker:                                          |
//|   VolumeStep = 0.01 (Standard broker)                            |
//|   VolumeStep = 0.10 (Some ECN / prop)                            |
//|   VolumeStep = 0.001 (Cent broker)                               |
//+------------------------------------------------------------------+
double NormalizeLotStep(const double lotBase, const double volumeStep)
{
   if(volumeStep <= 0.0) return(lotBase);
   if(lotBase <= 0.0)    return(0.0);

   // Pembulatan ke bawah ke kelipatan step broker
   const double steppedLot = MathFloor(lotBase / volumeStep) * volumeStep;

   if(steppedLot <= 0.0) return(0.0);

   // Normalisasi ke 2 desimal (standar broker) untuk hindari float noise
   const double normalizedLot = NormalizeDouble(steppedLot, 2);

   return(normalizedLot);
}

#endif // __NORMALIZE_LOT_STEP_MQH__
