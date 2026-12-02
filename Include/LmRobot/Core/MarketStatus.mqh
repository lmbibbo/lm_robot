//+------------------------------------------------------------------+
//|                                                 MarketStatus.mqh |
//|                                              lm_robot (MQL5)    |
//+------------------------------------------------------------------+
#ifndef LMROBOT_CORE_MARKETSTATUS_MQH
#define LMROBOT_CORE_MARKETSTATUS_MQH

#include "../Risk/SessionGuard.mqh"

//+------------------------------------------------------------------+
//| Estado informativo del mercado y de la ventana del EA.           |
//| No decide entradas: solo describe lo que ve el operador.         |
//+------------------------------------------------------------------+
struct MarketStatus
  {
   bool connected;
   bool tradeAllowed;
   bool brokerOpen;
   bool sessionFilterEnabled;
   bool eaSessionOpen;
   int  sessionStartHour;
   int  sessionEndHour;
  };

//+------------------------------------------------------------------+
//| La ventana contiene el minuto del dia indicado.                  |
//| fromMinute == toMinute significa ventana de 24 horas.            |
//+------------------------------------------------------------------+
bool LmSessionWindowContains(const int minuteOfDay, const int fromMinute,
                             const int toMinute)
  {
   if(fromMinute == toMinute)
      return(true);

   if(fromMinute < toMinute)
      return(minuteOfDay >= fromMinute && minuteOfDay < toMinute);

   //--- Ventana que cruza la medianoche, por ejemplo 22:00 a 06:00.
   return(minuteOfDay >= fromMinute || minuteOfDay < toMinute);
  }

//+------------------------------------------------------------------+
//| Cola de una ventana nocturna que empezo el dia anterior.         |
//| Solo aplica la parte posterior a la medianoche.                  |
//+------------------------------------------------------------------+
bool LmOvernightSessionTailContains(const int minuteOfDay,
                                    const int fromMinute, const int toMinute)
  {
   return(fromMinute > toMinute && minuteOfDay < toMinute);
  }

//+------------------------------------------------------------------+
//| Alguna de las ventanas del dia contiene el minuto indicado.      |
//+------------------------------------------------------------------+
bool LmAnySessionWindowContains(const int minuteOfDay, const int &fromMinutes[],
                                const int &toMinutes[], const int count)
  {
   for(int i = 0; i < count; i++)
      if(LmSessionWindowContains(minuteOfDay, fromMinutes[i], toMinutes[i]))
         return(true);

   return(false);
  }

//+------------------------------------------------------------------+
//| Combinacion pura de conexion, permisos, modo y sesion.           |
//+------------------------------------------------------------------+
bool LmBrokerOpenFrom(const bool connected, const bool tradeAllowed,
                      const ENUM_SYMBOL_TRADE_MODE tradeMode,
                      const bool sessionOpen)
  {
   if(!connected || !tradeAllowed)
      return(false);

   if(tradeMode == SYMBOL_TRADE_MODE_DISABLED ||
      tradeMode == SYMBOL_TRADE_MODE_CLOSEONLY)
      return(false);

   return(sessionOpen);
  }

//+------------------------------------------------------------------+
//| Minutos desde la medianoche de una hora del servidor.            |
//+------------------------------------------------------------------+
int LmMinuteOfDay(const datetime value)
  {
   MqlDateTime parts;
   TimeToStruct(value, parts);
   return(parts.hour * 60 + parts.min);
  }

//+------------------------------------------------------------------+
//| Lee las sesiones de trading del simbolo para el dia indicado.    |
//| Devuelve true si el simbolo publica alguna sesion en la semana.  |
//+------------------------------------------------------------------+
bool LmReadSymbolSessions(const string symbol, const datetime serverTime,
                          bool &openNow)
  {
   openNow = false;

   MqlDateTime parts;
   TimeToStruct(serverTime, parts);

   int minute = parts.hour * 60 + parts.min;
   int today  = parts.day_of_week;
   int yesterday = (today + 6) % 7;
   bool hasWeeklySessions = false;

   for(int day = 0; day < 7; day++)
     {
      uint index = 0;
      datetime from = 0;
      datetime to   = 0;

      while(SymbolInfoSessionTrade(symbol, (ENUM_DAY_OF_WEEK)day, index, from, to))
        {
         hasWeeklySessions = true;

         MqlDateTime fromParts;
         MqlDateTime toParts;
         TimeToStruct(from, fromParts);
         TimeToStruct(to, toParts);

         int fromMinute = fromParts.hour * 60 + fromParts.min;
         int toMinute   = toParts.hour * 60 + toParts.min;

         if(day == today)
           {
            if(LmSessionWindowContains(minute, fromMinute, toMinute))
               openNow = true;
           }
         else if(day == yesterday)
           {
            //--- La sesion nocturna pudo empezar ayer y seguir hoy.
            if(LmOvernightSessionTailContains(minute, fromMinute, toMinute))
               openNow = true;
           }

         index++;

         //--- Proteccion ante una lista de sesiones patologica.
         if(index > 100)
            break;
        }
     }

   return(hasWeeklySessions);
  }

//+------------------------------------------------------------------+
//| Estado de mercado y de la ventana del EA en un instante dado.    |
//+------------------------------------------------------------------+
MarketStatus LmReadMarketStatus(const string symbol, const datetime serverTime,
                                const SessionConfig &sessionConfig)
  {
   MarketStatus status;

   status.connected    = (TerminalInfoInteger(TERMINAL_CONNECTED) != 0);
   status.tradeAllowed = (AccountInfoInteger(ACCOUNT_TRADE_ALLOWED) != 0) &&
                         (AccountInfoInteger(ACCOUNT_TRADE_EXPERT) != 0) &&
                         (TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) != 0);

   ENUM_SYMBOL_TRADE_MODE tradeMode =
      (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(symbol, SYMBOL_TRADE_MODE);

   bool sessionOpen = false;
   bool hasWeeklySessions = LmReadSymbolSessions(symbol, serverTime, sessionOpen);

   //--- Si el broker no publica calendario, el modo de trading decide.
   if(!hasWeeklySessions)
      sessionOpen = true;

   status.brokerOpen = LmBrokerOpenFrom(status.connected, status.tradeAllowed,
                                        tradeMode, sessionOpen);

   status.sessionFilterEnabled = sessionConfig.enabled;
   status.eaSessionOpen        = LmSessionOpen(serverTime, sessionConfig);
   status.sessionStartHour     = sessionConfig.startHour;
   status.sessionEndHour       = sessionConfig.endHour;

   return(status);
  }

#endif // LMROBOT_CORE_MARKETSTATUS_MQH
