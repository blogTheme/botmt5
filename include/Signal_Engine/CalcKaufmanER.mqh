//+------------------------------------------------------------------+
//|  CalcKaufmanER.mqh                                               |
//|  Atomic Function - Pilar 5: Signal_Engine (Efficiency Ratio ER)  |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CALC_KAUFMAN_ER_MQH__
#define __CALC_KAUFMAN_ER_MQH__

//+------------------------------------------------------------------+
//| Hitung Kaufman Efficiency Ratio (ER_10) - 10 periode             |
//|                                                                  |
//| Formula:                                                         |
//|   ER = |Close[1] - Close[11]| / Sum|Close[i] - Close[i+1]|       |
//|                                                                  |
//| Range ER:                                                        |
//|   0.0 = pasaracak penuh (noise, sideways)                       |
//|   1.0 = pergerakan sempurna linear (trending kuat)              |
//|                                                                  |
//| Ambang minimum ER >= 0.30: hanya entry saat efisiensi cukup.    |
//+------------------------------------------------------------------+
double CalcKaufmanER(const string symbolName, const ENUM_TIMEFRAMES timeframe)
{
   const int periodER = 10;

   // Ambil close[1] (bar terakhir selesai) dan close[11]
   const double close1  = iClose(symbolName, timeframe, 1);
   const double close11 = iClose(symbolName, timeframe, periodER + 1);

   if(close1 <= 0.0 || close11 <= 0.0) return(0.0);

   // Direction: perubahan harga absolut selama periode
   const double direction = MathAbs(close1 - close11);

   // Volatility: akumulasi |Close[i] - Close[i+1]| untuk i=1..10
   double volatility = 0.0;
   for(int i = 1; i <= periodER; i++)
   {
      const double c1 = iClose(symbolName, timeframe, i);
      const double c2 = iClose(symbolName, timeframe, i + 1);
      if(c1 > 0.0 && c2 > 0.0)
         volatility += MathAbs(c1 - c2);
   }

   if(volatility <= 0.0) return(0.0);

   const double efficiencyRatio = direction / volatility;

   // Clamp ke [0.0, 1.0]
   if(efficiencyRatio < 0.0) return(0.0);
   if(efficiencyRatio > 1.0) return(1.0);

   return(efficiencyRatio);
}

#endif // __CALC_KAUFMAN_ER_MQH__
