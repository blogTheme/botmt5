//+------------------------------------------------------------------+
//|  GetBrokerTotalCostPips.mqh                                      |
//|  Atomic Function - Pilar 1: Broker Normalizer (C_pips Total)     |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_BROKER_TOTAL_COST_PIPS_MQH__
#define __GET_BROKER_TOTAL_COST_PIPS_MQH__

//+------------------------------------------------------------------+
//| Hitung total biaya gesek broker (C_pips) dalam Pip               |
//|                                                                  |
//| Formula:                                                         |
//|   C_pips = Spread_pips + Komisi_pips + BufferSlippage_pips       |
//|                                                                  |
//| Menggabungkan 3 komponen biaya aktual broker:                    |
//|   1. Spread real-time (Ask - Bid)                                |
//|   2. Komisi round-trip (manual cadangan jika broker ECN)         |
//|   3. Buffer slippage (estimasi eksekusi tidak sempurna)          |
//+------------------------------------------------------------------+
double GetBrokerTotalCostPips(const double spreadPips,
                              const double commissionPips,
                              const double bufferSlippagePips)
{
   const double totalCostPips = spreadPips + commissionPips + bufferSlippagePips;

   if(totalCostPips < 0.0) return(0.0);

   return(totalCostPips);
}

#endif // __GET_BROKER_TOTAL_COST_PIPS_MQH__
