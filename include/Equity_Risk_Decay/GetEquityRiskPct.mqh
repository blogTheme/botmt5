//+------------------------------------------------------------------+
//|  GetEquityRiskPct.mqh                                            |
//|  Atomic Function - Pilar 3: Equity_Risk_Decay (R_%)              |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_EQUITY_RISK_PCT_MQH__
#define __GET_EQUITY_RISK_PCT_MQH__

//+------------------------------------------------------------------+
//| Hitung persentase risiko per transaksi berdasarkan equity aktual |
//|                                                                  |
//| Formula Decay (semakin besar modal, semakin kecil risiko %):     |
//|                                                                  |
//|   Saldo < $250          -> 3.00%  (Fase Mikro: Eskalasi awal)    |
//|   $250 <= Saldo < $1000 -> 2.00%  (Fase Kecil: Pertumbuhan)      |
//|   $1000 <= Saldo < 10K  -> 1.25%  (Fase Menengah: Konsistensi)   |
//|   Saldo >= $10K         -> 0.75%  (Fase Besar: Pelestarian)      |
//|                                                                  |
//| Mengapa decay?                                                   |
//|   - Modal kecil: butuh ruang dolar untuk 0.01 lot tanpa cekik.  |
//|   - Modal besar: lindungi dari slippage institusional, jaga      |
//|     Max Drawdown di bawah 8%.                                    |
//+------------------------------------------------------------------+
double GetEquityRiskPct(const double equityUSD)
{
   // Fase Besar: Pelestarian modal (>= $10,000)
   if(equityUSD >= 10000.0)
      return(0.0075);

   // Fase Menengah: Konsistensi ($1,000 - $9,999.99)
   if(equityUSD >= 1000.0)
      return(0.0125);

   // Fase Kecil: Pertumbuhan seimbang ($250 - $999.99)
   if(equityUSD >= 250.0)
      return(0.0200);

   // Fase Mikro: Eskalasi awal (< $250)
   return(0.0300);
}

#endif // __GET_EQUITY_RISK_PCT_MQH__
