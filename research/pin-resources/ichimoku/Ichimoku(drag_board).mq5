//+------------------------------------------------------------------+
//|                                         Ichimoku(drag_board).mq5 |
//|           Multi-symbol / Multi-timeframe Ichimoku Dashboard      |
//|  Draggable Panel with Signal & Value Selectors, Spin Controls,   |
//|  Minimize/Maximize, Close Button & Click-to-Switch Grid          |
//+------------------------------------------------------------------+
#property copyright "c. 2026, Forex-Station"
#property strict
#property link "https://forex-station.com/post1295588240.html#p1295588240"
#property version   "1.00"
#property description "Interactive Multi-Symbol / Multi-Timeframe Ichimoku Dashboard with Signal & Value dropdowns, Bar/Tenkan/Kijun/Senkou B step controls, and draggable panel."
#property indicator_chart_window
#property indicator_plots 0

//--- Dashboard selectors (set defaults in Properties OR change interactively on chart)
enum ENUM_ICHIMOKU_SIGNAL
{
   SIGNAL_TENKAN_KIJUN = 0,   // Tenkan crosses Kijun
   SIGNAL_SENKOU_CROSS = 1,   // Senkou A crosses B
   SIGNAL_VALUE_PRICE  = 2,   // Indicator crosses Price
   SIGNAL_THREE_LINES  = 3    // 3 line
};

enum ENUM_ICHIMOKU_VALUE
{
   VALUE_TENKAN    = 0,       // Tenkan-Sen
   VALUE_KIJUN     = 1,       // Kijun-Sen
   VALUE_SPAN_A    = 2,       // Span A
   VALUE_SPAN_B    = 3,       // Span B
   VALUE_CHIKOU    = 4,       // Chikou Span
   VALUE_A_MINUS_B = 5        // Span A - Span B
};

input group "=== Ichimoku Settings ==="
input string               InpSymbols        = "AUDCAD;AUDCHF;AUDJPY;AUDNZD;AUDUSD;CADCHF;CADJPY;CHFJPY;EURAUD;EURCAD;EURCHF;EURGBP;EURJPY;EURNZD;EURUSD;GBPAUD;GBPCAD;GBPCHF;GBPJPY;GBPNZD;GBPUSD;NZDCAD;NZDCHF;NZDJPY;NZDUSD;USDCAD;USDCHF;USDJPY;XAUUSD;"; // Symbols (separated by ";" or ",")
input string               InpTimeFrames     = "M1,M5,M15,M30,H1,H4,D1"; // Timeframes (separated by "," or ";")
input ENUM_ICHIMOKU_SIGNAL InpSignal         = SIGNAL_THREE_LINES; // Default Signal
input int                  InpBar            = 0;                  // Bar Shift (0 = current, 1 = closed)
input int                  InpTenkan         = 9;                  // Tenkan-Sen Period
input int                  InpKijun          = 26;                 // Kijun-Sen Period
input int                  InpSenkouB        = 52;                 // Senkou Span B Period
input ENUM_ICHIMOKU_VALUE  InpValue          = VALUE_TENKAN;       // Default Value Display

input group "=== Dashboard Behavior & Layout ==="
input string               InpPanelID        = "ICH_DASH";         // Panel ID (unique per instance on same chart)
input bool                 InpDraggable      = true;               // Draggable window by title bar
input bool                 InpClickSwitch    = true;               // Click cell/header to switch chart Symbol/TF
input int                  InpRefreshSeconds = 2;                  // Refresh interval (seconds)
input int                  InpCellWidth      = 74;                 // Column width (px)
input int                  InpRowHeight      = 19;                 // Data row height (px)
input int                  InpLeft           = 15;                 // Initial X offset (px)
input int                  InpTop            = 25;                 // Initial Y offset (px)
input int                  InpFontSize       = 8;                  // Font size (e.g. 7 or 8 for 28+ pairs)
input string               InpFont           = "Arial";            // Font family

input group "=== Dashboard Colors ==="
input color                InpTitleBarColor  = C'0,114,198';       // Window title bar color
input color                InpTitleTextColor = clrWhite;           // Window title bar text color
input color                InpPanelColor     = clrWhite;           // Window background
input color                InpCtrlBgColor    = C'245,246,248';     // Dropdown / button face background
input color                InpHeaderColor    = clrWhite;           // Column / inactive cell background
input color                InpTextColor      = clrBlack;           // Text color
input color                InpBullColor      = clrPaleGreen;       // Bullish cell color
input color                InpBearColor      = clrLightCoral;      // Bearish cell color
input color                InpNeutralColor   = clrWhite;           // Neutral cell color
input color                InpBorderColor    = clrSilver;          // Border color

ENUM_TIMEFRAMES g_allTfEnum[] =
{
   PERIOD_M1, PERIOD_M2, PERIOD_M3, PERIOD_M4, PERIOD_M5, PERIOD_M6,
   PERIOD_M10, PERIOD_M12, PERIOD_M15, PERIOD_M20, PERIOD_M30,
   PERIOD_H1, PERIOD_H2, PERIOD_H3, PERIOD_H4, PERIOD_H6, PERIOD_H8, PERIOD_H12,
   PERIOD_D1, PERIOD_W1, PERIOD_MN1
};
string g_allTfStr[] =
{
   "M1", "M2", "M3", "M4", "M5", "M6",
   "M10", "M12", "M15", "M20", "M30",
   "H1", "H2", "H3", "H4", "H6", "H8", "H12",
   "D1", "W1", "MN"
};

ENUM_TIMEFRAMES      g_timeframes[];
string               g_tf_names[];
int                  g_tf_count     = 0;

string               g_symbols[];
int                  g_handles[];
int                  g_symbol_count = 0;

string               PREFIX         = "ICH_DASH_";
string               MENU_PREFIX    = "ICH_DASH_MENU_";
string               g_gvPrefix     = "";
string               g_shortName    = "Ichimoku MTF Dashboard";

//--- Interactive runtime settings
ENUM_ICHIMOKU_SIGNAL g_signal       = SIGNAL_THREE_LINES;
ENUM_ICHIMOKU_VALUE  g_value        = VALUE_TENKAN;
int                  g_bar          = 0;
int                  g_tenkan       = 9;
int                  g_kijun        = 26;
int                  g_senkouB      = 52;
int                  g_openDropdown = 0; // 0=none, 1=signal menu, 2=value menu
int                  g_menuX        = 0;
int                  g_menuY        = 0;
int                  g_menuW        = 0;
int                  g_menuH        = 0;

//--- Interactive window drag & collapse state
int                  g_panelX          = 15;
int                  g_panelY          = 25;
int                  g_panelW          = 704;
int                  g_panelH          = 340;
int                  g_hdrH            = 24;
int                  g_tableY0         = 108;
bool                 g_minimized       = false;
bool                 g_dragging        = false;
bool                 g_headerHovered   = false;
int                  g_dragMouseX      = 0;
int                  g_dragMouseY      = 0;
int                  g_dragStartX      = 0;
int                  g_dragStartY      = 0;
int                  g_prevMouseState  = 0;
bool                 g_origMouseScroll = true;
bool                 g_mouseRefHeld    = false;
uint                 g_dragOwnerId     = 0;
int                  g_staleLockTicks  = 0;

