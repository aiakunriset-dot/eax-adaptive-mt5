//+------------------------------------------------------------------+
//|                                Supertrend(single_drag_board).mq5 |
//|                             Multi-Timeframe Supertrend Dashboard |
//|          Draggable Window Panel with Minimize / Maximize / Close |
//+------------------------------------------------------------------+
#property copyright "c. 2026, Forex-Station"
#property link "http://www.Forex-Station.com/"
#property version   "1.00"
#property description "Multi-timeframe Supertrend dashboard with selectable timeframes, confirmed closed-candle signals, alerts, and a draggable / minimizable window panel."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

// This indicator confirms signals on CLOSED candles only.

input group "Supertrend Calculation"
input string             InpTimeFrames            = "M5;M15;M30;H1;H4"; // Timeframes (separated by ";" or ",")
input int                InpATRPeriod             = 10;                  // ATR period
input double             InpATRMultiplier         = 3.0;                 // ATR multiplier
input int                InpHistoryBars           = 2000;                // Historical warmup bars (minimum 100)

input group "Dashboard & Dragging"
input bool               InpDraggable             = true;                // Draggable window by title bar
input bool               InpClickSwitch           = true;                // Click TF badge to switch chart timeframe
input ENUM_BASE_CORNER   InpDashboardCorner       = CORNER_LEFT_UPPER;   // Initial corner anchor
input int                InpDashboardX            = 15;                  // Initial horizontal offset (px)
input int                InpDashboardY            = 25;                  // Initial vertical offset (px)
input int                InpFontSize              = 9;                   // Font size (6..20)
input int                InpUpdateIntervalSeconds = 1;                   // Dashboard refresh interval (sec)
input bool               InpShowATR               = true;                // Show ATR column
input bool               InpShowSTLevel           = true;                // Show Supertrend level
input bool               InpShowDistance          = true;                // Show close-to-Supertrend distance
input bool               InpShowTrendBars         = true;                // Show completed bars in current trend
input bool               InpShowAlignment         = true;                // Show simple and weighted alignment
input string             InpPanelID               = "STDB";              // Unique Panel Instance ID

input group "Alerts"
input bool               InpEnableAlerts          = true;                // Master alert switch
input bool               InpPopupAlert            = true;                // MT5 popup
input bool               InpSoundAlert            = true;                // Play sound
input string             InpSoundFile             = "alert.wav";
input bool               InpPushAlert             = false;               // Send mobile push notification
input bool               InpEmailAlert            = false;               // Send email
input bool               InpAlertBUY              = true;                // Alert on SELL -> BUY
input bool               InpAlertSELL             = true;                // Alert on BUY -> SELL
input bool               InpAlertAlignment        = true;                // Alert when all enabled TFs align

input group "Dashboard Colors"
input color              InpBackgroundColor       = C'248,250,252';      // Panel background
input color              InpPanelBorder           = C'203,213,225';      // Panel border
input color              InpHeaderColor           = C'226,232,240';      // Draggable header background
input color              InpTextColor             = C'30,41,59';         // Primary text color
input color              InpMutedTextColor        = C'100,116,139';      // Muted / value text color
input color              InpBuyColor              = C'22,163,74';        // Bullish text / line color
input color              InpSellColor             = C'220,38,38';        // Bearish text / line color
input color              InpNeutralColor          = C'100,116,139';      // Neutral text color
input color              InpBuyCellColor          = C'220,252,231';      // Bullish cell fill
input color              InpSellCellColor         = C'254,226,226';      // Bearish cell fill
input color              InpNeutralCellColor      = C'241,245,249';      // Neutral / footer cell fill

//--- Dynamic dashboard timeframes and their alignment weights
struct MTFState
{
   ENUM_TIMEFRAMES timeframe;
   string          label;
   int             atr_handle;
   int             direction;             // 1=BUY, -1=SELL, 0=NO DATA
   double          atr_value;
   double          supertrend_level;
   double          distance;
   int             trend_bars;
   datetime        last_closed_bar_time;
   datetime        last_alert_bar_time;
   bool            initialized;
   bool            data_ready;
};

MTFState g_tf[];
int      g_weights[];
int      g_tfCount = 0;

ENUM_TIMEFRAMES g_tfEnum[] =
{
   PERIOD_M1, PERIOD_M2, PERIOD_M3, PERIOD_M4, PERIOD_M5, PERIOD_M6,
   PERIOD_M10, PERIOD_M12, PERIOD_M15, PERIOD_M20, PERIOD_M30,
   PERIOD_H1, PERIOD_H2, PERIOD_H3, PERIOD_H4, PERIOD_H6, PERIOD_H8, PERIOD_H12,
   PERIOD_D1, PERIOD_W1, PERIOD_MN1
};
string g_tfStr[] =
{
   "M1", "M2", "M3", "M4", "M5", "M6",
   "M10", "M12", "M15", "M20", "M30",
   "H1", "H2", "H3", "H4", "H6", "H8", "H12",
   "D1", "W1", "MN"
};
datetime g_last_alignment_alert_bar = 0;
int      g_last_alignment_direction = 0;

//--- Window panel, dragging, collapse & persistence state
string   g_basePfx         = "";
string   g_pfx             = "";
string   g_bodyPfx         = "";
string   g_gvPrefix        = "";
string   g_shortName       = "Supertrend MTF (drag_board)";

int      g_panelX          = 15;
int      g_panelY          = 25;
int      g_panelW          = 360;
int      g_panelH          = 293;
int      g_hdrH            = 34;
int      g_minBtnX         = 310;
bool     g_posInitialized  = false;
bool     g_minimized       = false;
bool     g_dragging        = false;
bool     g_headerHovered   = false;
int      g_dragMouseX      = 0;
int      g_dragMouseY      = 0;
int      g_dragStartX      = 0;
int      g_dragStartY      = 0;
int      g_prevMouseState  = 0;
bool     g_origMouseScroll = true;
bool     g_mouseRefHeld    = false;
uint     g_dragOwnerId     = 0;
int      g_staleLockTicks  = 0;

//+------------------------------------------------------------------+
//| Utility helpers                                                  |
//+------------------------------------------------------------------+
uint HashText(const string txt)
{
   uint h = 2166136261U;
   for(int i = 0; i < StringLen(txt); i++)
   {
      h ^= (uint)StringGetCharacter(txt, i);
      h *= 16777619U;
   }
   return h;
}

color AdjustShade(const color baseClr, const int delta)
{
   int r = MathMax(0, MathMin(255, (int)(baseClr & 0x0000FF) + delta));
   int g = MathMax(0, MathMin(255, (int)((baseClr & 0x00FF00) >> 8) + delta));
   int b = MathMax(0, MathMin(255, (int)((baseClr & 0xFF0000) >> 16) + delta));
   return (color)((b << 16) | (g << 8) | r);
}

