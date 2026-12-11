//+------------------------------------------------------------------+
//|  CheckTimeDecayCut.mqh                                           |
//|  Atomic Function - Pilar 6: Asymmetric Exit (Time-Decay Cut)     |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CHECK_TIME_DECAY_CUT_MQH__
#define __CHECK_TIME_DECAY_CUT_MQH__

//+------------------------------------------------------------------+
//| Evaluasi pemotong rugi peluruhan waktu (Time-Decay Cut)          |
//|                                                                  |
//| Aturan:                                                          |
//|   Jika pada penutupan batang ke-2 setelah order terbuka posisi   |
//|   masih negatif (Profit_net <= 0), tutup paksa seketika.         |
//|                                                                  |
//| Mengapa?                                                         |
//|   - Memangkas rata-rata kerugian R_loss hingga 40%.              |
//|   - Trade yang belum profit dalam 2 bar biasanya tidak valid     |
//|     (momentum habis / salah arah / reversal).                   |
//|                                                                  |
//| Parameter:                                                       |
//|   barsSinceOpen - jumlah bar LTF yang berlalu sejak entry        |
//|   netProfitUSD  - profit bersih posisi saat ini (sudah dipotong  |
//|                   biaya komisi + swap)                           |
//+------------------------------------------------------------------+
bool CheckTimeDecayCut(const int    barsSinceOpen,
                       const double netProfitUSD)
{
   // Hanya aktif di penutupan bar ke-2 setelah entry
   if(barsSinceOpen < 2) return(false);
   if(barsSinceOpen > 2) return(false); // sudah lewat, skip

   // Jika posisi masih rugi atau flat -> tutup paksa
   if(netProfitUSD <= 0.0) return(true);

   return(false);
}

#endif // __CHECK_TIME_DECAY_CUT_MQH__
