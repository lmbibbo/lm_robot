//+------------------------------------------------------------------+
//|                                                  Fibonacci.mqh   |
//|                                              lm_robot (MQL5)    |
//+------------------------------------------------------------------+
#ifndef LMROBOT_STRATEGIES_FIBONACCI_MQH
#define LMROBOT_STRATEGIES_FIBONACCI_MQH

#include "Signal.mqh"

//+------------------------------------------------------------------+
//| Variante de la senal Fibonacci Focus.                            |
//| CLASSIC replica la regla MT4 original; FADE opera contra el      |
//| extremo de RSI y permite las dos direcciones.                    |
//+------------------------------------------------------------------+
enum ENUM_FIBONACCI_VARIANT
  {
   FIBONACCI_VARIANT_CLASSIC = 0,
   FIBONACCI_VARIANT_FADE    = 1
  };

//+------------------------------------------------------------------+
//| Nombre estable de la variante para el log y el reporte.          |
//+------------------------------------------------------------------+
string LmFibonacciVariantName(const ENUM_FIBONACCI_VARIANT variant)
  {
   if(variant == FIBONACCI_VARIANT_FADE)
      return("FADE");

   return("CLASSIC");
  }

//+------------------------------------------------------------------+
//| Senal pura de Fibonacci Focus (regla MT4 original).              |
//| Regla MT4: high[1] > low[2] -> SELL si RSI > 30; en caso          |
//| contrario -> BUY si RSI < 70. Fuera de esas condiciones NONE.    |
//| No calcula volumen, SL, TP ni decide si la orden se envia.       |
//+------------------------------------------------------------------+
ENUM_SIGNAL_DIRECTION LmFibonacciSignal(const double high1, const double low2,
                                        const bool hasRsi, const double rsi)
  {
   //--- Sin lectura de RSI no se puede confirmar ninguna rama.
   if(!hasRsi)
      return(SIGNAL_NONE);

   if(high1 > low2)
     {
      if(rsi > 30.0)
         return(SIGNAL_SELL);

      return(SIGNAL_NONE);
     }

   if(rsi < 70.0)
      return(SIGNAL_BUY);

   return(SIGNAL_NONE);
  }

//+------------------------------------------------------------------+
//| Variante FADE: opera contra el extremo de RSI.                   |
//| close[1] > close[2] (impulso alcista) y RSI >= 60 -> SELL;       |
//| close[1] < close[2] (impulso bajista) y RSI <= 40 -> BUY.        |
//| Fuera de esos casos, o sin RSI, devuelve NONE.                   |
//| No calcula volumen, SL, TP ni decide si la orden se envia.       |
//+------------------------------------------------------------------+
ENUM_SIGNAL_DIRECTION LmFibonacciFadeSignal(const double close1, const double close2,
                                            const bool hasRsi, const double rsi)
  {
   //--- Sin lectura de RSI no se puede confirmar ninguna rama.
   if(!hasRsi)
      return(SIGNAL_NONE);

   if(close1 > close2)
      {
       if(rsi >= 60.0)
          return(SIGNAL_SELL);

       return(SIGNAL_NONE);
      }

   if(close1 < close2)
      {
       if(rsi <= 40.0)
          return(SIGNAL_BUY);

       return(SIGNAL_NONE);
      }

   return(SIGNAL_NONE);
  }

//+------------------------------------------------------------------+
//| Despacha la variante configurada.                                |
//| CLASSIC conserva la regla MT4 y es el valor por defecto para no  |
//| alterar la referencia H1 ni los llamadores existentes.           |
//+------------------------------------------------------------------+
ENUM_SIGNAL_DIRECTION LmFibonacciSignalVariant(const ENUM_FIBONACCI_VARIANT variant,
                                               const double close1, const double close2,
                                               const double high1, const double low2,
                                               const bool hasRsi, const double rsi)
  {
   if(variant == FIBONACCI_VARIANT_FADE)
      return(LmFibonacciFadeSignal(close1, close2, hasRsi, rsi));

   return(LmFibonacciSignal(high1, low2, hasRsi, rsi));
  }

#endif // LMROBOT_STRATEGIES_FIBONACCI_MQH