bool IsLightColor(const color clr)
{
   int r = (int)(clr & 0x0000FF);
   int g = (int)((clr & 0x00FF00) >> 8);
   int b = (int)((clr & 0xFF0000) >> 16);
   return ((r * 299 + g * 587 + b * 114) / 1000) > 128;
}

int ScalePx(const int px)
{
   double scale = (double)InpFontSize / 9.0;
   return (int)MathRound(px * scale);
}

bool TryParseTimeFrame(string token, ENUM_TIMEFRAMES &outTf)
{
   StringTrimLeft(token);
   StringTrimRight(token);
   StringToUpper(token);
   if(token == "")
      return false;
   if(token == "CURRENT")
   {
      outTf = (ENUM_TIMEFRAMES)_Period;
      return true;
   }
   if(token == "MN1")
      token = "MN";

   for(int i = 0; i < ArraySize(g_tfStr); i++)
   {
      if(token == g_tfStr[i] || token == IntegerToString(PeriodSeconds(g_tfEnum[i]) / 60))
      {
         outTf = g_tfEnum[i];
         return true;
      }
   }
   return false;
}

string TimeFrameToString(const ENUM_TIMEFRAMES tf)
{
   for(int i = 0; i < ArraySize(g_tfEnum); i++)
   {
      if(tf == g_tfEnum[i])
         return g_tfStr[i];
   }
   return StringSubstr(EnumToString(tf), 7);
}

int TimeFrameWeight(const ENUM_TIMEFRAMES tf)
{
   int secs = PeriodSeconds(tf);
   if(secs <= 900)    return 1; // M1..M15
   if(secs <= 1800)   return 2; // M20..M30
   if(secs <= 3600)   return 3; // H1
   if(secs <= 14400)  return 4; // H2..H4
   if(secs <= 86400)  return 5; // H6..D1
   if(secs <= 604800) return 6; // W1
   return 7;                    // MN1
}

void ReleaseAllHandles()
{
   int n = ArraySize(g_tf);
   for(int i = 0; i < n; i++)
   {
      if(g_tf[i].atr_handle != INVALID_HANDLE)
      {
         IndicatorRelease(g_tf[i].atr_handle);
         g_tf[i].atr_handle = INVALID_HANDLE;
      }
   }
}

void SetupTimeframes()
{
   ReleaseAllHandles();
   ArrayResize(g_tf, 0);
   ArrayResize(g_weights, 0);
   g_tfCount = 0;

   string tfStr = InpTimeFrames;
   StringReplace(tfStr, ",", ";");
   StringReplace(tfStr, " ", ";");
   StringTrimLeft(tfStr);
   StringTrimRight(tfStr);
   if(StringLen(tfStr) > 0 && StringSubstr(tfStr, StringLen(tfStr) - 1, 1) != ";")
      tfStr += ";";

   int s   = 0;
   int pos = StringFind(tfStr, ";", s);
   while(pos >= 0)
   {
      string tok = StringSubstr(tfStr, s, pos - s);
      StringTrimLeft(tok);
      StringTrimRight(tok);
      if(tok != "")
      {
         ENUM_TIMEFRAMES parsedTf = PERIOD_CURRENT;
         if(TryParseTimeFrame(tok, parsedTf))
         {
            bool dup = false;
            for(int k = 0; k < g_tfCount; k++)
            {
               if(g_tf[k].timeframe == parsedTf)
               {
                  dup = true;
                  break;
               }
            }
            if(!dup)
            {
               ArrayResize(g_tf,      g_tfCount + 1);
               ArrayResize(g_weights, g_tfCount + 1);
               g_tf[g_tfCount].timeframe = parsedTf;
               g_tf[g_tfCount].label     = TimeFrameToString(parsedTf);
               g_weights[g_tfCount]      = TimeFrameWeight(parsedTf);
               g_tfCount++;
            }
         }
         else
         {
            PrintFormat("Supertrend(drag_board): ignoring invalid timeframe token '%s'", tok);
         }
      }
      s   = pos + 1;
      pos = StringFind(tfStr, ";", s);
   }

   if(g_tfCount == 0)
   {
      Print("Supertrend(drag_board): no valid timeframes in InpTimeFrames; using chart timeframe.");
      ArrayResize(g_tf,      1);
      ArrayResize(g_weights, 1);
      g_tf[0].timeframe = (ENUM_TIMEFRAMES)_Period;
      g_tf[0].label     = TimeFrameToString((ENUM_TIMEFRAMES)_Period);
      g_weights[0]      = TimeFrameWeight((ENUM_TIMEFRAMES)_Period);
      g_tfCount         = 1;
   }

   for(int i = 0; i < g_tfCount; i++)
   {
      g_tf[i].atr_handle           = INVALID_HANDLE;
      g_tf[i].direction            = 0;
      g_tf[i].atr_value            = 0.0;
      g_tf[i].supertrend_level     = 0.0;
      g_tf[i].distance             = 0.0;
      g_tf[i].trend_bars           = 0;
      g_tf[i].last_closed_bar_time = 0;
      g_tf[i].last_alert_bar_time  = 0;
      g_tf[i].initialized          = false;
      g_tf[i].data_ready           = false;
   }
}

