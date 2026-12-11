//+------------------------------------------------------------------+
//|  CalcMarginCapLot.mqh                                            |
//|  Atomic Function - Pilar 4: Leverage & Lot (Lot_MarginCap)       |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CALC_MARGIN_CAP_LOT_MQH__
#define __CALC_MARGIN_CAP_LOT_MQH__

//+------------------------------------------------------------------+
//| Hitung plafon keamanan leverage: maksimal 30% Free Margin        |
//|                                                                  |
//| Formula:                                                         |
//|   Lot_MarginCap = (FreeMargin * 0.30) / MarginPer1Lot_Broker     |
//|                                                                  |
//| Mengapa 30%?                                                     |
//|   - Mencegah margin call akibat fluktuasi ekuitas.              |
//|   - Memberi ruang aman untuk floating loss sebelum stop out.     |
//|                                                                  |
//| OrderCalcMargin() mengikuti leverage dinamis broker:            |
//|   - Broker menurunkan leverage 1:1000 -> 1:200 jelang berita.   |
//|   - Broker prop firm leverage ketat 1:50.                       |
//|   - MarginPer1Lot otomatis berubah sesuai kondisi server.       |
//+------------------------------------------------------------------+
double CalcMarginCapLot(const ENUM_ORDER_TYPE orderType,
                        const string         symbolName,
                        const double         entryPrice,
                        const double         freeMargin)
{
   if(freeMargin <= 0.0) return(0.0);

   // Ambil margin per 1.0 lot langsung dari server broker
   double marginPer1Lot = 0.0;
   if(!OrderCalcMargin(orderType, symbolName, 1.0, entryPrice, marginPer1Lot))
      return(0.0);

   if(marginPer1Lot <= 0.0) return(0.0);

   // Plafon 30% Free Margin
   const double lotMarginCap = (freeMargin * 0.30) / marginPer1Lot;

   if(lotMarginCap <= 0.0) return(0.0);

   return(lotMarginCap);
}

#endif // __CALC_MARGIN_CAP_LOT_MQH__
