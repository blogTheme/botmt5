//+------------------------------------------------------------------+
//|  GetBrokerCommissionPips.mqh                                     |
//|  Atomic Function - Pilar 1: Broker Normalizer (Komisi dalam Pip) |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_BROKER_COMMISSION_PIPS_MQH__
#define __GET_BROKER_COMMISSION_PIPS_MQH__

//+------------------------------------------------------------------+
//| Hitung komisi round-trip broker per 1.0 Lot dikonversi ke Pip    |
//|                                                                  |
//| Formula:                                                         |
//|   Komisi_pips = InpKomisiPerLotUSD / V_pip                       |
//|                                                                  |
//| Cadangan manual (InpKomisiPerLotUSD) digunakan untuk akun ECN    |
//| MT5 yang tidak otomatis membaca komisi sebelum order dibuka.     |
//+------------------------------------------------------------------+
double GetBrokerCommissionPips(const double komisiPerLotUSD,
                               const double pipValuePerLot)
{
   if(pipValuePerLot <= 0.0) return(0.0);
   if(komisiPerLotUSD <= 0.0) return(0.0);

   const double komisiPips = komisiPerLotUSD / pipValuePerLot;

   if(komisiPips < 0.0) return(0.0);

   return(komisiPips);
}

#endif // __GET_BROKER_COMMISSION_PIPS_MQH__
