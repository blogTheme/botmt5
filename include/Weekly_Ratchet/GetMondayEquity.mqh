//+------------------------------------------------------------------+
//|  GetMondayEquity.mqh                                             |
//|  Atomic Function - Pilar 6: Weekly Ratchet (Equity Senin)        |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_MONDAY_EQUITY_MQH__
#define __GET_MONDAY_EQUITY_MQH__

//+------------------------------------------------------------------+
//| Ambil equity akun pada pembukaan minggu (Senin 00:00 server)     |
//|                                                                  |
//| Aturan:                                                          |
//|   - Catat Equity_Senin saat pembukaan minggu baru.              |
//|   - Gunakan global variable persistent agar bertahan restart EA.|
//|   - Jika minggu baru (hari Senin, bar pertama), refresh nilai.   |
//|                                                                  |
//| Output: equity USD pada Senin 00:00 (baseline Weekly Ratchet)    |
//+------------------------------------------------------------------+
double GetMondayEquity(const bool isWeekStart)
{
   // Nama global variable untuk persistensi
   const string gvName = "ATOMIC_MONDAY_EQUITY";

   // Jika minggu baru -> snapshot equity saat ini
   if(isWeekStart)
   {
      const double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
      GlobalVariableSet(gvName, currentEquity);
      return(currentEquity);
   }

   // Baca nilai tersimpan dari GlobalVariable
   if(GlobalVariableCheck(gvName))
      return(GlobalVariableGet(gvName));

   // Fallback: kalau belum pernah di-set, pakai equity sekarang
   const double fallbackEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   GlobalVariableSet(gvName, fallbackEquity);
   return(fallbackEquity);
}

#endif // __GET_MONDAY_EQUITY_MQH__