//+------------------------------------------------------------------+
//| Utility Helpers                                                  |
//+------------------------------------------------------------------+
string SignalName(const ENUM_ICHIMOKU_SIGNAL sig)
{
   switch(sig)
   {
      case SIGNAL_TENKAN_KIJUN: return "Tenkan crosses Kijun";
      case SIGNAL_SENKOU_CROSS: return "Senkou A crosses B";
      case SIGNAL_VALUE_PRICE:  return "Indicator crosses Price";
      case SIGNAL_THREE_LINES:  return "3 line";
   }
   return "3 line";
}

string ValueName(const ENUM_ICHIMOKU_VALUE val)
{
   switch(val)
   {
      case VALUE_TENKAN:    return "Tenkan-Sen";
      case VALUE_KIJUN:     return "Kijun-Sen";
      case VALUE_SPAN_A:    return "Span A";
      case VALUE_SPAN_B:    return "Span B";
      case VALUE_CHIKOU:    return "Chikou Span";
      case VALUE_A_MINUS_B: return "Span A - Span B";
   }
   return "Tenkan-Sen";
}

string Trimmed(string s)
{
   StringTrimLeft(s);
   StringTrimRight(s);
   return s;
}

bool TryParseTimeFrame(string token, ENUM_TIMEFRAMES &outTf, string &outName)
{
   StringTrimLeft(token);
   StringTrimRight(token);
   StringToUpper(token);
   if(token == "")
      return false;
   if(token == "CURRENT")
   {
      outTf   = (ENUM_TIMEFRAMES)_Period;
      outName = "CUR";
      return true;
   }
   if(token == "MN1")
      token = "MN";

   int count = ArraySize(g_allTfEnum);
   for(int i = 0; i < count; i++)
   {
      if(token == g_allTfStr[i] || token == IntegerToString(PeriodSeconds(g_allTfEnum[i]) / 60))
      {
         outTf   = g_allTfEnum[i];
         outName = g_allTfStr[i];
         return true;
      }
   }
   return false;
}

bool SetupTimeframes()
{
   ArrayResize(g_timeframes, 0);
   ArrayResize(g_tf_names, 0);
   g_tf_count = 0;

   string tfStr = InpTimeFrames;
   StringReplace(tfStr, ";", ",");
   StringReplace(tfStr, " ", ",");
   StringTrimLeft(tfStr);
   StringTrimRight(tfStr);
   if(StringLen(tfStr) > 0 && StringSubstr(tfStr, StringLen(tfStr) - 1, 1) != ",")
      tfStr += ",";

   int s   = 0;
   int pos = StringFind(tfStr, ",", s);
   while(pos >= 0)
   {
      string tok = StringSubstr(tfStr, s, pos - s);
      StringTrimLeft(tok);
      StringTrimRight(tok);
      if(tok != "")
      {
         ENUM_TIMEFRAMES parsedTf = PERIOD_CURRENT;
         string          parsedName = "";
         if(TryParseTimeFrame(tok, parsedTf, parsedName))
         {
            bool dup = false;
            for(int k = 0; k < g_tf_count; k++)
            {
               if(g_timeframes[k] == parsedTf)
               {
                  dup = true;
                  break;
               }
            }
            if(!dup)
            {
               ArrayResize(g_timeframes, g_tf_count + 1);
               ArrayResize(g_tf_names,   g_tf_count + 1);
               g_timeframes[g_tf_count] = parsedTf;
               g_tf_names[g_tf_count]   = parsedName;
               g_tf_count++;
            }
         }
      }
      s = pos + 1;
      pos = StringFind(tfStr, ",", s);
   }

   // Fallback to defaults if empty or none parsed
   if(g_tf_count == 0)
   {
      ENUM_TIMEFRAMES defTfs[] = {PERIOD_M1, PERIOD_M5, PERIOD_M15, PERIOD_M30, PERIOD_H1, PERIOD_H4, PERIOD_D1};
      string defNames[]       = {"M1", "M5", "M15", "M30", "H1", "H4", "D1"};
      g_tf_count = 7;
      ArrayResize(g_timeframes, g_tf_count);
      ArrayResize(g_tf_names, g_tf_count);
      for(int i = 0; i < g_tf_count; i++)
      {
         g_timeframes[i] = defTfs[i];
         g_tf_names[i]   = defNames[i];
      }
   }
   return (g_tf_count > 0);
}

string BoldFontName()
{
   if(StringCompare(InpFont, "Arial", false) == 0 ||
      StringCompare(InpFont, "Tahoma", false) == 0 ||
      StringCompare(InpFont, "Verdana", false) == 0)
      return InpFont + " Bold";
   return InpFont;
}

color AdjustShade(const color baseClr, const int delta)
{
   int r = MathMax(0, MathMin(255, (int)(baseClr & 0x0000FF) + delta));
   int g = MathMax(0, MathMin(255, (int)((baseClr & 0x00FF00) >> 8) + delta));
   int b = MathMax(0, MathMin(255, (int)((baseClr & 0xFF0000) >> 16) + delta));
   return (color)((b << 16) | (g << 8) | r);
}

int CalcPanelWidth()
{
   int tfc  = MathMax(1, g_tf_count);
   int cols = tfc + 2;
   return MathMax(684, cols * InpCellWidth + 20);
}

int CalcCellWidth()
{
   int tfc    = MathMax(1, g_tf_count);
   int cols   = tfc + 2;
   int totalw = CalcPanelWidth();
   return (totalw - 20) / cols;
}

//+------------------------------------------------------------------+
//| State Persistence & Drag Locking                                 |
//+------------------------------------------------------------------+
void SavePanelState()
{
   if(g_gvPrefix == "")
      return;
   GlobalVariableSet(g_gvPrefix + "X",       (double)g_panelX);
   GlobalVariableSet(g_gvPrefix + "Y",       (double)g_panelY);
   GlobalVariableSet(g_gvPrefix + "Min",     g_minimized ? 1.0 : 0.0);
   GlobalVariableSet(g_gvPrefix + "InitX",   (double)InpLeft);
   GlobalVariableSet(g_gvPrefix + "InitY",   (double)InpTop);

   GlobalVariableSet(g_gvPrefix + "Sig",     (double)g_signal);
   GlobalVariableSet(g_gvPrefix + "Val",     (double)g_value);
   GlobalVariableSet(g_gvPrefix + "Bar",     (double)g_bar);
   GlobalVariableSet(g_gvPrefix + "Tenk",    (double)g_tenkan);
   GlobalVariableSet(g_gvPrefix + "Kij",     (double)g_kijun);
   GlobalVariableSet(g_gvPrefix + "SenB",    (double)g_senkouB);

   GlobalVariableSet(g_gvPrefix + "InitSig", (double)InpSignal);
   GlobalVariableSet(g_gvPrefix + "InitVal", (double)InpValue);
   GlobalVariableSet(g_gvPrefix + "InitBar", (double)InpBar);
   GlobalVariableSet(g_gvPrefix + "InitTen", (double)InpTenkan);
   GlobalVariableSet(g_gvPrefix + "InitKij", (double)InpKijun);
   GlobalVariableSet(g_gvPrefix + "InitSB",  (double)InpSenkouB);
}

