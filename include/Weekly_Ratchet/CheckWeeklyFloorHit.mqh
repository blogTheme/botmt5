//+------------------------------------------------------------------+
//|  CheckWeeklyFloorHit.mqh                                         |
//|  Atomic Function - Pilar 6: Weekly Ratchet (Floor Hit Detector)  |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CHECK_WEEKLY_FLOOR_HIT_MQH__
#define __CHECK_WEEKLY_FLOOR_HIT_MQH__

//+------------------------------------------------------------------+
//| Deteksi apakah profit mingguan menyentuh lantai 75% dari puncak  |
//|                                                                  |
//| Aturan Weekly Equity Ratchet:                                    |
//|   1. Jika pertumbuhan mingguan mencapai target (+8%), aktifkan   |
//|      Kunci Lantai 75% dari puncak profit mingguan.               |
//|   2. Jika fluktuasi pasar menurunkan profit hingga menyentuh     |
//|      lantai 75% -> bot STOP TOTAL hingga Senin berikutnya.       |
//|                                                                  |
//| Parameter:                                                       |
//|   equitySenin    - equity USD pada Senin 00:00                   |
//|   equitySekarang - equity USD real-time                          |
//|   peakEquity     - equity puncak mingguan (highest sejak Senin)  |
//|   targetPct      - target profit mingguan (%) mis. 8.0           |
//|                                                                  |
//| Return: TRUE = lantai tersentuh, bot harus berhenti              |
//+------------------------------------------------------------------+
bool CheckWeeklyFloorHit(const double equitySenin,
                         const double equitySekarang,
                         const double peakEquity,
                         const double targetPct)
{
   if(equitySenin <= 0.0) return(false);

   // Pertumbuhan mingguan dalam persen
   const double weeklyPct = ((equitySekarang - equitySenin) / equitySenin) * 100.0;

   // Cek apakah target mingguan sudah tercapai
   if(weeklyPct < targetPct) return(false);

   // Hitung lantai 75% dari puncak profit
   // peakProfit = peakEquity - equitySenin
   // floor75 = equitySenin + (peakProfit * 0.75)
   if(peakEquity <= equitySenin) return(false);

   const double peakProfit = peakEquity - equitySenin;
   const double floorEquity = equitySenin + (peakProfit * 0.75);

   // Jika equity saat ini turun ke atau di bawah lantai 75%
   if(equitySekarang <= floorEquity) return(true);

   return(false);
}

#endif // __CHECK_WEEKLY_FLOOR_HIT_MQH__
