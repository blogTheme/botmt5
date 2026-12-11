//+------------------------------------------------------------------+
//|  CalcBreakEvenSL.mqh                                             |
//|  Atomic Function - Pilar 6: Asymmetric Exit (SL Break-Even)      |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CALC_BREAK_EVEN_SL_MQH__
#define __CALC_BREAK_EVEN_SL_MQH__

//+------------------------------------------------------------------+
//| Hitung level SL Break-Even bersih biaya broker                   |
//|                                                                  |
//| Formula:                                                         |
//|   SL_BE = EntryPrice +/- ((C_pips + 0.5) * P_size)              |
//|                                                                  |
//|   BUY  : SL_BE = EntryPrice - ((C_pips + 0.5) * P_size)         |
//|   SELL : SL_BE = EntryPrice + ((C_pips + 0.5) * P_size)         |
//|                                                                  |
//| Penjelasan:                                                      |
//|   - SL digeser ke BE setelah harga bergerak +0.55 * SL_pips.     |
//|   - Penambahan +0.5 pip (di luar C_pips) memberi cushion kecil   |
//|     agar tidak tersentuh oleh noise spread.                      |
//|   - Seluruh biaya broker (spread + komisi + slippage)            |
//|     dimasukkan -> BE benar-benar bersih.                         |
//+------------------------------------------------------------------+
double CalcBreakEvenSL(const ENUM_ORDER_TYPE orderType,
                       const double          entryPrice,
                       const double          brokerCostPips,
                       const double          pipSize)
{
   if(pipSize <= 0.0)        return(entryPrice);
   if(brokerCostPips <= 0.0) return(entryPrice);
   if(entryPrice <= 0.0)     return(0.0);

   // Offset dari entry: (C_pips + 0.5) * P_size
   const double offsetPrice = (brokerCostPips + 0.5) * pipSize;

   double slBE = 0.0;

   // BUY: SL di bawah entry
   if(orderType == ORDER_TYPE_BUY)
      slBE = entryPrice - offsetPrice;

   // SELL: SL di atas entry
   else if(orderType == ORDER_TYPE_SELL)
      slBE = entryPrice + offsetPrice;

   else
      slBE = entryPrice; // unknown type - netral

   // Normalisasi ke digit broker
   const int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   slBE = NormalizeDouble(slBE, digits);

   return(slBE);
}

#endif // __CALC_BREAK_EVEN_SL_MQH__