void ClearPanelState()
{
   if(g_gvPrefix == "")
      return;
   GlobalVariableDel(g_gvPrefix + "X");
   GlobalVariableDel(g_gvPrefix + "Y");
   GlobalVariableDel(g_gvPrefix + "Min");
   GlobalVariableDel(g_gvPrefix + "InitX");
   GlobalVariableDel(g_gvPrefix + "InitY");
   GlobalVariableDel(g_gvPrefix + "Sig");
   GlobalVariableDel(g_gvPrefix + "Val");
   GlobalVariableDel(g_gvPrefix + "Bar");
   GlobalVariableDel(g_gvPrefix + "Tenk");
   GlobalVariableDel(g_gvPrefix + "Kij");
   GlobalVariableDel(g_gvPrefix + "SenB");
   GlobalVariableDel(g_gvPrefix + "InitSig");
   GlobalVariableDel(g_gvPrefix + "InitVal");
   GlobalVariableDel(g_gvPrefix + "InitBar");
   GlobalVariableDel(g_gvPrefix + "InitTen");
   GlobalVariableDel(g_gvPrefix + "InitKij");
   GlobalVariableDel(g_gvPrefix + "InitSB");
}

string ICH_DragLockKey()
{
   return StringFormat("MT5_DRAG_ACTIVE_%I64d", ChartID());
}

void ICH_AllocDragOwnerId()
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

void ICH_AcquireDragLock()
{
   string lockKey = ICH_DragLockKey();
   GlobalVariableSet(lockKey, (double)g_dragOwnerId);
   GlobalVariableTemp(lockKey);
   g_staleLockTicks = 0;
}

void ICH_ReleaseDragLock(const bool force = false)
{
   string lockKey = ICH_DragLockKey();
   if(!GlobalVariableCheck(lockKey))
      return;
   if(force || (uint)GlobalVariableGet(lockKey) == g_dragOwnerId)
      GlobalVariableDel(lockKey);
}

string ICH_MouseMoveRefKey()
{
   return StringFormat("MT5_DRAG_MM_REF_%I64d", ChartID());
}

int ICH_CountAllChartIndicators()
{
   int total   = 0;
   int windows = (int)ChartGetInteger(0, CHART_WINDOWS_TOTAL);
   for(int w = 0; w < windows; w++)
      total += ChartIndicatorsTotal(0, w);
   return total;
}

void ICH_AcquireMouseMoveRef()
{
   if(!InpDraggable || g_mouseRefHeld)
      return;
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
   string refKey = ICH_MouseMoveRefKey();
   int    curRef = GlobalVariableCheck(refKey) ? MathMax(0, (int)GlobalVariableGet(refKey)) : 0;
   GlobalVariableSet(refKey, (double)(curRef + 1));
   GlobalVariableTemp(refKey);
   g_mouseRefHeld = true;
}

void ICH_ReleaseMouseMoveRef(const int reason)
{
   if(!g_mouseRefHeld)
      return;
   g_mouseRefHeld = false;
   string refKey  = ICH_MouseMoveRefKey();
   int    nextRef = GlobalVariableCheck(refKey) ? MathMax(0, (int)GlobalVariableGet(refKey) - 1) : 0;
   if(nextRef > 0)
   {
      GlobalVariableSet(refKey, (double)nextRef);
      GlobalVariableTemp(refKey);
   }
   else
   {
      GlobalVariableDel(refKey);
      if(reason == REASON_REMOVE && ICH_CountAllChartIndicators() <= 1)
         ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false);
   }
}

void ICH_EnsureMouseMoveEnabled()
{
   if(InpDraggable && !(bool)ChartGetInteger(0, CHART_EVENT_MOUSE_MOVE))
      ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
}

int CalcActiveWidth()
{
   int fullW = MathMax(g_panelW, 240);
   return g_minimized ? MathMin(fullW, 240) : fullW;
}

void ClampPanelPosition()
{
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(cw <= 0 || ch <= 0)
      return;

   int effW = CalcActiveWidth();
   int effH = g_minimized ? g_hdrH : MathMax(g_hdrH, g_panelH);
   int minX = 4;
   int minY = 4;
   int maxX = MathMax(minX, cw - effW - 4);
   int maxY = MathMax(minY, ch - effH - 4);

   g_panelX = MathMax(minX, MathMin(maxX, g_panelX));
   g_panelY = MathMax(minY, MathMin(maxY, g_panelY));
}

void GetHeaderScreenRect(int &left, int &top, int &right, int &bottom)
{
   int curW  = CalcActiveWidth();
   int btnSz = g_hdrH - 6;
   int minX  = g_panelX + curW - btnSz - 4 - btnSz - 3;
   left   = g_panelX;
   top    = g_panelY;
   right  = MathMax(left + 40, minX - 2);
   bottom = g_panelY + g_hdrH;
}

void RepositionAllObjects(const int dx, const int dy)
{
   if(dx == 0 && dy == 0)
      return;

   int prefLen = StringLen(PREFIX);
   int menuLen = StringLen(MENU_PREFIX);
   int total   = ObjectsTotal(0, 0, -1);
   for(int i = 0; i < total; i++)
   {
      string name = ObjectName(0, i, 0, -1);
      if(StringSubstr(name, 0, prefLen) != PREFIX &&
         StringSubstr(name, 0, menuLen) != MENU_PREFIX)
         continue;

      int curX = (int)ObjectGetInteger(0, name, OBJPROP_XDISTANCE);
      int curY = (int)ObjectGetInteger(0, name, OBJPROP_YDISTANCE);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, curX + dx);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, curY + dy);
   }
   ChartRedraw(0);
}

void UpdateHeaderAppearance()
{
   string hdr = PREFIX + "HDR";
   if(ObjectFind(0, hdr) < 0)
      return;

   color bgCol = InpTitleBarColor;
   if(g_dragging)
      bgCol = AdjustShade(InpTitleBarColor, -22);
   else if(g_headerHovered)
      bgCol = AdjustShade(InpTitleBarColor, 18);

   ObjectSetInteger(0, hdr, OBJPROP_BGCOLOR, bgCol);
   ObjectSetInteger(0, hdr, OBJPROP_COLOR,   bgCol);
}

//+------------------------------------------------------------------+
//| Indicator Handle Management                                      |
//+------------------------------------------------------------------+
void ReleaseHandles()
{
   for(int i = 0; i < ArraySize(g_handles); i++)
   {
      if(g_handles[i] != INVALID_HANDLE)
      {
         IndicatorRelease(g_handles[i]);
         g_handles[i] = INVALID_HANDLE;
      }
   }
}

void CreateHandles()
{
   ReleaseHandles();
   if(g_symbol_count <= 0 || g_tf_count <= 0)
      return;

   ArrayResize(g_handles, g_symbol_count * g_tf_count);
   for(int s = 0; s < g_symbol_count; s++)
   {
      for(int t = 0; t < g_tf_count; t++)
      {
         int index = s * g_tf_count + t;
         g_handles[index] = iIchimoku(g_symbols[s], g_timeframes[t],
                                      g_tenkan, g_kijun, g_senkouB);
         if(g_handles[index] == INVALID_HANDLE)
            Print("Failed Ichimoku handle: ", g_symbols[s], " ",
                  g_tf_names[t], " error=", GetLastError());
      }
   }
}

