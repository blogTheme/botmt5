//+------------------------------------------------------------------+
//|  ResolveHTF.mqh                                                  |
//|  Atomic Function - Pilar 5: Signal_Engine (HTF Auto-Resolver)     |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __RESOLVE_HTF_MQH__
#define __RESOLVE_HTF_MQH__

//+------------------------------------------------------------------+
//| Pilih timeframe lebih tinggi (HTF) otomatis, 6x-12x dari LTF     |
//|                                                                  |
//| Aturan adaptasi:                                                 |
//|   M1  -> M15 (15x)   | M5  -> H1  (12x)  | M15 -> H4  (16x)      |
//|   M30 -> H4  (8x)    | H1  -> H4  (4x)   | H4  -> D1  (6x)      |
//|   D1  -> W1  (7x)    | default -> H1                     |
//|                                                                  |
//| HTF digunakan untuk konfirmasi trend (EMA50 + ADX14) sebelum     |
//| entry di timeframe grafik aktif.                                 |
//+------------------------------------------------------------------+
ENUM_TIMEFRAMES ResolveHTF(const ENUM_TIMEFRAMES ltf)
{
   switch(ltf)
   {
      case PERIOD_M1:  return(PERIOD_M15);
      case PERIOD_M5:  return(PERIOD_H1);
      case PERIOD_M15: return(PERIOD_H4);
      case PERIOD_M30: return(PERIOD_H4);
      case PERIOD_H1:  return(PERIOD_H4);
      case PERIOD_H4:  return(PERIOD_D1);
      case PERIOD_D1:  return(PERIOD_W1);
      case PERIOD_W1:  return(PERIOD_MN1);
      case PERIOD_MN1: return(PERIOD_MN1);
      default:         return(PERIOD_H1);
   }
}

#endif // __RESOLVE_HTF_MQH__