//+------------------------------------------------------------------+
//| Supertrend calculation over chronological arrays                |
//| rates[0] is oldest; rates[count-1] is newest/forming candle.      |
//+------------------------------------------------------------------+
bool CalculateSupertrendSeries(MqlRates &rates[],
                               double &atr[],
                               const int count,
                               double &st_values[],
                               int &directions[],
                               int &trend_lengths[])
{
   if(count < InpATRPeriod + 3 || ArraySize(atr) < count)
      return false;

   ArrayResize(st_values, count);
   ArrayResize(directions, count);
   ArrayResize(trend_lengths, count);
   ArrayInitialize(st_values, EMPTY_VALUE);
   ArrayInitialize(directions, 0);
   ArrayInitialize(trend_lengths, 0);

   double final_upper[];
   double final_lower[];
   ArrayResize(final_upper, count);
   ArrayResize(final_lower, count);
   ArrayInitialize(final_upper, EMPTY_VALUE);
   ArrayInitialize(final_lower, EMPTY_VALUE);

   bool have_previous = false;
   int  previous_valid = -1;

   for(int i = 0; i < count; i++)
   {
      if(atr[i] == EMPTY_VALUE || atr[i] <= 0.0)
         continue;

      double hl2         = (rates[i].high + rates[i].low) * 0.5;
      double basic_upper = hl2 + InpATRMultiplier * atr[i];
      double basic_lower = hl2 - InpATRMultiplier * atr[i];

      if(!have_previous)
      {
         final_upper[i]   = basic_upper;
         final_lower[i]   = basic_lower;
         directions[i]    = (rates[i].close >= hl2 ? 1 : -1);
         st_values[i]     = (directions[i] == 1 ? final_lower[i] : final_upper[i]);
         trend_lengths[i] = 1;
         have_previous    = true;
         previous_valid   = i;
         continue;
      }

      int p = previous_valid;

      if(basic_upper < final_upper[p] || rates[p].close > final_upper[p])
         final_upper[i] = basic_upper;
      else
         final_upper[i] = final_upper[p];

      if(basic_lower > final_lower[p] || rates[p].close < final_lower[p])
         final_lower[i] = basic_lower;
      else
         final_lower[i] = final_lower[p];

      int previous_direction = directions[p];
      int current_direction  = previous_direction;

      // Match Supertrend.mq5 / SuperTrend(gradient)_BT.mq5: check close against CURRENT bar's final bands
      if(previous_direction > 0)
         current_direction = (rates[i].close < final_lower[i]) ? -1 : 1;
      else
         current_direction = (rates[i].close > final_upper[i]) ? 1 : -1;

      directions[i] = current_direction;
      st_values[i]  = (current_direction == 1 ? final_lower[i] : final_upper[i]);

      if(current_direction == previous_direction)
         trend_lengths[i] = trend_lengths[p] + 1;
      else
         trend_lengths[i] = 1;

      previous_valid = i;
   }

   return (previous_valid >= 0);
}

//+------------------------------------------------------------------+
//| Retrieve and calculate the most recent CLOSED candle for a TF    |
//+------------------------------------------------------------------+
bool ReadTimeframeState(const int index,
                        int &direction,
                        double &atr_value,
                        double &st_level,
                        double &distance,
                        int &trend_bars,
                        datetime &closed_time)
{
   int requested = MathMax(100, InpHistoryBars + InpATRPeriod + 10);

   MqlRates rates[];
   ArraySetAsSeries(rates, false);
   int copied_rates = CopyRates(_Symbol, g_tf[index].timeframe, 0, requested, rates);
   if(copied_rates < InpATRPeriod + 5)
      return false;

   if(BarsCalculated(g_tf[index].atr_handle) < copied_rates)
      return false;

   double atr[];
   ArraySetAsSeries(atr, false);
   ArrayResize(atr, copied_rates);
   int copied_atr = CopyBuffer(g_tf[index].atr_handle, 0, rates[0].time, rates[copied_rates - 1].time, atr);
   if(copied_atr != copied_rates)
      return false;

   double st_values[];
   int    directions[];
   int    trend_lengths[];

   if(!CalculateSupertrendSeries(rates, atr, copied_rates,
                                 st_values, directions, trend_lengths))
      return false;

   // Index copied_rates-1 is the currently forming candle.
   // Use copied_rates-2 so the dashboard only reports confirmed signals.
   int target = copied_rates - 2;
   if(target < 1 || directions[target] == 0 || st_values[target] == EMPTY_VALUE)
      return false;

   direction   = directions[target];
   atr_value   = atr[target];
   st_level    = st_values[target];
   distance    = rates[target].close - st_level;
   trend_bars  = trend_lengths[target];
   closed_time = rates[target].time;

   return true;
}

//+------------------------------------------------------------------+
//| Panel Geometry, Bounds, Drag Locks & State Persistence           |
//+------------------------------------------------------------------+
void ComputePanelMetrics()
{
   g_hdrH   = MathMax(24, ScalePx(34));
   int colH = ScalePx(25);
   int rowH = MathMax(18, ScalePx(27));
   int foot = InpShowAlignment ? ScalePx(72) : ScalePx(10);

   g_panelW = MathMax(260, ScalePx(360));
   g_panelH = g_hdrH + colH + g_tfCount * rowH + foot;
}

bool TryApplyInitialCornerPlacement()
{
   if(g_posInitialized)
      return true;

   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);

   bool needW = (InpDashboardCorner == CORNER_RIGHT_UPPER || InpDashboardCorner == CORNER_RIGHT_LOWER);
   bool needH = (InpDashboardCorner == CORNER_LEFT_LOWER  || InpDashboardCorner == CORNER_RIGHT_LOWER);
   if((needW && cw <= 0) || (needH && ch <= 0))
      return false;

   int initH = g_minimized ? g_hdrH : g_panelH;
   switch(InpDashboardCorner)
   {
      case CORNER_RIGHT_UPPER:
         g_panelX = cw - InpDashboardX - g_panelW;
         g_panelY = InpDashboardY;
         break;
      case CORNER_LEFT_LOWER:
         g_panelX = InpDashboardX;
         g_panelY = ch - InpDashboardY - initH;
         break;
      case CORNER_RIGHT_LOWER:
         g_panelX = cw - InpDashboardX - g_panelW;
         g_panelY = ch - InpDashboardY - initH;
         break;
      case CORNER_LEFT_UPPER:
      default:
         g_panelX = InpDashboardX;
         g_panelY = InpDashboardY;
         break;
   }

   g_posInitialized = true;
   SavePanelState();
   return true;
}

void ClampPanelPosition()
{
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(cw <= 0 || ch <= 0)
      return;

   int effH = g_minimized ? g_hdrH : MathMax(g_hdrH, g_panelH);
   int minX = 4;
   int minY = 4;
   int maxX = MathMax(minX, cw - g_panelW - 4);
   int maxY = MathMax(minY, ch - effH - 4);

   g_panelX = MathMax(minX, MathMin(maxX, g_panelX));
   g_panelY = MathMax(minY, MathMin(maxY, g_panelY));
}

void SavePanelState()
{
   if(g_gvPrefix == "" || !g_posInitialized)
      return;
   GlobalVariableSet(g_gvPrefix + "X",          (double)g_panelX);
   GlobalVariableSet(g_gvPrefix + "Y",          (double)g_panelY);
   GlobalVariableSet(g_gvPrefix + "Min",        g_minimized ? 1.0 : 0.0);
   GlobalVariableSet(g_gvPrefix + "InitX",      (double)InpDashboardX);
   GlobalVariableSet(g_gvPrefix + "InitY",      (double)InpDashboardY);
   GlobalVariableSet(g_gvPrefix + "InitCorner", (double)InpDashboardCorner);
}

