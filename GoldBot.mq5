
#property strict
#property version "1.00"
#property description "Deriv Gold Structure Signal Bot"

input ENUM_TIMEFRAMES TrendTF = PERIOD_M15;
input ENUM_TIMEFRAMES EntryTF = PERIOD_M5;
input int Lookback = 60;

datetime lastBar = 0;

bool IsDemo()
{
   return AccountInfoInteger(ACCOUNT_TRADE_MODE)
          == ACCOUNT_TRADE_MODE_DEMO;
}

bool IsGold()
{
   return StringFind(_Symbol, "XAUUSD") >= 0;
}

double SwingHigh(MqlRates &r[], int start, int count)
{
   for(int i=start; i<count-2; i++)
   {
      if(r[i].high > r[i-1].high &&
         r[i].high > r[i-2].high &&
         r[i].high > r[i+1].high &&
         r[i].high > r[i+2].high)
         return r[i].high;
   }
   return 0;
}

double SwingLow(MqlRates &r[], int start, int count)
{
   for(int i=start; i<count-2; i++)
   {
      if(r[i].low < r[i-1].low &&
         r[i].low < r[i-2].low &&
         r[i].low < r[i+1].low &&
         r[i].low < r[i+2].low)
         return r[i].low;
   }
   return 0;
}

void OnTick()
{
   if(!IsDemo() || !IsGold())
      return;

   MqlRates trend[], entry[];

   ArraySetAsSeries(trend,true);
   ArraySetAsSeries(entry,true);

   if(CopyRates(_Symbol,TrendTF,0,Lookback,trend)<Lookback)
      return;

   if(CopyRates(_Symbol,EntryTF,0,Lookback,entry)<Lookback)
      return;

   if(entry[0].time == lastBar)
      return;

   lastBar = entry[0].time;

   double high = SwingHigh(trend,3,Lookback);
   double low  = SwingLow(trend,3,Lookback);

   if(high == 0 || low == 0)
      return;

   bool bullishBOS = trend[1].close > high;
   bool bearishBOS = trend[1].close < low;

   double entryLow = SwingLow(entry,3,Lookback);
   double entryHigh = SwingHigh(entry,3,Lookback);

   if(entryLow == 0 || entryHigh == 0)
      return;

   bool bullishSweep =
      entry[1].low < entryLow &&
      entry[1].close > entryLow;

   bool bearishSweep =
      entry[1].high > entryHigh &&
      entry[1].close < entryHigh;

   bool bullishEngulf =
      entry[1].close > entry[1].open &&
      entry[2].close < entry[2].open &&
      entry[1].close > entry[2].open &&
      entry[1].open < entry[2].close;

   bool bearishEngulf =
      entry[1].close < entry[1].open &&
      entry[2].close > entry[2].open &&
      entry[1].close < entry[2].open &&
      entry[1].open > entry[2].close;

   if(bullishBOS && bullishSweep && bullishEngulf)
      Print("GOLD BOT SIGNAL: BUY");

   if(bearishBOS && bearishSweep && bearishEngulf)
      Print("GOLD BOT SIGNAL: SELL");
}

void OnInit()
{
   Print("DERIV GOLD BOT STARTED");
   Print("DEMO ONLY - SIGNAL MODE");
}
