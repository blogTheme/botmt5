//+------------------------------------------------------------------+
//|  CheckBrokerMarketGate.mqh                                       |
//|  Atomic Function - Pilar 5: Signal_Engine (Gerbang Pasar+Broker) |
//|  1 File = 1 Fungsi | Tidak Duplikat                              |
//+------------------------------------------------------------------+
#ifndef __CHECK_BROKER_MARKET_GATE_MQH__
#define __CHECK_BROKER_MARKET_GATE_MQH__

//+------------------------------------------------------------------+
//| Evaluasi gerbang kualitas pasar & biaya broker                   |
//|                                                                  |
//| Formula (semua kondisi wajib TRUE):                              |
//|   1. ER_10 >= 0.30                                               |
//|   2. C_pips / ATR(14)_pips <= 0.22                              |
//|   3. (High[0] - Low[0]) / ATR(14) <= 2.8                        |
//|                                                                  |
//| Penjelasan:                                                      |
//|   - ER filter: hindari entry di pasar noise/sideways.            |
//|   - Cost/ATR filter: hindari saat biaya broker menelan >22%      |
//|     volatilitas (rollover, pair eksotik, news spread widening).  |
//|   - Bar-range filter: hindari entry saat bar ekstrem (spike      |
//|     news) yang biasanya diikuti mean reversion.                  |
//+------------------------------------------------------------------+
bool CheckBrokerMarketGate(const double efficiencyRatio,
                           const double brokerCostPips,
                           const double atrValuePrice,
                           const double pipSize,
                           const double currentHigh,
                           const double currentLow)
{
   // Gerbang 1: Kaufman ER >= 0.30
   if(efficiencyRatio < 0.30) return(false);

   if(pipSize <= 0.0)        return(false);
   if(atrValuePrice <= 0.0)  return(false);

   // Konversi ATR harga ke pips
   const double atrPips = atrValuePrice / pipSize;
   if(atrPips <= 0.0) return(false);

   // Gerbang 2: rasio biaya broker / ATR <= 0.22
   const double costToATRRatio = brokerCostPips / atrPips;
   if(costToATRRatio > 0.22) return(false);

   // Gerbang 3: range bar saat ini / ATR <= 2.8
   const double barRange = currentHigh - currentLow;
   if(atrValuePrice > 0.0)
   {
      const double barRangeToATR = barRange / atrValuePrice;
      if(barRangeToATR > 2.8) return(false);
   }

   return(true);
}

#endif // __CHECK_BROKER_MARKET_GATE_MQH__