void RemoveSelf()
{
   if(g_dragging)
   {
      g_dragging = false;
      ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
   }
   ICH_ReleaseDragLock(true);
   ClearPanelState();
   ObjectsDeleteAll(0, PREFIX);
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

//+------------------------------------------------------------------+
//| UI Primitive Builders                                            |
//+------------------------------------------------------------------+
void DeleteDashboardObjects()
{
   ObjectsDeleteAll(0, PREFIX);
}

void CloseDropdownMenu()
{
   g_openDropdown = 0;
   g_menuX = g_menuY = g_menuW = g_menuH = 0;
   ObjectsDeleteAll(0, MENU_PREFIX);
}

bool IsPointInDropdownUI(const int px, const int py)
{
   if(g_minimized)
      return false;

   int ddX = g_panelX + 52;
   int ddW = 168;
   int r1Y = g_panelY + 24;
   int r2Y = g_panelY + 48;

   if(px >= ddX && px <= ddX + ddW)
   {
      if(py >= r1Y && py <= r1Y + 20)
         return true;
      if(py >= r2Y && py <= r2Y + 20)
         return true;
   }

   if(g_openDropdown != 0 && g_menuW > 0 && g_menuH > 0)
   {
      if(px >= g_menuX && px <= g_menuX + g_menuW &&
         py >= g_menuY && py <= g_menuY + g_menuH)
         return true;
   }
   return false;
}

void MakeRect(const string name, const int x, const int y, const int w, const int h,
              const color bg, const color border, const int zorder = 1)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER,      CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_BACK,        false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE,  false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED,    false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN,      true);
      ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES,  OBJ_ALL_PERIODS);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,     w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,     h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,   bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR,     border);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,    zorder);
}

void MakeLabel(const string name, const string value, const int x, const int y,
               const color clr, const int size = -1, const int zorder = 4,
               const string fontName = "",
               const ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BACK,       false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED,   false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
      ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   }
   ObjectSetInteger(0, name, OBJPROP_ANCHOR,    anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_COLOR,     clr);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,  (size > 0 ? size : InpFontSize));
   ObjectSetString (0, name, OBJPROP_FONT,      (fontName != "" ? fontName : InpFont));
   ObjectSetString (0, name, OBJPROP_TEXT,      value);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,    zorder);
}

void MakeButton(const string name, const string text, const int x, const int y,
                const int w, const int h, const color bgClr, const color txtClr,
                const color brdClr, const int fontSize, const int zorder = 10,
                const ENUM_BORDER_TYPE borderType = BORDER_FLAT,
                const string fontName = "", const string tip = "")
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BACK,       false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED,   false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
      ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   }
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE,  borderType);
   ObjectSetInteger(0, name, OBJPROP_STATE,        false);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,    x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,    y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,        w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,        h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,      bgClr);
   ObjectSetInteger(0, name, OBJPROP_COLOR,        txtClr);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, brdClr);
   ObjectSetString (0, name, OBJPROP_FONT,         (fontName != "" ? fontName : InpFont));
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,     fontSize);
   ObjectSetString (0, name, OBJPROP_TEXT,         text);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,       zorder);
   if(tip != "")
      ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
}

void MakeEdit(const string name, const string text, const int x, const int y,
              const int w, const int h, const int fontSize, const int zorder = 10)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_EDIT, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER,      CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_ALIGN,       ALIGN_CENTER);
      ObjectSetInteger(0, name, OBJPROP_READONLY,    false);
      ObjectSetInteger(0, name, OBJPROP_BACK,        false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE,  false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED,    false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN,      true);
      ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES,  OBJ_ALL_PERIODS);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,    x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,    y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,        w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,        h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,      InpPanelColor);
   ObjectSetInteger(0, name, OBJPROP_COLOR,        InpTextColor);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, InpBorderColor);
   ObjectSetString (0, name, OBJPROP_FONT,         InpFont);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,     fontSize);
   ObjectSetString (0, name, OBJPROP_TEXT,         text);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,       zorder);
}

void MakeSpinControl(const string tag, const string labelTxt, const int labelW,
                     const int val, const int lblX, const int y, const int editW)
{
   int ctrlFs = MathMax(6, InpFontSize - 1);
   int h      = 20;
   int btnW   = 15;
   int halfH  = h / 2;
   int editX  = lblX + labelW;
   int spinX  = editX + editW - 1;

   MakeLabel (PREFIX + "LBL_" + tag, labelTxt, lblX, y + 3, InpTextColor, ctrlFs, 4);
   MakeEdit  (PREFIX + "EDT_" + tag, IntegerToString(val), editX, y, editW, h, ctrlFs, 10);
   MakeButton(PREFIX + "UP_"  + tag, ShortToString((ushort)0x25B2), spinX, y, btnW, halfH,
              InpCtrlBgColor, InpTextColor, InpBorderColor, MathMax(5, ctrlFs - 2), 11, BORDER_FLAT, "Arial", "Increase " + labelTxt);
   MakeButton(PREFIX + "DN_"  + tag, ShortToString((ushort)0x25BC), spinX, y + halfH, btnW, h - halfH,
              InpCtrlBgColor, InpTextColor, InpBorderColor, MathMax(5, ctrlFs - 2), 11, BORDER_FLAT, "Arial", "Decrease " + labelTxt);
}

void DrawOpenDropdownMenu(const bool forceRebuild = true)
{
   if(forceRebuild)
      ObjectsDeleteAll(0, MENU_PREFIX);

   if(g_minimized || g_openDropdown == 0)
   {
      g_menuX = g_menuY = g_menuW = g_menuH = 0;
      return;
   }

   int ctrlFs = MathMax(6, InpFontSize - 1);
   int dropW  = 168;
   int dropX  = g_panelX + 52;
   int itemH  = 20;
   int chartH = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);

   if(g_openDropdown == 1)
   {
      int menuH = 4 * itemH + 2;
      int menuY = g_panelY + 44;
      if(chartH > 0 && menuY + menuH > chartH - 4)
         menuY = MathMax(4, g_panelY + 24 - menuH);

      g_menuX = dropX; g_menuY = menuY; g_menuW = dropW; g_menuH = menuH;
      MakeRect(MENU_PREFIX + "BG", dropX, menuY, dropW, menuH, InpPanelColor, C'80,120,170', 99);
      for(int i = 0; i < 4; i++)
      {
         bool isSel = ((int)g_signal == i);
         color bg   = isSel ? C'210,228,252' : InpPanelColor;
         string fn  = isSel ? BoldFontName() : InpFont;
         MakeButton(MENU_PREFIX + "SIG_" + IntegerToString(i),
                    SignalName((ENUM_ICHIMOKU_SIGNAL)i),
                    dropX + 1, menuY + 1 + i * itemH, dropW - 2, itemH,
                    bg, InpTextColor, InpBorderColor, ctrlFs, 100, BORDER_FLAT, fn);
      }
   }
   else if(g_openDropdown == 2)
   {
      int menuH = 6 * itemH + 2;
      int menuY = g_panelY + 68;
      if(chartH > 0 && menuY + menuH > chartH - 4)
         menuY = MathMax(4, g_panelY + 48 - menuH);

      g_menuX = dropX; g_menuY = menuY; g_menuW = dropW; g_menuH = menuH;
      MakeRect(MENU_PREFIX + "BG", dropX, menuY, dropW, menuH, InpPanelColor, C'80,120,170', 99);
      for(int i = 0; i < 6; i++)
      {
         bool isSel = ((int)g_value == i);
         color bg   = isSel ? C'210,228,252' : InpPanelColor;
         string fn  = isSel ? BoldFontName() : InpFont;
         MakeButton(MENU_PREFIX + "VAL_" + IntegerToString(i),
                    ValueName((ENUM_ICHIMOKU_VALUE)i),
                    dropX + 1, menuY + 1 + i * itemH, dropW - 2, itemH,
                    bg, InpTextColor, InpBorderColor, ctrlFs, 100, BORDER_FLAT, fn);
      }
   }
}

