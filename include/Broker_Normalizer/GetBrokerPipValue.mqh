//+------------------------------------------------------------------+
//|  GetBrokerPipValue.mqh                                           |
//|  Atomic Function - Pilar 1: Broker Normalizer (V_pip)            |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_BROKER_PIP_VALUE_MQH__
#define __GET_BROKER_PIP_VALUE_MQH__

//+------------------------------------------------------------------+
//| Hitung nilai dolar per 1 Pip untuk 1.0 Lot (V_pip)               |
//|                                                                  |
//| Formula:                                                         |
//|   V_pip = (TickValue / TickSize) * P_size                        |
//|                                                                  |
//| Otomatis mengikuti kurs deposit akun:                            |
//|   EURUSD  -> V_pip = $10                                         |
//|   GBPJPY  -> V_pip fluktuatif (tergantung kurs Yen)              |
//|   XAUUSD  -> V_pip = $1.0 (oz 100, $0.01 tick)                   |
//+------------------------------------------------------------------+
double GetBrokerPipValue(const string symbolName, const double pipSize)
{
   const double tickVal  = SymbolInfoDouble(symbolName, SYMBOL_TRADE_TICK_VALUE);
   const double tickSize = SymbolInfoDouble(symbolName, SYMBOL_TRADE_TICK_SIZE);

   // Hindari divide by zero - fallback ke default $10 (asumsi Forex standar)
   if(tickSize <= 0.0)
      return(10.0);

   if(pipSize <= 0.0)
      return(10.0);

   const double pipValuePerLot = (tickVal / tickSize) * pipSize;

   // Safety net: nilai dolar per pip tidak boleh nol
   if(pipValuePerLot <= 0.0)
      return(10.0);

   return(pipValuePerLot);
}

#endif // __GET_BROKER_PIP_VALUE_MQH__