void ClearSavedPanelState()
{
   if(g_gvPrefix == "")
      return;
   GlobalVariableDel(g_gvPrefix + "X");
   GlobalVariableDel(g_gvPrefix + "Y");
   GlobalVariableDel(g_gvPrefix + "Min");
   GlobalVariableDel(g_gvPrefix + "InitX");
   GlobalVariableDel(g_gvPrefix + "InitY");
   GlobalVariableDel(g_gvPrefix + "InitCorner");
}

string ST_DragLockKey()
{
   return StringFormat("MT5_DRAG_ACTIVE_%I64d", ChartID());
}

void ST_AllocDragOwnerId()
{
   string seqKey = "MT5_DRAG_OWNER_SEQ";
   uint seq = GlobalVariableCheck(seqKey) ? (uint)GlobalVariableGet(seqKey) : 100U;
   seq++;
   if(seq < 100U)
      seq = 100U;
   GlobalVariableSet(seqKey, (double)seq);
   GlobalVariableTemp(seqKey);
   g_dragOwnerId    = seq;
   g_staleLockTicks = 0;
}

void ST_AcquireDragLock()
{
   string lockKey = ST_DragLockKey();
   GlobalVariableSet(lockKey, (double)g_dragOwnerId);
   GlobalVariableTemp(lockKey);
   g_staleLockTicks = 0;
}

void ST_ReleaseDragLock(const bool force = false)
{
   string lockKey = ST_DragLockKey();
   if(!GlobalVariableCheck(lockKey))
      return;
   if(force || (uint)GlobalVariableGet(lockKey) == g_dragOwnerId)
      GlobalVariableDel(lockKey);
}

string ST_MouseMoveRefKey()
{
   return StringFormat("MT5_DRAG_MM_REF_%I64d", ChartID());
}

int ST_CountAllChartIndicators()
{
   int total   = 0;
   int windows = (int)ChartGetInteger(0, CHART_WINDOWS_TOTAL);
   for(int w = 0; w < windows; w++)
      total += ChartIndicatorsTotal(0, w);
   return total;
}

void ST_AcquireMouseMoveRef()
{
   if(!InpDraggable || g_mouseRefHeld)
      return;
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
   string refKey = ST_MouseMoveRefKey();
   int    curRef = GlobalVariableCheck(refKey) ? MathMax(0, (int)GlobalVariableGet(refKey)) : 0;
   GlobalVariableSet(refKey, (double)(curRef + 1));
   GlobalVariableTemp(refKey);
   g_mouseRefHeld = true;
}

void ST_ReleaseMouseMoveRef(const int reason)
{
   if(!g_mouseRefHeld)
      return;
   g_mouseRefHeld = false;
   string refKey  = ST_MouseMoveRefKey();
   int    nextRef = GlobalVariableCheck(refKey) ? MathMax(0, (int)GlobalVariableGet(refKey) - 1) : 0;
   if(nextRef > 0)
   {
      GlobalVariableSet(refKey, (double)nextRef);
      GlobalVariableTemp(refKey);
   }
   else
   {
      GlobalVariableDel(refKey);
      if(reason == REASON_REMOVE && ST_CountAllChartIndicators() <= 1)
         ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false);
   }
}

void ST_EnsureMouseMoveEnabled()
{
   if(InpDraggable && !(bool)ChartGetInteger(0, CHART_EVENT_MOUSE_MOVE))
      ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
}

void ST_RemoveSelf()
{
   if(g_dragging)
   {
      g_dragging = false;
      ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
   }
   ST_ReleaseDragLock(true);
   ClearSavedPanelState();
   if(g_basePfx != "")
      ObjectsDeleteAll(0, g_basePfx);
   ChartRedraw(0);

   int total = ChartIndicatorsTotal(0, 0);
   for(int k = total - 1; k >= 0; k--)
   {
      string sname = ChartIndicatorName(0, 0, k);
      if(sname == g_shortName)
      {
         ChartIndicatorDelete(0, 0, sname);
         return;
      }
   }
   ChartIndicatorDelete(0, 0, g_shortName);
}

void GetHeaderScreenRect(int &left, int &top, int &right, int &bottom)
{
   left   = g_panelX;
   top    = g_panelY;
   right  = MathMax(left + 40, g_minBtnX - 2);
   bottom = g_panelY + g_hdrH;
}

void UpdateHeaderAppearance()
{
   string hdr = g_pfx + "hdr";
   string bg  = g_pfx + "bg";
   if(ObjectFind(0, hdr) < 0)
      return;

   bool  lightHdr  = IsLightColor(InpHeaderColor);
   int   hoverStep = lightHdr ? -10 : 14;
   int   dragStep  = lightHdr ? -20 : 26;

   color fillCol = InpHeaderColor;
   color hdrBrd  = InpHeaderColor;
   color bgBrd   = InpPanelBorder;

   if(g_dragging)
   {
      fillCol = AdjustShade(InpHeaderColor, dragStep);
      hdrBrd  = clrDodgerBlue;
      bgBrd   = clrDodgerBlue;
   }
   else if(g_headerHovered)
   {
      fillCol = AdjustShade(InpHeaderColor, hoverStep);
      hdrBrd  = clrSteelBlue;
   }

   ObjectSetInteger(0, hdr, OBJPROP_BGCOLOR, fillCol);
   ObjectSetInteger(0, hdr, OBJPROP_COLOR,   hdrBrd);
   if(ObjectFind(0, bg) >= 0)
      ObjectSetInteger(0, bg, OBJPROP_COLOR, bgBrd);
}

//+------------------------------------------------------------------+
//| Dashboard object builders                                        |
//+------------------------------------------------------------------+
void CreateRectangle(const string name, const int x, const int y,
                     const int width, const int height,
                     const color fill, const color border,
                     const int zorder = 1, const string tip = "")
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER,      CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE,  false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED,    false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN,      true);
      ObjectSetInteger(0, name, OBJPROP_BACK,        false);
   }

   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, g_panelX + x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, g_panelY + y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,     width);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,     height);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,   fill);
   ObjectSetInteger(0, name, OBJPROP_COLOR,     border);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,    zorder);
   if(tip != "")
      ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
}

void CreateLabel(const string name, const int x, const int y,
                 const string value, const color text_color,
                 const int font_size, const string font = "Arial",
                 const int zorder = 5,
                 const ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED,   false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
      ObjectSetInteger(0, name, OBJPROP_BACK,       false);
   }

   ObjectSetInteger(0, name, OBJPROP_ANCHOR,    anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, g_panelX + x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, g_panelY + y);
   ObjectSetInteger(0, name, OBJPROP_COLOR,     text_color);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,  font_size);
   ObjectSetString (0, name, OBJPROP_FONT,      font);
   ObjectSetString (0, name, OBJPROP_TEXT,      value);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,    zorder);
}