void DrawDashboardLayout()
{
   g_panelW  = CalcPanelWidth();
   g_hdrH    = 24;
   g_tableY0 = 84;
   g_panelH  = g_tableY0 + 4 + g_symbol_count * InpRowHeight + 2;

   ClampPanelPosition();
   int x    = g_panelX;
   int y    = g_panelY;
   int curW = CalcActiveWidth();
   int bgH  = g_minimized ? g_hdrH : g_panelH;

   //--- Outer window border & blue title bar
   MakeRect(PREFIX + "BG",  x,     y,     curW,     bgH,        InpPanelColor,    InpTitleBarColor, 0);
   MakeRect(PREFIX + "HDR", x + 1, y + 1, curW - 2, g_hdrH - 2, InpTitleBarColor, InpTitleBarColor, 1);
   UpdateHeaderAppearance();

   string dragTag = InpDraggable ? ":: " : "";
   MakeLabel(PREFIX + "TITLE", dragTag + "ICHIMOKU KINKO HYO",
             x + 8, y + (g_hdrH / 2), InpTitleTextColor, MathMax(7, InpFontSize), 4, BoldFontName(), ANCHOR_LEFT);
   if(InpDraggable)
      ObjectSetString(0, PREFIX + "HDR", OBJPROP_TOOLTIP, "Drag title bar to move dashboard");

   int btnSz  = g_hdrH - 6;
   int closeX = x + curW - btnSz - 4;
   int minX   = closeX - btnSz - 3;
   int btnY   = y + 3;

   if(g_minimized)
   {
      ObjectsDeleteAll(0, PREFIX + "BODY_");
      ObjectsDeleteAll(0, PREFIX + "EDT_");
      ObjectsDeleteAll(0, PREFIX + "UP_");
      ObjectsDeleteAll(0, PREFIX + "DN_");
      ObjectsDeleteAll(0, PREFIX + "LBL_");
      ObjectsDeleteAll(0, PREFIX + "HEAD_");
      ObjectsDeleteAll(0, PREFIX + "SYM_");
      ObjectsDeleteAll(0, PREFIX + "CELL_");
      CloseDropdownMenu();

      MakeButton(PREFIX + "BTN_MIN", "+", minX, btnY, btnSz, btnSz,
                 InpCtrlBgColor, InpTextColor, InpBorderColor, InpFontSize, 15, BORDER_FLAT, BoldFontName(), "Maximize Dashboard");
      MakeButton(PREFIX + "BTN_CLOSE", "x", closeX, btnY, btnSz, btnSz,
                 C'185,35,35', clrWhite, InpBorderColor, InpFontSize, 15, BORDER_FLAT, BoldFontName(), "Close Dashboard");
      ChartRedraw(0);
      return;
   }

   MakeButton(PREFIX + "BTN_MIN", "-", minX, btnY, btnSz, btnSz,
              InpCtrlBgColor, InpTextColor, InpBorderColor, InpFontSize, 15, BORDER_FLAT, BoldFontName(), "Minimize Dashboard");
   MakeButton(PREFIX + "BTN_CLOSE", "x", closeX, btnY, btnSz, btnSz,
              C'185,35,35', clrWhite, InpBorderColor, InpFontSize, 15, BORDER_FLAT, BoldFontName(), "Close Dashboard");

   //--- Controls font size
   int ctrlFs = MathMax(6, InpFontSize - 1);

   //--- Row 1 Controls: Signal dropdown + Bar + Tenkan-Sen + Kijun-Sen + Senkou Span B
   int r1Y   = y + 24;
   int dropW = 168;
   MakeLabel (PREFIX + "BODY_SIG_L", "Signal", x + 12, r1Y + 3, InpTextColor, ctrlFs, 4);
   MakeButton(PREFIX + "BODY_SIG_DD", " " + SignalName(g_signal) + "  " + ShortToString((ushort)0x25BC),
              x + 52, r1Y, dropW, 20, InpPanelColor, InpTextColor, InpBorderColor, ctrlFs, 10, BORDER_FLAT, InpFont,
              "Click to choose Ichimoku signal mode");

   MakeSpinControl("BAR",  "Bar",           24, g_bar,     x + 230, r1Y, 28);
   MakeSpinControl("TENK", "Tenkan-Sen",    68, g_tenkan,  x + 306, r1Y, 30);
   MakeSpinControl("KIJ",  "Kijun-Sen",     56, g_kijun,   x + 424, r1Y, 30);
   MakeSpinControl("SENB", "Senkou Span B", 82, g_senkouB, x + 534, r1Y, 32);

   //--- Row 2 Controls: Value dropdown
   int r2Y = y + 48;
   MakeLabel (PREFIX + "BODY_VAL_L", "Value", x + 12, r2Y + 3, InpTextColor, ctrlFs, 4);
   MakeButton(PREFIX + "BODY_VAL_DD", " " + ValueName(g_value) + "  " + ShortToString((ushort)0x25BC),
              x + 52, r2Y, dropW, 20, InpPanelColor, InpTextColor, InpBorderColor, ctrlFs, 10, BORDER_FLAT, InpFont,
              "Click to choose displayed indicator value");

   //--- Column headers (Dynamic TFs, price)
   int cols  = g_tf_count + 2;
   int cellW = CalcCellWidth();
   int hdrY  = y + g_tableY0 - 2;

   for(int c = 1; c < cols; c++)
   {
      int    cx  = x + 10 + c * cellW + (cellW / 2);
      string txt = (c <= g_tf_count) ? g_tf_names[c - 1] : "price";
      MakeLabel(PREFIX + "HEAD_" + IntegerToString(c), txt, cx, hdrY,
                InpTextColor, InpFontSize, 4, InpFont, ANCHOR_CENTER);
   }

   DrawOpenDropdownMenu();
}

//+------------------------------------------------------------------+
//| Ichimoku Calculation & Signal Engine                             |
//+------------------------------------------------------------------+
bool ReadBufferValue(const int handle, const int buffer, const int shift, double &value)
{
   value = EMPTY_VALUE;
   if(handle == INVALID_HANDLE || shift < 0)
      return false;
   double temp[1];
   ResetLastError();
   int copied = CopyBuffer(handle, buffer, shift, 1, temp);
   if(copied != 1 || temp[0] == EMPTY_VALUE || !MathIsValidNumber(temp[0]))
      return false;
   value = temp[0];
   return true;
}

bool ReadPrice(const string symbol, const ENUM_TIMEFRAMES tf, const int shift, double &close_price)
{
   MqlRates rr[1];
   if(CopyRates(symbol, tf, shift, 1, rr) != 1)
      return false;
   close_price = rr[0].close;
   return true;
}

