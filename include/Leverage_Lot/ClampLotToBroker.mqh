//+------------------------------------------------------------------+
//|  ClampLotToBroker.mqh                                            |
//|  Atomic Function - Pilar 4: Leverage & Lot (Volume Min/Max)      |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CLAMP_LOT_TO_BROKER_MQH__
#define __CLAMP_LOT_TO_BROKER_MQH__

//+------------------------------------------------------------------+
//| Clamp lot ke batas [VolumeMin, VolumeMax] broker                 |
//|                                                                  |
//| Formula:                                                         |
//|   Lot_Clamped = max(VolumeMin, min(VolumeMax, lotInput))         |
//|                                                                  |
//| Auto-adaptif terhadap spesifikasi broker:                        |
//|   VolumeMin = 0.01 (Standard), 0.001 (Cent), 1.0 (Indeks CFD)   |
//|   VolumeMax = 50.0, 100.0, 1000.0 (variasi antar broker)         |
//|                                                                  |
//| Mengapa clamp dulu sebelum MarginCap?                            |
//|   - Clamp memastikan lot yang dikembalikan valid secara spesifik |
//|     broker.                                                      |
//|   - MarginCap dipisah ke fungsi terpisah (CalcMarginCapLot)      |
//|     untuk atomicity.                                              |
//+------------------------------------------------------------------+
double ClampLotToBroker(const double lotInput,
                        const double volumeMin,
                        const double volumeMax)
{
   if(volumeMin <= 0.0) return(0.0);
   if(volumeMax <= 0.0) return(0.0);
   if(volumeMin > volumeMax) return(volumeMin);

   // Clamp ke [VolumeMin, VolumeMax]
   const double clampedLot = MathMin(volumeMax, MathMax(volumeMin, lotInput));

   if(clampedLot <= 0.0) return(volumeMin);

   return(clampedLot);
}

#endif // __CLAMP_LOT_TO_BROKER_MQH__