void CreateButton(const string name, const int x, const int y,
                  const int width, const int height,
                  const string text, const color bgClr,
                  const color txtClr, const color borderClr,
                  const int font_size, const string font = "Arial Bold",
                  const string tip = "")
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER,      CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE,  false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED,    false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN,      true);
      ObjectSetInteger(0, name, OBJPROP_BACK,        false);
   }

   ObjectSetInteger(0, name, OBJPROP_STATE,        false);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,    g_panelX + x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,    g_panelY + y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,        width);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,        height);
   ObjectSetString (0, name, OBJPROP_FONT,         font);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,     font_size);
   ObjectSetString (0, name, OBJPROP_TEXT,         text);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,      bgClr);
   ObjectSetInteger(0, name, OBJPROP_COLOR,        txtClr);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, borderClr);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,       10);
   if(tip != "")
      ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
}

void SetLabelText(const string name, const string value, const color text_color)
{
   if(ObjectFind(0, name) < 0)
      return;
   ObjectSetString (0, name, OBJPROP_TEXT,  value);
   ObjectSetInteger(0, name, OBJPROP_COLOR, text_color);
}

//+------------------------------------------------------------------+
//| Alignment calculations & alert logic                             |
//+------------------------------------------------------------------+
void ComputeAlignmentStrings(string &simple_out, color &bias_color_out,
                             string &weighted_out, color &weighted_color_out,
                             bool processAlerts)
{
   int buy_count = 0, sell_count = 0, neutral_count = 0;
   int buy_weight = 0, sell_weight = 0, total_weight = 0;

   for(int i = 0; i < g_tfCount; i++)
   {
      if(!g_tf[i].data_ready)
      {
         neutral_count++;
         continue;
      }

      total_weight += g_weights[i];
      if(g_tf[i].direction > 0)
      {
         buy_count++;
         buy_weight += g_weights[i];
      }
      else if(g_tf[i].direction < 0)
      {
         sell_count++;
         sell_weight += g_weights[i];
      }
      else
         neutral_count++;
   }

   string bias = "MIXED";
   bias_color_out = InpNeutralColor;

   if(buy_count > sell_count)
   {
      bias = "BULLISH BIAS";
      bias_color_out = InpBuyColor;
   }
   else if(sell_count > buy_count)
   {
      bias = "BEARISH BIAS";
      bias_color_out = InpSellColor;
   }
   else if(buy_count == 0 && sell_count == 0)
   {
      bias = "NO DATA";
      bias_color_out = InpNeutralColor;
   }

   simple_out = StringFormat("ALIGNMENT: %s  BUY %d / SELL %d / NEUTRAL %d",
                             bias, buy_count, sell_count, neutral_count);

   weighted_out       = "WEIGHTED BIAS: No data";
   weighted_color_out = InpMutedTextColor;
   if(total_weight > 0)
   {
      double buy_pct  = 100.0 * buy_weight  / total_weight;
      double sell_pct = 100.0 * sell_weight / total_weight;
      string weighted_bias = "BALANCED";
      weighted_color_out   = InpNeutralColor;

      if(buy_weight > sell_weight)
      {
         weighted_bias      = "BULLISH";
         weighted_color_out = InpBuyColor;
      }
      else if(sell_weight > buy_weight)
      {
         weighted_bias      = "BEARISH";
         weighted_color_out = InpSellColor;
      }

      weighted_out = StringFormat("WEIGHTED BIAS: %s   BUY %.0f%% / SELL %.0f%%",
                                  weighted_bias, buy_pct, sell_pct);
   }

   if(!processAlerts)
      return;

   // Optional alert when every data-ready timeframe agrees (do not alert on startup)
   int ready_count = buy_count + sell_count;
   datetime newest_closed = 0;
   for(int j = 0; j < g_tfCount; j++)
      if(g_tf[j].data_ready && g_tf[j].last_closed_bar_time > newest_closed)
         newest_closed = g_tf[j].last_closed_bar_time;

   if(InpEnableAlerts && InpAlertAlignment && g_tfCount > 0 && ready_count == g_tfCount &&
      (buy_count == g_tfCount || sell_count == g_tfCount))
   {
      int new_alignment = (buy_count == g_tfCount ? 1 : -1);
      if(g_last_alignment_direction != 0 &&
         new_alignment != g_last_alignment_direction &&
         newest_closed != g_last_alignment_alert_bar)
      {
         string msg = _Symbol + " MTF Supertrend alignment changed to " +
                      (new_alignment > 0 ? "BULLISH" : "BEARISH") + ".";
         if(InpPopupAlert) Alert(msg);
         if(InpSoundAlert) PlaySound(InpSoundFile);
         if(InpPushAlert)  SendNotification(msg);
         if(InpEmailAlert) SendMail("Supertrend MTF alignment", msg);
         g_last_alignment_alert_bar = newest_closed;
      }
      g_last_alignment_direction = new_alignment;
   }
   else if(ready_count > 0 && g_last_alignment_direction == 0)
   {
      if(buy_count == g_tfCount)       g_last_alignment_direction = 1;
      else if(sell_count == g_tfCount) g_last_alignment_direction = -1;
   }
}