int GetSignal(const double close_price,
              const double past_close,
              const double tenkan,
              const double kijun,
              const double span_a,
              const double span_b)
{
   if(g_signal == SIGNAL_TENKAN_KIJUN)
   {
      if(tenkan > kijun) return 1;
      if(tenkan < kijun) return -1;
      return 0;
   }

   if(g_signal == SIGNAL_SENKOU_CROSS)
   {
      if(span_a > span_b) return 1;
      if(span_a < span_b) return -1;
      return 0;
   }

   if(g_signal == SIGNAL_VALUE_PRICE)
   {
      switch(g_value)
      {
         case VALUE_TENKAN:
            if(tenkan == EMPTY_VALUE) return 0;
            if(close_price > tenkan) return 1;
            if(close_price < tenkan) return -1;
            return 0;

         case VALUE_KIJUN:
            if(kijun == EMPTY_VALUE) return 0;
            if(close_price > kijun) return 1;
            if(close_price < kijun) return -1;
            return 0;

         case VALUE_SPAN_A:
            if(span_a == EMPTY_VALUE) return 0;
            if(close_price > span_a) return 1;
            if(close_price < span_a) return -1;
            return 0;

         case VALUE_SPAN_B:
            if(span_b == EMPTY_VALUE) return 0;
            if(close_price > span_b) return 1;
            if(close_price < span_b) return -1;
            return 0;

         case VALUE_CHIKOU:
            if(past_close == EMPTY_VALUE) return 0;
            if(close_price > past_close) return 1;
            if(close_price < past_close) return -1;
            return 0;

         case VALUE_A_MINUS_B:
         {
            if(span_a == EMPTY_VALUE || span_b == EMPTY_VALUE) return 0;
            double diff = span_a - span_b;
            if(diff > 0.0) return 1;
            if(diff < 0.0) return -1;
            return 0;
         }
      }
      return 0;
   }

   // 3 line: Tenkan/Kijun alignment AND Price beyond Kumo Cloud
   double cloud_top    = MathMax(span_a, span_b);
   double cloud_bottom = MathMin(span_a, span_b);
   if(tenkan > kijun && close_price > cloud_top)    return 1;
   if(tenkan < kijun && close_price < cloud_bottom) return -1;
   return 0;
}

bool GetSelectedValues(const int handle, const string symbol, const ENUM_TIMEFRAMES tf,
                       const int shift, const double close_price,
                       double &selected, double &past_close,
                       double &tenkan, double &kijun,
                       double &span_a, double &span_b)
{
   selected   = EMPTY_VALUE;
   past_close = EMPTY_VALUE;
   tenkan     = EMPTY_VALUE;
   kijun      = EMPTY_VALUE;
   span_a     = EMPTY_VALUE;
   span_b     = EMPTY_VALUE;

   int cloud_shift = shift + g_kijun;

   switch(g_value)
   {
      case VALUE_TENKAN:
         if(!ReadBufferValue(handle, 0, shift, selected)) return false;
         tenkan = selected;
         break;
      case VALUE_KIJUN:
         if(!ReadBufferValue(handle, 1, shift, selected)) return false;
         kijun = selected;
         break;
      case VALUE_SPAN_A:
         if(!ReadBufferValue(handle, 2, cloud_shift, selected)) return false;
         span_a = selected;
         break;
      case VALUE_SPAN_B:
         if(!ReadBufferValue(handle, 3, cloud_shift, selected)) return false;
         span_b = selected;
         break;
      case VALUE_CHIKOU:
         selected = close_price;
         break;
      case VALUE_A_MINUS_B:
         if(!ReadBufferValue(handle, 2, cloud_shift, span_a) ||
            !ReadBufferValue(handle, 3, cloud_shift, span_b))
            return false;
         selected = span_a - span_b;
         break;
      default:
         if(!ReadBufferValue(handle, 0, shift, selected)) return false;
         tenkan = selected;
         break;
   }

   if(tenkan == EMPTY_VALUE) ReadBufferValue(handle, 0, shift, tenkan);
   if(kijun  == EMPTY_VALUE) ReadBufferValue(handle, 1, shift, kijun);
   if(span_a == EMPTY_VALUE) ReadBufferValue(handle, 2, cloud_shift, span_a);
   if(span_b == EMPTY_VALUE) ReadBufferValue(handle, 3, cloud_shift, span_b);

   if(g_signal == SIGNAL_VALUE_PRICE && g_value == VALUE_CHIKOU)
      ReadPrice(symbol, tf, shift + g_kijun, past_close);

   return (selected != EMPTY_VALUE && MathIsValidNumber(selected));
}

