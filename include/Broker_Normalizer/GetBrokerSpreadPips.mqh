//+------------------------------------------------------------------+
//|  GetBrokerSpreadPips.mqh                                         |
//|  Atomic Function - Pilar 1: Broker Normalizer (Spread dalam Pip) |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_BROKER_SPREAD_PIPS_MQH__
#define __GET_BROKER_SPREAD_PIPS_MQH__

//+------------------------------------------------------------------+
//| Hitung spread broker (Ask - Bid) dalam satuan Pip                |
//|                                                                  |
//| Formula:                                                         |
//|   Spread_pips = (Ask - Bid) / P_size                             |
//|                                                                  |
//| Auto-adaptif terhadap broker 4-digit & 5-digit, Gold, Indeks.    |
//+------------------------------------------------------------------+
double GetBrokerSpreadPips(const string symbolName, const double pipSize)
{
   if(pipSize <= 0.0) return(0.0);

   const double ask = SymbolInfoDouble(symbolName, SYMBOL_ASK);
   const double bid = SymbolInfoDouble(symbolName, SYMBOL_BID);

   const double spreadPips = (ask - bid) / pipSize;

   if(spreadPips < 0.0) return(0.0);

   return(spreadPips);
}

#endif // __GET_BROKER_SPREAD_PIPS_MQH__
