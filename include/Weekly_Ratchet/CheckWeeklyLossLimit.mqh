//+------------------------------------------------------------------+
//|  CheckWeeklyLossLimit.mqh                                        |
//|  Atomic Function - Pilar 6: Weekly Ratchet (Loss Limit Detector) |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CHECK_WEEKLY_LOSS_LIMIT_MQH__
#define __CHECK_WEEKLY_LOSS_LIMIT_MQH__

//+------------------------------------------------------------------+
//| Deteksi apakah kerugian mingguan mencapai batas maksimal         |
//|                                                                  |
//| Aturan:                                                          |
//|   Jika kerugian mingguan menyentuh -InpMaxRugiMingguPct (-6%),   |
//|   bot berhenti total hingga Senin berikutnya.                    |
//|                                                                  |
//| Mengapa?                                                         |
//|   - Mencegah recovery revenge trading setelah loss beruntun.     |
//|   - Melindungi sisa modal dari fat-tail event.                  |
//|   - Memberi jeda psikologis mingguan untuk evaluasi.             |
//|                                                                  |
//| Parameter:                                                       |
//|   equitySenin     - equity USD pada Senin 00:00                  |
//|   equitySekarang  - equity USD real-time                         |
//|   maxRugiPct      - batas rugi mingguan (%) mis. 6.0             |
//|                                                                  |
//| Return: TRUE = batas rugi tersentuh, bot harus berhenti          |
//+------------------------------------------------------------------+
bool CheckWeeklyLossLimit(const double equitySenin,
                          const double equitySekarang,
                          const double maxRugiPct)
{
   if(equitySenin <= 0.0) return(false);
   if(maxRugiPct <= 0.0)  return(false);

   // Hitung persen perubahan mingguan
   const double weeklyPct = ((equitySekarang - equitySenin) / equitySenin) * 100.0;

   // Jika kerugian >= batas maksimal mingguan (negatif)
   if(weeklyPct <= -maxRugiPct) return(true);

   return(false);
}

#endif // __CHECK_WEEKLY_LOSS_LIMIT_MQH__