//+------------------------------------------------------------------+
//| Populate Cells (Skips cleanly when minimized)                    |
//+------------------------------------------------------------------+
void RefreshDashboard()
{
   if(g_minimized || g_symbol_count <= 0)
      return;

   int cellW = CalcCellWidth();
   int x0    = g_panelX + 10;
   int y0    = g_panelY + g_tableY0 + 4;

   for(int s = 0; s < g_symbol_count; s++)
   {
      string symbol = g_symbols[s];
      int digits    = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
      if(digits < 0)
         digits = _Digits;

      int rowY = y0 + s * InpRowHeight;
      MakeLabel(PREFIX + "SYM_" + IntegerToString(s), symbol,
                x0 + 8, rowY + (InpRowHeight / 2), InpTextColor, InpFontSize, 4, InpFont, ANCHOR_LEFT);

      for(int t = 0; t < g_tf_count; t++)
      {
         int    handle = g_handles[s * g_tf_count + t];
         double close_price = 0, past_close = EMPTY_VALUE;
         double selected = 0, tenkan = 0, kijun = 0, span_a = 0, span_b = 0;

         int cellx = x0 + (t + 1) * cellW;
         string cellName = PREFIX + "CELL_" + IntegerToString(s) + "_" + IntegerToString(t + 1);

         if(handle == INVALID_HANDLE || BarsCalculated(handle) <= g_bar ||
            !ReadPrice(symbol, g_timeframes[t], g_bar, close_price))
         {
            MakeButton(cellName, "WAIT", cellx, rowY, cellW - 2, InpRowHeight - 1,
                       InpNeutralColor, clrGray, InpBorderColor, InpFontSize, 5, BORDER_RAISED, InpFont);
            continue;
         }

         if(!GetSelectedValues(handle, symbol, g_timeframes[t], g_bar, close_price,
                               selected, past_close, tenkan, kijun, span_a, span_b))
         {
            MakeButton(cellName, "WAIT", cellx, rowY, cellW - 2, InpRowHeight - 1,
                       InpNeutralColor, clrGray, InpBorderColor, InpFontSize, 5, BORDER_RAISED, InpFont);
            continue;
         }

         int  direction    = 0;
         bool signal_ready = true;
         if(g_signal == SIGNAL_TENKAN_KIJUN)
            signal_ready = (tenkan != EMPTY_VALUE && kijun != EMPTY_VALUE);
         else if(g_signal == SIGNAL_SENKOU_CROSS)
            signal_ready = (span_a != EMPTY_VALUE && span_b != EMPTY_VALUE);
         else if(g_signal == SIGNAL_THREE_LINES)
            signal_ready = (tenkan != EMPTY_VALUE && kijun != EMPTY_VALUE &&
                            span_a != EMPTY_VALUE && span_b != EMPTY_VALUE);

         if(signal_ready)
            direction = GetSignal(close_price, past_close, tenkan, kijun, span_a, span_b);

         color bg = InpNeutralColor;
         if(direction > 0)      bg = InpBullColor;
         else if(direction < 0) bg = InpBearColor;

         string tip = InpClickSwitch ? StringFormat("Switch chart to %s %s", symbol, g_tf_names[t]) : "";
         MakeButton(cellName, DoubleToString(selected, digits),
                    cellx, rowY, cellW - 2, InpRowHeight - 1,
                    bg, InpTextColor, InpBorderColor, InpFontSize, 5, BORDER_RAISED, InpFont, tip);
      }

      MqlTick tick;
      string price_text = "--";
      if(SymbolInfoTick(symbol, tick))
         price_text = DoubleToString(tick.bid, digits);

      int pxX = x0 + (g_tf_count + 1) * cellW;
      MakeButton(PREFIX + "CELL_" + IntegerToString(s) + "_" + IntegerToString(g_tf_count + 1),
                 price_text, pxX, rowY, cellW - 2, InpRowHeight - 1,
                 InpNeutralColor, InpTextColor, InpBorderColor, InpFontSize, 5, BORDER_RAISED, InpFont,
                 InpClickSwitch ? ("Switch chart to " + symbol) : "");
   }

   if(g_openDropdown != 0)
      DrawOpenDropdownMenu(false);

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   g_mouseRefHeld = false;

   if(InpTenkan < 1 || InpKijun < 1 || InpSenkouB < 1 ||
      InpBar < 0 || InpRefreshSeconds < 1 ||
      InpCellWidth < 40 || InpRowHeight < 15 || InpFontSize < 6)
      return INIT_PARAMETERS_INCORRECT;

   if(!SetupTimeframes())
   {
      Print("Ichimoku Dashboard: No valid timeframes configured in InpTimeFrames!");
      return INIT_PARAMETERS_INCORRECT;
   }

   string pid = InpPanelID;
   StringTrimLeft(pid);
   StringTrimRight(pid);
   if(StringLen(pid) == 0)
      pid = "ICH_DASH";

   if(pid == "ICH_DASH")
   {
      PREFIX      = "ICH_DASH_";
      MENU_PREFIX = "ICH_DASH_MENU_";
      g_shortName = "Ichimoku MTF Dashboard";
      g_gvPrefix  = "ICH_DASH_ST_" + IntegerToString(ChartID()) + "_";
   }
   else
   {
      PREFIX      = "ICH_DASH_" + pid + "_";
      MENU_PREFIX = "ICH_DASH_" + pid + "_MENU_";
      g_shortName = "Ichimoku MTF Dashboard (" + pid + ")";
      g_gvPrefix  = "ICH_DASH_ST_" + pid + "_" + IntegerToString(ChartID()) + "_";
   }

   g_signal  = InpSignal;
   g_value   = InpValue;
   g_bar     = InpBar;
   g_tenkan  = InpTenkan;
   g_kijun   = InpKijun;
   g_senkouB = InpSenkouB;

   g_panelX        = InpLeft;
   g_panelY        = InpTop;
   g_minimized     = false;
   g_dragging      = false;
   g_headerHovered = false;
   g_openDropdown  = 0;

   bool isParamChange = (UninitializeReason() == REASON_PARAMETERS);
   if(!isParamChange &&
      GlobalVariableCheck(g_gvPrefix + "InitX") &&
      GlobalVariableCheck(g_gvPrefix + "InitY") &&
      (int)GlobalVariableGet(g_gvPrefix + "InitX") == InpLeft &&
      (int)GlobalVariableGet(g_gvPrefix + "InitY") == InpTop)
   {
      if(InpDraggable && GlobalVariableCheck(g_gvPrefix + "X") && GlobalVariableCheck(g_gvPrefix + "Y"))
      {
         g_panelX = (int)GlobalVariableGet(g_gvPrefix + "X");
         g_panelY = (int)GlobalVariableGet(g_gvPrefix + "Y");
      }
      if(GlobalVariableCheck(g_gvPrefix + "Min"))
         g_minimized = (GlobalVariableGet(g_gvPrefix + "Min") > 0.5);
   }

   if(!isParamChange &&
      GlobalVariableCheck(g_gvPrefix + "InitSig") && GlobalVariableCheck(g_gvPrefix + "InitVal") &&
      GlobalVariableCheck(g_gvPrefix + "InitBar") && GlobalVariableCheck(g_gvPrefix + "InitTen") &&
      GlobalVariableCheck(g_gvPrefix + "InitKij") && GlobalVariableCheck(g_gvPrefix + "InitSB")  &&
      (int)GlobalVariableGet(g_gvPrefix + "InitSig") == (int)InpSignal &&
      (int)GlobalVariableGet(g_gvPrefix + "InitVal") == (int)InpValue  &&
      (int)GlobalVariableGet(g_gvPrefix + "InitBar") == InpBar         &&
      (int)GlobalVariableGet(g_gvPrefix + "InitTen") == InpTenkan      &&
      (int)GlobalVariableGet(g_gvPrefix + "InitKij") == InpKijun       &&
      (int)GlobalVariableGet(g_gvPrefix + "InitSB")  == InpSenkouB)
   {
      if(GlobalVariableCheck(g_gvPrefix + "Sig"))
         g_signal = (ENUM_ICHIMOKU_SIGNAL)MathMax(0, MathMin(3, (int)GlobalVariableGet(g_gvPrefix + "Sig")));
      if(GlobalVariableCheck(g_gvPrefix + "Val"))
         g_value  = (ENUM_ICHIMOKU_VALUE)MathMax(0, MathMin(5, (int)GlobalVariableGet(g_gvPrefix + "Val")));
      if(GlobalVariableCheck(g_gvPrefix + "Bar"))
         g_bar    = MathMax(0, (int)GlobalVariableGet(g_gvPrefix + "Bar"));
      if(GlobalVariableCheck(g_gvPrefix + "Tenk"))
         g_tenkan = MathMax(1, (int)GlobalVariableGet(g_gvPrefix + "Tenk"));
      if(GlobalVariableCheck(g_gvPrefix + "Kij"))
         g_kijun  = MathMax(1, (int)GlobalVariableGet(g_gvPrefix + "Kij"));
      if(GlobalVariableCheck(g_gvPrefix + "SenB"))
         g_senkouB = MathMax(1, (int)GlobalVariableGet(g_gvPrefix + "SenB"));
   }

   string symStr = InpSymbols;
   StringReplace(symStr, ";", ",");
   string parts[];
   ushort separator = StringGetCharacter(",", 0);
   int    count     = StringSplit(symStr, separator, parts);
   if(count <= 0)
      return INIT_FAILED;

   ArrayResize(g_symbols, count);
   g_symbol_count = 0;

   for(int i = 0; i < count; i++)
   {
      string symbol = Trimmed(parts[i]);
      if(symbol == "")
         continue;
      if(!SymbolSelect(symbol, true))
      {
         Print("Ichimoku Dashboard: symbol not available: ", symbol,
               ". Check broker symbol suffixes.");
         continue;
      }
      g_symbols[g_symbol_count] = symbol;
      g_symbol_count++;
   }

   if(g_symbol_count <= 0)
   {
      Print("No valid symbols. Edit InpSymbols to match your broker.");
      return INIT_FAILED;
   }
   ArrayResize(g_symbols, g_symbol_count);

   CreateHandles();

   g_origMouseScroll = (bool)ChartGetInteger(0, CHART_MOUSE_SCROLL);
   ICH_AllocDragOwnerId();
   ICH_AcquireMouseMoveRef();

   IndicatorSetString(INDICATOR_SHORTNAME, g_shortName);
   DeleteDashboardObjects();
   SavePanelState();

   DrawDashboardLayout();
   RefreshDashboard();
   EventSetTimer(InpRefreshSeconds);

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   ReleaseHandles();
   ICH_ReleaseMouseMoveRef(reason);

   if(g_dragging)
   {
      g_dragging = false;
      ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
   }
   ICH_ReleaseDragLock(false);

   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE || reason == REASON_TEMPLATE)
      ClearPanelState();

   DeleteDashboardObjects();
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
void OnTimer()
{
   ICH_EnsureMouseMoveEnabled();
   if(g_dragging || g_minimized)
      return;
   RefreshDashboard();
}