//+------------------------------------------------------------------+
//| Render full draggable panel (or minimized title bar)             |
//+------------------------------------------------------------------+
void RenderPanel()
{
   ComputePanelMetrics();
   if(!TryApplyInitialCornerPlacement())
      return;
   ClampPanelPosition();

   int colH    = ScalePx(25);
   int rowH    = MathMax(18, ScalePx(27));
   int bgH     = g_minimized ? g_hdrH : g_panelH;

   int btnSz   = MathMax(16, MathMin(g_hdrH - 8, ScalePx(20)));
   int closeRelX = g_panelW - btnSz - ScalePx(6);
   int minRelX   = closeRelX - btnSz - ScalePx(4);
   int btnRelY   = (g_hdrH - btnSz) / 2;
   g_minBtnX     = g_panelX + minRelX;

   //--- Outer window frame & draggable header
   CreateRectangle(g_pfx + "bg",  0, 0, g_panelW, bgH,          InpBackgroundColor, InpPanelBorder, 0);
   CreateRectangle(g_pfx + "hdr", 1, 1, g_panelW - 2, g_hdrH - 2, InpHeaderColor,   InpHeaderColor, 1,
                   InpDraggable ? "Drag title bar to move dashboard" : "");
   UpdateHeaderAppearance();

   string dragTag = InpDraggable ? ":: " : "";
   CreateLabel(g_pfx + "TITLE", ScalePx(11), g_hdrH / 2,
               dragTag + "SUPERTREND MTF",
               InpTextColor, InpFontSize + 1, "Arial Bold", 5, ANCHOR_LEFT);
   CreateLabel(g_pfx + "SYMBOL", minRelX - ScalePx(8), g_hdrH / 2,
               _Symbol + " | CLOSED",
               InpMutedTextColor, MathMax(6, InpFontSize - 1), "Arial", 5, ANCHOR_RIGHT);

   if(g_minimized)
   {
      ObjectsDeleteAll(0, g_bodyPfx);
      CreateButton(g_pfx + "btn_min", minRelX, btnRelY, btnSz, btnSz, "+",
                   InpBackgroundColor, InpTextColor, InpPanelBorder,
                   InpFontSize, "Arial Bold", "Maximize Supertrend Dashboard");
      CreateButton(g_pfx + "btn_close", closeRelX, btnRelY, btnSz, btnSz, "x",
                   C'185,28,28', clrWhite, InpPanelBorder,
                   InpFontSize, "Arial Bold", "Close Supertrend Dashboard");
      ChartRedraw(0);
      return;
   }

   CreateButton(g_pfx + "btn_min", minRelX, btnRelY, btnSz, btnSz, "-",
                InpBackgroundColor, InpTextColor, InpPanelBorder,
                InpFontSize, "Arial Bold", "Minimize Supertrend Dashboard");
   CreateButton(g_pfx + "btn_close", closeRelX, btnRelY, btnSz, btnSz, "x",
                C'185,28,28', clrWhite, InpPanelBorder,
                InpFontSize, "Arial Bold", "Close Supertrend Dashboard");

   //--- Column positions & headers
   int tfX     = ScalePx(11);
   int tfW     = ScalePx(36);
   int trendX  = ScalePx(52);
   int trendW  = ScalePx(56);
   int atrX    = ScalePx(114);
   int levelX  = ScalePx(170);
   int distX   = ScalePx(234);
   int barsX   = ScalePx(304);

   int colY  = g_hdrH + colH / 2;
   int colFs = MathMax(6, InpFontSize - 1);
   CreateLabel(g_bodyPfx + "COL_TF",    tfX + (InpClickSwitch ? tfW / 2 : ScalePx(2)), colY,
               "TF",       InpMutedTextColor, colFs, "Arial Bold", 5, InpClickSwitch ? ANCHOR_CENTER : ANCHOR_LEFT);
   CreateLabel(g_bodyPfx + "COL_TREND", trendX + trendW / 2, colY,
               "TREND",    InpMutedTextColor, colFs, "Arial Bold", 5, ANCHOR_CENTER);
   CreateLabel(g_bodyPfx + "COL_ATR",   atrX,   colY, "ATR",      InpMutedTextColor, colFs, "Arial Bold", 5, ANCHOR_LEFT);
   CreateLabel(g_bodyPfx + "COL_LEVEL", levelX, colY, "ST LEVEL", InpMutedTextColor, colFs, "Arial Bold", 5, ANCHOR_LEFT);
   CreateLabel(g_bodyPfx + "COL_DIST",  distX,  colY, "DISTANCE", InpMutedTextColor, colFs, "Arial Bold", 5, ANCHOR_LEFT);
   CreateLabel(g_bodyPfx + "COL_BARS",  barsX + ScalePx(22), colY, "BARS", InpMutedTextColor, colFs, "Arial Bold", 5, ANCHOR_CENTER);

   //--- Timeframe rows
   int badgeH = rowH - ScalePx(6);
   int badgeY = ScalePx(3);

   for(int i = 0; i < g_tfCount; i++)
   {
      string suffix = IntegerToString(i);
      int row_y = g_hdrH + colH + i * rowH;
      int mid_y = row_y + rowH / 2;
      bool isCurTF = (g_tf[i].timeframe == _Period);

      CreateRectangle(g_bodyPfx + "ROW_BG_" + suffix, ScalePx(7), row_y,
                      g_panelW - ScalePx(14), rowH - 1, InpBackgroundColor, InpPanelBorder, 2);

      if(InpClickSwitch)
      {
         color tfBg  = isCurTF ? InpHeaderColor : InpBackgroundColor;
         color tfBrd = isCurTF ? InpTextColor   : InpPanelBorder;
         CreateButton(g_bodyPfx + "TF_BTN_" + suffix, tfX, row_y + badgeY,
                      tfW, badgeH, g_tf[i].label,
                      tfBg, InpTextColor, tfBrd, InpFontSize, "Arial Bold",
                      "Click to switch chart to " + g_tf[i].label);
      }
      else
      {
         CreateLabel(g_bodyPfx + "TF_" + suffix, tfX + ScalePx(2), mid_y,
                     g_tf[i].label, InpTextColor, InpFontSize, "Arial Bold", 5, ANCHOR_LEFT);
      }

      string trend_text       = "NO DATA";
      color  trend_text_color = InpNeutralColor;
      color  trend_bg         = InpNeutralCellColor;
      if(g_tf[i].data_ready)
      {
         if(g_tf[i].direction > 0)
         {
            trend_text       = "BUY";
            trend_text_color = InpBuyColor;
            trend_bg         = InpBuyCellColor;
         }
         else if(g_tf[i].direction < 0)
         {
            trend_text       = "SELL";
            trend_text_color = InpSellColor;
            trend_bg         = InpSellCellColor;
         }
      }

      CreateRectangle(g_bodyPfx + "TREND_BG_" + suffix, trendX, row_y + badgeY,
                      trendW, badgeH, trend_bg, trend_bg, 3);
      CreateLabel(g_bodyPfx + "TREND_" + suffix, trendX + trendW / 2, mid_y,
                  trend_text, trend_text_color, colFs, "Arial Bold", 5, ANCHOR_CENTER);

      string atr_text   = (g_tf[i].data_ready && InpShowATR)       ? DoubleToString(g_tf[i].atr_value, _Digits)        : "--";
      string level_text = (g_tf[i].data_ready && InpShowSTLevel)   ? DoubleToString(g_tf[i].supertrend_level, _Digits) : "--";
      string dist_text  = (g_tf[i].data_ready && InpShowDistance)  ? DoubleToString(g_tf[i].distance, _Digits)         : "--";
      string bars_text  = (g_tf[i].data_ready && InpShowTrendBars) ? IntegerToString(g_tf[i].trend_bars)               : "--";

      CreateLabel(g_bodyPfx + "ATR_" + suffix,   atrX,                mid_y, atr_text,   InpMutedTextColor, InpFontSize, "Arial", 5, ANCHOR_LEFT);
      CreateLabel(g_bodyPfx + "LEVEL_" + suffix, levelX,              mid_y, level_text, InpMutedTextColor, InpFontSize, "Arial", 5, ANCHOR_LEFT);
      CreateLabel(g_bodyPfx + "DIST_" + suffix,  distX,               mid_y, dist_text,  InpMutedTextColor, InpFontSize, "Arial", 5, ANCHOR_LEFT);
      CreateLabel(g_bodyPfx + "BARS_" + suffix,  barsX + ScalePx(22), mid_y, bars_text,  InpMutedTextColor, InpFontSize, "Arial", 5, ANCHOR_CENTER);
   }

   //--- Alignment footer
   if(InpShowAlignment)
   {
      int footer_y = g_hdrH + colH + g_tfCount * rowH + ScalePx(8);
      CreateRectangle(g_bodyPfx + "FOOTER_BG", ScalePx(7), footer_y,
                      g_panelW - ScalePx(14), ScalePx(55),
                      InpNeutralCellColor, InpPanelBorder, 2);

      string simple_str, weighted_str;
      color  simple_clr, weighted_clr;
      ComputeAlignmentStrings(simple_str, simple_clr, weighted_str, weighted_clr, false);

      CreateLabel(g_bodyPfx + "ALIGNMENT", ScalePx(14), footer_y + ScalePx(16),
                  simple_str, simple_clr, InpFontSize, "Arial Bold", 5, ANCHOR_LEFT);
      CreateLabel(g_bodyPfx + "WEIGHTED", ScalePx(14), footer_y + ScalePx(38),
                  weighted_str, weighted_clr, colFs, "Arial", 5, ANCHOR_LEFT);
   }

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Send a timeframe reversal alert                                  |
//+------------------------------------------------------------------+
void SendTrendAlert(const int index, const int new_direction)
{
   if(!InpEnableAlerts)
      return;
   if(new_direction > 0 && !InpAlertBUY)
      return;
   if(new_direction < 0 && !InpAlertSELL)
      return;

   string side = (new_direction > 0 ? "BUY" : "SELL");
   string msg  = StringFormat("%s %s Supertrend changed to %s | ATR: %s | ST: %s",
                              _Symbol, g_tf[index].label, side,
                              DoubleToString(g_tf[index].atr_value, _Digits),
                              DoubleToString(g_tf[index].supertrend_level, _Digits));

   if(InpPopupAlert) Alert(msg);
   if(InpSoundAlert) PlaySound(InpSoundFile);
   if(InpPushAlert)  SendNotification(msg);
   if(InpEmailAlert) SendMail("Supertrend MTF " + side, msg);
}

//+------------------------------------------------------------------+
//| Refresh timeframe states and detect confirmed reversals          |
//+------------------------------------------------------------------+
void UpdateTimeframe(const int i)
{
   int      direction = 0, trend_bars = 0;
   double   atr_value = 0.0, st_level = 0.0, distance = 0.0;
   datetime closed_time = 0;

   bool     was_initialized = g_tf[i].initialized;
   int      old_direction   = g_tf[i].direction;
   datetime old_closed_time = g_tf[i].last_closed_bar_time;

   datetime latest_closed = iTime(_Symbol, g_tf[i].timeframe, 1);
   if(was_initialized && g_tf[i].data_ready &&
      latest_closed > 0 && latest_closed == old_closed_time)
      return;

   if(!ReadTimeframeState(i, direction, atr_value, st_level,
                          distance, trend_bars, closed_time))
   {
      g_tf[i].data_ready = false;
      return;
   }

   g_tf[i].direction            = direction;
   g_tf[i].atr_value            = atr_value;
   g_tf[i].supertrend_level     = st_level;
   g_tf[i].distance             = distance;
   g_tf[i].trend_bars           = trend_bars;
   g_tf[i].last_closed_bar_time = closed_time;
   g_tf[i].data_ready           = true;
   g_tf[i].initialized          = true;

   if(was_initialized && old_closed_time > 0 &&
      closed_time != old_closed_time && direction != old_direction)
   {
      if(g_tf[i].last_alert_bar_time != closed_time)
      {
         SendTrendAlert(i, direction);
         g_tf[i].last_alert_bar_time = closed_time;
      }
   }
}

//+------------------------------------------------------------------+
//| Full data + alert + panel refresh                                |
//+------------------------------------------------------------------+
void RefreshDashboard(const bool redrawPanel = true)
{
   for(int i = 0; i < g_tfCount; i++)
      UpdateTimeframe(i);

   if(InpShowAlignment)
   {
      string s1, s2;
      color  c1, c2;
      ComputeAlignmentStrings(s1, c1, s2, c2, true);
   }

   if(redrawPanel)
      RenderPanel();
   else
      ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   g_mouseRefHeld = false;

   if(InpATRPeriod < 2 || InpATRMultiplier <= 0.0 ||
      InpHistoryBars < 100 ||
      InpFontSize < 6 || InpFontSize > 20 ||
      InpUpdateIntervalSeconds < 1 || InpUpdateIntervalSeconds > 60)
   {
      Print("Supertrend(drag_board): invalid input parameters.");
      return INIT_PARAMETERS_INCORRECT;
   }

   string uid = InpPanelID;
   StringTrimLeft(uid);
   StringTrimRight(uid);
   if(uid == "")
      uid = "STDB";
   uint uidHash = HashText(uid);

   g_shortName = (uid == "STDB") ? "Supertrend MTF (drag_board)"
                                 : StringFormat("Supertrend MTF (%s)", uid);
   IndicatorSetString(INDICATOR_SHORTNAME, g_shortName);

   // Deterministic prefixes without ChartID() so saved templates never leave orphaned objects
   g_basePfx  = StringFormat("STDB_%08X_", uidHash);
   g_pfx      = g_basePfx + "P_";
   g_bodyPfx  = g_pfx + "B_";
   g_gvPrefix = StringFormat("STDB_POS_%08X_%I64d_", uidHash, ChartID());

   SetupTimeframes();
   g_last_alignment_alert_bar = 0;
   g_last_alignment_direction = 0;

   for(int i = 0; i < g_tfCount; i++)
   {
      g_tf[i].atr_handle = iATR(_Symbol, g_tf[i].timeframe, InpATRPeriod);
      if(g_tf[i].atr_handle == INVALID_HANDLE)
      {
         Print("Supertrend(drag_board): failed to create ATR handle for ", g_tf[i].label,
               ". Error: ", GetLastError());
         ReleaseAllHandles();
         return INIT_FAILED;
      }
   }

   ComputePanelMetrics();
   g_minimized      = false;
   g_dragging       = false;
   g_headerHovered  = false;
   g_prevMouseState = 0;
   g_posInitialized = false;

   if(GlobalVariableCheck(g_gvPrefix + "X") && GlobalVariableCheck(g_gvPrefix + "Y") &&
      GlobalVariableCheck(g_gvPrefix + "InitX") && GlobalVariableCheck(g_gvPrefix + "InitY") &&
      GlobalVariableCheck(g_gvPrefix + "InitCorner") &&
      (int)GlobalVariableGet(g_gvPrefix + "InitX")      == InpDashboardX &&
      (int)GlobalVariableGet(g_gvPrefix + "InitY")      == InpDashboardY &&
      (int)GlobalVariableGet(g_gvPrefix + "InitCorner") == (int)InpDashboardCorner)
   {
      g_panelX = (int)GlobalVariableGet(g_gvPrefix + "X");
      g_panelY = (int)GlobalVariableGet(g_gvPrefix + "Y");
      if(GlobalVariableCheck(g_gvPrefix + "Min"))
         g_minimized = (GlobalVariableGet(g_gvPrefix + "Min") > 0.5);
      g_posInitialized = true;
   }
   else
   {
      if(TryApplyInitialCornerPlacement())
         SavePanelState();
   }

   g_origMouseScroll = (bool)ChartGetInteger(0, CHART_MOUSE_SCROLL);
   ST_AllocDragOwnerId();
   ST_AcquireMouseMoveRef();

   ObjectsDeleteAll(0, g_basePfx);
   EventSetTimer(InpUpdateIntervalSeconds);
   RefreshDashboard(true);

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Main indicator calculation                                       |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   ST_EnsureMouseMoveEnabled();
   return rates_total;
}

//+------------------------------------------------------------------+
//| Timer                                                            |
//+------------------------------------------------------------------+
void OnTimer()
{
   ST_EnsureMouseMoveEnabled();
   if(g_dragging)
      return;
   RefreshDashboard(true);
}

//+------------------------------------------------------------------+
//| Chart events: dragging, minimize/maximize, close & TF switching  |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE)
   {
      if(!g_posInitialized)
      {
         if(TryApplyInitialCornerPlacement())
            RenderPanel();
         return;
      }

      int oldX = g_panelX, oldY = g_panelY;
      ClampPanelPosition();
      if(g_panelX != oldX || g_panelY != oldY)
      {
         SavePanelState();
         RenderPanel();
      }
      return;
   }

   if(id == CHARTEVENT_OBJECT_CLICK)
   {
      if(sparam == g_pfx + "btn_close")
      {
         ST_RemoveSelf();
         return;
      }

      if(sparam == g_pfx + "btn_min")
      {
         ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
         if(g_dragging)
         {
            g_dragging = false;
            ST_ReleaseDragLock(true);
            ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
         }
         g_headerHovered = false;
         g_minimized     = !g_minimized;
         ObjectsDeleteAll(0, g_bodyPfx);
         ClampPanelPosition();
         SavePanelState();
         RenderPanel();
         return;
      }

      if(InpClickSwitch && StringFind(sparam, g_bodyPfx + "TF_BTN_") == 0)
      {
         ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
         int idx = (int)StringToInteger(StringSubstr(sparam, StringLen(g_bodyPfx + "TF_BTN_")));
         if(idx >= 0 && idx < g_tfCount && g_tf[idx].timeframe != _Period)
            ChartSetSymbolPeriod(0, _Symbol, g_tf[idx].timeframe);
         else
            ChartRedraw(0);
         return;
      }
   }

   if(id == CHARTEVENT_MOUSE_MOVE && InpDraggable)
   {
      int  mouseX     = (int)lparam;
      int  mouseY     = (int)dparam;
      int  mouseState = (int)StringToInteger(sparam);
      bool leftDown   = ((mouseState & 1) != 0);
      bool prevDown   = ((g_prevMouseState & 1) != 0);

      string lockKey  = ST_DragLockKey();
      bool   isLocked = GlobalVariableCheck(lockKey);

      if(!leftDown && !g_dragging)
      {
         if(isLocked)
         {
            g_staleLockTicks++;
            if(g_staleLockTicks >= 3)
            {
               GlobalVariableDel(lockKey);
               isLocked         = false;
               g_staleLockTicks = 0;
            }
         }
         else
            g_staleLockTicks = 0;
      }
      else
         g_staleLockTicks = 0;

      int hLeft = 0, hTop = 0, hRight = 0, hBottom = 0;
      GetHeaderScreenRect(hLeft, hTop, hRight, hBottom);
      bool overHeader = (mouseX >= hLeft && mouseX <= hRight &&
                         mouseY >= hTop  && mouseY <= hBottom);

      bool wantHover = overHeader && (!isLocked || g_dragging);
      if(wantHover != g_headerHovered)
      {
         g_headerHovered = wantHover;
         UpdateHeaderAppearance();
         ChartRedraw(0);
      }

      if(!prevDown && leftDown && overHeader && !isLocked)
      {
         ST_AcquireDragLock();
         g_dragging        = true;
         g_dragMouseX      = mouseX;
         g_dragMouseY      = mouseY;
         g_dragStartX      = g_panelX;
         g_dragStartY      = g_panelY;
         g_origMouseScroll = (bool)ChartGetInteger(0, CHART_MOUSE_SCROLL);
         ChartSetInteger(0, CHART_MOUSE_SCROLL, false);
         UpdateHeaderAppearance();
         ChartRedraw(0);
      }
      else if(g_dragging && leftDown)
      {
         int dx   = mouseX - g_dragMouseX;
         int dy   = mouseY - g_dragMouseY;
         int oldX = g_panelX, oldY = g_panelY;
         g_panelX = g_dragStartX + dx;
         g_panelY = g_dragStartY + dy;
         ClampPanelPosition();
         if(g_panelX != oldX || g_panelY != oldY)
            RenderPanel();
      }
      else if(g_dragging && !leftDown)
      {
         g_dragging = false;
         ST_ReleaseDragLock(true);
         ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
         SavePanelState();
         UpdateHeaderAppearance();
         ChartRedraw(0);
      }

      g_prevMouseState = mouseState;
   }
}

//+------------------------------------------------------------------+
//| Deinitialization                                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   ReleaseAllHandles();
   ST_ReleaseMouseMoveRef(reason);

   if(g_dragging)
   {
      g_dragging = false;
      ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
   }
   ST_ReleaseDragLock(false);

   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE || reason == REASON_TEMPLATE)
      ClearSavedPanelState();

   if(g_basePfx != "")
      ObjectsDeleteAll(0, g_basePfx);

   ChartRedraw(0);
}
//+------------------------------------------------------------------+
