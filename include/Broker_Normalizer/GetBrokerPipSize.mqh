//+------------------------------------------------------------------+
//|  GetBrokerPipSize.mqh                                            |
//|  Atomic Function - Pilar 1: Broker Normalizer (P_size)           |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __GET_BROKER_PIP_SIZE_MQH__
#define __GET_BROKER_PIP_SIZE_MQH__

//+------------------------------------------------------------------+
//| Hitung nilai 1 Pip dalam harga (P_size) berdasarkan Digits broker|
//|                                                                  |
//| Formula:                                                         |
//|   Digits = 3 atau 5  ->  P_size = Point * 10  (5-digit / 3-digit)|
//|   Digits = 2 atau 4  ->  P_size = Point       (4-digit / 2-digit)|
//|                                                                  |
//| Auto-adaptif: Forex 5/3-digit, Emas 2-digit, Indeks, Crypto.     |
//+------------------------------------------------------------------+
double GetBrokerPipSize(const string symbolName)
{
   const int    digits = (int)SymbolInfoInteger(symbolName, SYMBOL_DIGITS);
   const double point  = SymbolInfoDouble(symbolName, SYMBOL_POINT);

   // Forex 5-digit & JPY 3-digit: 1 pip = 10 * Point
   if(digits == 3 || digits == 5)
      return(point * 10.0);

   // Forex 4-digit, JPY 2-digit, Gold 2-digit, dsb: 1 pip = 1 * Point
   return(point);
}

#endif // __GET_BROKER_PIP_SIZE_MQH__