//+------------------------------------------------------------------+
void ApplyPeriodStepOrEdit(const string tag, const int newVal)
{
   bool changedPeriods = false;
   if(tag == "BAR")
      g_bar = MathMax(0, newVal);
   else if(tag == "TENK")
   {
      int v = MathMax(1, newVal);
      if(v != g_tenkan) { g_tenkan = v; changedPeriods = true; }
   }
   else if(tag == "KIJ")
   {
      int v = MathMax(1, newVal);
      if(v != g_kijun) { g_kijun = v; changedPeriods = true; }
   }
   else if(tag == "SENB")
   {
      int v = MathMax(1, newVal);
      if(v != g_senkouB) { g_senkouB = v; changedPeriods = true; }
   }

   SavePanelState();
   if(changedPeriods)
      CreateHandles();

   DrawDashboardLayout();
   RefreshDashboard();
}

//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE)
   {
      int oldX = g_panelX, oldY = g_panelY;
      ClampPanelPosition();
      if(g_panelX != oldX || g_panelY != oldY)
      {
         SavePanelState();
         RepositionAllObjects(g_panelX - oldX, g_panelY - oldY);
      }
      return;
   }

   //--- Close open dropdown only when clicking OUTSIDE dropdown triggers & menu
   if(id == CHARTEVENT_CLICK && g_openDropdown != 0)
   {
      if(!IsPointInDropdownUI((int)lparam, (int)dparam))
      {
         CloseDropdownMenu();
         ChartRedraw(0);
      }
      return;
   }

   //--- Spin-edit keyboard entry completion
   if(id == CHARTEVENT_OBJECT_ENDEDIT && StringFind(sparam, PREFIX + "EDT_") == 0)
   {
      string tag = StringSubstr(sparam, StringLen(PREFIX + "EDT_"));
      int    val = (int)StringToInteger(ObjectGetString(0, sparam, OBJPROP_TEXT));
      ApplyPeriodStepOrEdit(tag, val);
      return;
   }

   //--- Header hover & dragging
   if(id == CHARTEVENT_MOUSE_MOVE && InpDraggable)
   {
      int  mouseX     = (int)lparam;
      int  mouseY     = (int)dparam;
      int  mouseState = (int)StringToInteger(sparam);
      bool leftDown   = ((mouseState & 1) != 0);
      bool prevDown   = ((g_prevMouseState & 1) != 0);

      string lockKey  = ICH_DragLockKey();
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
         if(g_openDropdown != 0)
            CloseDropdownMenu();
         ICH_AcquireDragLock();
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
            RepositionAllObjects(g_panelX - oldX, g_panelY - oldY);
      }
      else if(g_dragging && !leftDown)
      {
         g_dragging = false;
         ICH_ReleaseDragLock(true);
         ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
         SavePanelState();
         UpdateHeaderAppearance();
         ChartRedraw(0);
      }

      g_prevMouseState = mouseState;
      return;
   }

   if(id != CHARTEVENT_OBJECT_CLICK)
      return;

   //--- Handle open dropdown option clicks first
   if(StringFind(sparam, MENU_PREFIX) == 0)
   {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      string mSuffix = StringSubstr(sparam, StringLen(MENU_PREFIX));
      if(StringFind(mSuffix, "SIG_") == 0)
      {
         int idx = (int)StringToInteger(StringSubstr(mSuffix, 4));
         if(idx >= 0 && idx <= 3)
            g_signal = (ENUM_ICHIMOKU_SIGNAL)idx;
      }
      else if(StringFind(mSuffix, "VAL_") == 0)
      {
         int idx = (int)StringToInteger(StringSubstr(mSuffix, 4));
         if(idx >= 0 && idx <= 5)
            g_value = (ENUM_ICHIMOKU_VALUE)idx;
      }
      CloseDropdownMenu();
      SavePanelState();
      DrawDashboardLayout();
      RefreshDashboard();
      return;
   }

   if(StringFind(sparam, PREFIX) != 0)
   {
      if(g_openDropdown != 0)
      {
         CloseDropdownMenu();
         ChartRedraw(0);
      }
      return;
   }

   string suffix = StringSubstr(sparam, StringLen(PREFIX));

   if(suffix == "BTN_CLOSE")
   {
      RemoveSelf();
      return;
   }

   if(suffix == "BTN_MIN")
   {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(g_dragging)
      {
         g_dragging = false;
         ICH_ReleaseDragLock(true);
         ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
      }
      g_headerHovered = false;
      g_minimized     = !g_minimized;
      CloseDropdownMenu();
      ClampPanelPosition();
      SavePanelState();
      DrawDashboardLayout();
      RefreshDashboard();
      return;
   }

   if(suffix == "BODY_SIG_DD")
   {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      g_openDropdown = (g_openDropdown == 1) ? 0 : 1;
      DrawOpenDropdownMenu(true);
      ChartRedraw(0);
      return;
   }

   if(suffix == "BODY_VAL_DD")
   {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      g_openDropdown = (g_openDropdown == 2) ? 0 : 2;
      DrawOpenDropdownMenu(true);
      ChartRedraw(0);
      return;
   }

   //--- Close open menu if user clicks any other dashboard control
   if(g_openDropdown != 0)
      CloseDropdownMenu();

   //--- Spin buttons (UP_ / DN_)
   if(StringFind(suffix, "UP_") == 0)
   {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      string tag = StringSubstr(suffix, 3);
      int cur = (tag == "BAR") ? g_bar : ((tag == "TENK") ? g_tenkan : ((tag == "KIJ") ? g_kijun : g_senkouB));
      ApplyPeriodStepOrEdit(tag, cur + 1);
      return;
   }
   if(StringFind(suffix, "DN_") == 0)
   {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      string tag = StringSubstr(suffix, 3);
      int cur = (tag == "BAR") ? g_bar : ((tag == "TENK") ? g_tenkan : ((tag == "KIJ") ? g_kijun : g_senkouB));
      ApplyPeriodStepOrEdit(tag, cur - 1);
      return;
   }

   //--- Grid cell / Symbol / TF header clicks (Switch symbol/timeframe)
   if(StringFind(suffix, "SYM_") == 0 && InpClickSwitch)
   {
      int s = (int)StringToInteger(StringSubstr(suffix, 4));
      if(s >= 0 && s < g_symbol_count)
         ChartSetSymbolPeriod(0, g_symbols[s], _Period);
      return;
   }

   if(StringFind(suffix, "HEAD_") == 0 && InpClickSwitch)
   {
      int c = (int)StringToInteger(StringSubstr(suffix, 5));
      if(c >= 1 && c <= g_tf_count)
         ChartSetSymbolPeriod(0, _Symbol, g_timeframes[c - 1]);
      return;
   }

   if(StringFind(suffix, "CELL_") == 0)
   {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(!InpClickSwitch)
      {
         ChartRedraw(0);
         return;
      }
      string parts[];
      if(StringSplit(suffix, '_', parts) == 3)
      {
         int r = (int)StringToInteger(parts[1]);
         int c = (int)StringToInteger(parts[2]);
         if(r >= 0 && r < g_symbol_count)
         {
            if(c == g_tf_count + 1)
               ChartSetSymbolPeriod(0, g_symbols[r], _Period);
            else if(c >= 1 && c <= g_tf_count)
               ChartSetSymbolPeriod(0, g_symbols[r], g_timeframes[c - 1]);
         }
      }
      return;
   }
}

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
   ICH_EnsureMouseMoveEnabled();
   return rates_total;
}
//+------------------------------------------------------------------+
