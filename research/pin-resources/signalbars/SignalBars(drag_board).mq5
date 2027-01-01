//+------------------------------------------------------------------+
//|                                                   SignalBars.mq5 |
//|                                    c. 2025-2026, Forex-Station   |
//|   MQL5 Conversion of SignalBars with Draggable & Minimizable     |
//|   Chart Dashboard Panel                                          |
//+------------------------------------------------------------------+
#property copyright "c. 2025-2026, Forex-Station"
#property link      "http://www.Forex-Station.com/"
#property version   "2.00"
#property description "SignalBars MTF Dashboard (MACD, RSI, Stoch, EMA across M1..D1) in a draggable & minimizable panel"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//=== 1. Price Display Settings ===
input group "=== 1. Price Display ==="
input bool   InpShowPrice       = true;         // Show Live Bid Price
input string InpPriceFont       = "Arial Bold"; // Price Font
input int    InpPriceSize       = 28;           // Price Font Size
input bool   InpPriceShadow     = true;         // Enable Price Drop Shadow
input color  InpPriceShadowClr  = clrBlack;     // Price Shadow Color
input color  InpPriceUpColor    = clrLime;      // Price Up Color
input color  InpPriceDnColor    = clrRed;       // Price Down Color
input color  InpPriceNeutral    = clrOrange;    // Price Neutral Color

//=== 2. Signal Matrix Colors & Typography ===
input group "=== 2. Signal Matrix Style ==="
input color  InpLabelColor      = clrGoldenrod; // Indicator Row Label Color
input color  InpTitleColor      = clrGoldenrod; // Timeframe Column Title Color
input color  InpArrowUpColor    = clrLime;      // Bullish Square Color
input color  InpArrowDnColor    = clrRed;       // Bearish Square Color
input color  InpArrowNeutral    = clrOrange;    // Neutral Square Color

//=== 3. Indicator Parameters ===
input group "=== 3. MACD 1 Settings ==="
input int    InpMACD1_Fast      = 4;            // MACD 1 Fast EMA
input int    InpMACD1_Slow      = 10;           // MACD 1 Slow EMA
input int    InpMACD1_Signal    = 5;            // MACD 1 Signal SMA

input group "=== 4. MACD 2 Settings ==="
input int    InpMACD2_Fast      = 12;           // MACD 2 Fast EMA
input int    InpMACD2_Slow      = 26;           // MACD 2 Slow EMA
input int    InpMACD2_Signal    = 9;            // MACD 2 Signal SMA

input group "=== 5. RSI Settings ==="
input int    InpRSI1_Period     = 3;            // RSI 1 Period
input int    InpRSI2_Period     = 14;           // RSI 2 Period

input group "=== 6. Stochastic Settings ==="
input int    InpStoch1_K        = 5;            // Stoch 1 %K Period
input int    InpStoch1_D        = 3;            // Stoch 1 %D Period
input int    InpStoch1_S        = 3;            // Stoch 1 Slowing
input int    InpStoch2_K        = 38;           // Stoch 2 %K Period
input int    InpStoch2_D        = 23;           // Stoch 2 %D Period
input int    InpStoch2_S        = 17;           // Stoch 2 Slowing

input group "=== 7. Moving Average Settings ==="
input int                InpEMA_Fast     = 3;           // Fast MA Period
input ENUM_MA_METHOD     InpFast_MA_MODE = MODE_EMA;    // Fast MA Method
input ENUM_APPLIED_PRICE InpFast_MA_Px   = PRICE_CLOSE; // Fast MA Applied Price
input int                InpEMA_Slow     = 5;           // Slow MA Period
input ENUM_MA_METHOD     InpSlow_MA_MODE = MODE_EMA;    // Slow MA Method
input ENUM_APPLIED_PRICE InpSlow_MA_Px   = PRICE_CLOSE; // Slow MA Applied Price

//=== 8. Draggable Window Panel ===
input group "=== 8. Window Panel & Dragging ==="
input bool   InpDraggable       = true;            // Enable Window Dragging
input int    InpPanelX          = 20;              // Initial Panel X Offset (px)
input int    InpPanelY          = 26;              // Initial Panel Y Offset (px)
input int    InpPanelFont       = 8;               // Base Panel Font Size
input color  InpPanelBg         = C'17,24,39';     // Panel Background (Slate-900)
input color  InpPanelHdrBg      = C'30,41,59';     // Header Background (Slate-800)
input color  InpPanelBorder     = C'71,85,105';    // Panel Border Color
input color  InpPanelText       = C'226,232,240';  // Panel Header/Button Text Color
input string InpPanelID         = "SBULTRA";       // Unique Panel Instance ID

//--- Timeframes & Indicator Handles (7 TFs: M1..D1)
ENUM_TIMEFRAMES g_tfList[7]   = { PERIOD_M1, PERIOD_M5, PERIOD_M15, PERIOD_M30, PERIOD_H1, PERIOD_H4, PERIOD_D1 };
string          g_tfLabels[7] = { "M1", "M5", "M15", "M30", "H1", "H4", "D1" };

int g_hMacd1[7];
int g_hMacd2[7];
int g_hRsi1[7];
int g_hRsi2[7];
int g_hStoch1[7];
int g_hStoch2[7];
int g_hMaFast[7];
int g_hMaSlow[7];

//--- Cached Signal Snapshot
struct SBSnapshot
{
   bool   syncing;
   double live_bid;
   int    price_dir;    // +1 Up, -1 Down, 0 Neutral
   int    cells[7][7];  // [row 0..6][tf 0..6]: +1 Bull, -1 Bear, 0 Neutral, 2 Syncing
};

SBSnapshot g_snap;

//--- Window Drag & Collapse State
string g_pfx             = "SBULTRA_";
string g_gvPrefix        = "SBULTRA_POS_";
string g_shortName       = "SignalBars MTF";
int    g_panelX          = 20;
int    g_panelY          = 26;
int    g_panelW          = 336;
int    g_panelH          = 210;
int    g_hdrH            = 24;
bool   g_minimized       = false;
bool   g_dragging        = false;
bool   g_headerHovered   = false;
int    g_dragMouseX      = 0;
int    g_dragMouseY      = 0;
int    g_dragStartX      = 0;
int    g_dragStartY      = 0;
int    g_prevMouseState  = 0;
bool   g_origMouseScroll = true;
bool   g_mouseRefHeld    = false;
uint   g_dragOwnerId     = 0;
int    g_staleLockTicks  = 0;
bool   g_fastRetry       = false;
uint   g_lastDrawMs      = 0;

//+------------------------------------------------------------------+
//| Utility Helpers                                                  |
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

void ReleaseAllHandles()
{
   for(int i = 0; i < 7; i++)
   {
      if(g_hMacd1[i]  != INVALID_HANDLE) { IndicatorRelease(g_hMacd1[i]);  g_hMacd1[i]  = INVALID_HANDLE; }
      if(g_hMacd2[i]  != INVALID_HANDLE) { IndicatorRelease(g_hMacd2[i]);  g_hMacd2[i]  = INVALID_HANDLE; }
      if(g_hRsi1[i]   != INVALID_HANDLE) { IndicatorRelease(g_hRsi1[i]);   g_hRsi1[i]   = INVALID_HANDLE; }
      if(g_hRsi2[i]   != INVALID_HANDLE) { IndicatorRelease(g_hRsi2[i]);   g_hRsi2[i]   = INVALID_HANDLE; }
      if(g_hStoch1[i] != INVALID_HANDLE) { IndicatorRelease(g_hStoch1[i]); g_hStoch1[i] = INVALID_HANDLE; }
      if(g_hStoch2[i] != INVALID_HANDLE) { IndicatorRelease(g_hStoch2[i]); g_hStoch2[i] = INVALID_HANDLE; }
      if(g_hMaFast[i] != INVALID_HANDLE) { IndicatorRelease(g_hMaFast[i]); g_hMaFast[i] = INVALID_HANDLE; }
      if(g_hMaSlow[i] != INVALID_HANDLE) { IndicatorRelease(g_hMaSlow[i]); g_hMaSlow[i] = INVALID_HANDLE; }
   }
}

bool CreateAllHandles()
{
   ReleaseAllHandles();
   for(int i = 0; i < 7; i++)
   {
      ENUM_TIMEFRAMES tf = g_tfList[i];
      g_hMacd1[i]  = iMACD(_Symbol, tf, InpMACD1_Fast, InpMACD1_Slow, InpMACD1_Signal, PRICE_CLOSE);
      g_hMacd2[i]  = iMACD(_Symbol, tf, InpMACD2_Fast, InpMACD2_Slow, InpMACD2_Signal, PRICE_CLOSE);
      g_hRsi1[i]   = iRSI(_Symbol, tf, InpRSI1_Period, PRICE_CLOSE);
      g_hRsi2[i]   = iRSI(_Symbol, tf, InpRSI2_Period, PRICE_CLOSE);
      g_hStoch1[i] = iStochastic(_Symbol, tf, InpStoch1_K, InpStoch1_D, InpStoch1_S, MODE_SMA, STO_LOWHIGH);
      g_hStoch2[i] = iStochastic(_Symbol, tf, InpStoch2_K, InpStoch2_D, InpStoch2_S, MODE_SMA, STO_LOWHIGH);
      g_hMaFast[i] = iMA(_Symbol, tf, InpEMA_Fast, 0, InpFast_MA_MODE, InpFast_MA_Px);
      g_hMaSlow[i] = iMA(_Symbol, tf, InpEMA_Slow, 0, InpSlow_MA_MODE, InpSlow_MA_Px);

      if(g_hMacd1[i] == INVALID_HANDLE || g_hMacd2[i] == INVALID_HANDLE ||
         g_hRsi1[i]  == INVALID_HANDLE || g_hRsi2[i]  == INVALID_HANDLE ||
         g_hStoch1[i] == INVALID_HANDLE || g_hStoch2[i] == INVALID_HANDLE ||
         g_hMaFast[i] == INVALID_HANDLE || g_hMaSlow[i] == INVALID_HANDLE)
      {
         return false;
      }
   }
   return true;
}

bool ReadBar0(const int handle, const int bufferNum, double &val)
{
   val = 0.0;
   if(handle == INVALID_HANDLE || BarsCalculated(handle) <= 0)
      return false;
   double tmp[1];
   if(CopyBuffer(handle, bufferNum, 0, 1, tmp) != 1 ||
      tmp[0] == EMPTY_VALUE || !MathIsValidNumber(tmp[0]))
      return false;
   val = tmp[0];
   return true;
}

//+------------------------------------------------------------------+
//| Compute All MTF Indicator States & Live Price Direction          |
//+------------------------------------------------------------------+
void ComputeSignals()
{
   g_snap.syncing = false;
   for(int r = 0; r < 7; r++)
      for(int j = 0; j < 7; j++)
         g_snap.cells[r][j] = 2;

   double bid = NormalizeDouble(SymbolInfoDouble(_Symbol, SYMBOL_BID), _Digits);
   if(bid <= 0.0)
   {
      double c[1];
      if(CopyClose(_Symbol, PERIOD_M1, 0, 1, c) == 1)
         bid = NormalizeDouble(c[0], _Digits);
   }
   g_snap.live_bid = bid;

   // Equivalent to iMA(..., PERIOD_M1, 1, 0, MODE_EMA, PRICE_CLOSE, 1)
   double prev = iClose(_Symbol, PERIOD_M1, 1);
   if(prev <= 0.0)
   {
      g_snap.syncing = true;
      prev = iOpen(_Symbol, _Period, 0);
   }
   g_snap.price_dir = (bid > prev && prev > 0.0) ? 1 : ((bid < prev && prev > 0.0) ? -1 : 0);

   for(int j = 0; j < 7; j++)
   {
      // 0: MACD 1
      double m1 = 0.0, s1 = 0.0;
      if(ReadBar0(g_hMacd1[j], 0, m1) && ReadBar0(g_hMacd1[j], 1, s1))
         g_snap.cells[0][j] = (m1 > s1 && m1 > 0.0) ? 1 : ((m1 < s1 && m1 < 0.0) ? -1 : 0);
      else
         g_snap.syncing = true;

      // 1: MACD 2
      double m2 = 0.0, s2 = 0.0;
      if(ReadBar0(g_hMacd2[j], 0, m2) && ReadBar0(g_hMacd2[j], 1, s2))
         g_snap.cells[1][j] = (m2 > s2 && m2 > 0.0) ? 1 : ((m2 < s2 && m2 < 0.0) ? -1 : 0);
      else
         g_snap.syncing = true;

      // 2: RSI 1
      double r1 = 0.0;
      if(ReadBar0(g_hRsi1[j], 0, r1))
         g_snap.cells[2][j] = (r1 > 50.0) ? 1 : ((r1 < 50.0) ? -1 : 0);
      else
         g_snap.syncing = true;

      // 3: RSI 2
      double r2 = 0.0;
      if(ReadBar0(g_hRsi2[j], 0, r2))
         g_snap.cells[3][j] = (r2 > 50.0) ? 1 : ((r2 < 50.0) ? -1 : 0);
      else
         g_snap.syncing = true;

      // 4: Stoch 1 (MAIN_LINE = buffer 0)
      double st1 = 0.0;
      if(ReadBar0(g_hStoch1[j], 0, st1))
         g_snap.cells[4][j] = (st1 > 60.0) ? 1 : ((st1 < 40.0) ? -1 : 0);
      else
         g_snap.syncing = true;

      // 5: Stoch 2 (MAIN_LINE = buffer 0)
      double st2 = 0.0;
      if(ReadBar0(g_hStoch2[j], 0, st2))
         g_snap.cells[5][j] = (st2 > 60.0) ? 1 : ((st2 < 40.0) ? -1 : 0);
      else
         g_snap.syncing = true;

      // 6: EMA Fast vs Slow
      double ef = 0.0, es = 0.0;
      if(ReadBar0(g_hMaFast[j], 0, ef) && ReadBar0(g_hMaSlow[j], 0, es))
         g_snap.cells[6][j] = (ef > es) ? 1 : ((ef < es) ? -1 : 0);
      else
         g_snap.syncing = true;
   }

   if(g_snap.syncing != g_fastRetry)
   {
      g_fastRetry = g_snap.syncing;
      EventSetTimer(g_fastRetry ? 2 : 10);
   }
}

//+------------------------------------------------------------------+
//| Panel Geometry, Bounds & State Persistence                       |
//+------------------------------------------------------------------+
void SavePanelState()
{
   if(g_gvPrefix == "") return;
   GlobalVariableSet(g_gvPrefix + "X",   (double)g_panelX);
   GlobalVariableSet(g_gvPrefix + "Y",   (double)g_panelY);
   GlobalVariableSet(g_gvPrefix + "Min", g_minimized ? 1.0 : 0.0);
}

void ClearSavedPanelState()
{
   if(g_gvPrefix == "") return;
   GlobalVariableDel(g_gvPrefix + "X");
   GlobalVariableDel(g_gvPrefix + "Y");
   GlobalVariableDel(g_gvPrefix + "Min");
   GlobalVariableDel(g_gvPrefix + "InitX");
   GlobalVariableDel(g_gvPrefix + "InitY");
}

int CalcPanelWidth()
{
   int fs    = MathMax(6, InpPanelFont);
   int lblW  = MathMax(112, (int)MathRound(fs * 15.0));
   int stepW = MathMax(24, (int)MathRound(fs * 3.4));
   int minPxW = InpShowPrice ? (int)MathRound(MathMax(12, InpPriceSize) * 8.5) : 0;
   int innerW = MathMax(lblW + (7 * stepW), minPxW + 20);
   return innerW + 16;
}

int CalcPanelHeight()
{
   int fs     = MathMax(6, InpPanelFont);
   int lh     = (int)MathRound(fs * 2.0);
   int hdrH   = lh + 8;
   int pxFs   = MathMax(12, InpPriceSize);
   int priceH = InpShowPrice ? MathMax(32, (int)MathRound(pxFs * 1.45)) : 0;
   int tfRowH = lh + 2;
   int rowH   = MathMax(13, (int)MathRound(fs * 1.8));

   return hdrH + 6 + priceH + tfRowH + (7 * rowH) + 12;
}

void ClampPanelPosition()
{
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);

   int effH = g_minimized ? g_hdrH : MathMax(g_hdrH, g_panelH);
   int minX = 8;
   int minY = 6;
   int maxX = (cw > g_panelW + 8) ? (cw - g_panelW + 2) : minX;
   int maxY = (ch > effH + 8)     ? (ch - effH + 2)     : minY;

   g_panelX = MathMax(minX, MathMin(maxX, g_panelX));
   g_panelY = MathMax(minY, MathMin(maxY, g_panelY));
}

string SB_DragLockKey()
{
   return StringFormat("MT5_DRAG_ACTIVE_%I64d", ChartID());
}

void SB_AllocDragOwnerId()
{
   string seqKey = "MT5_DRAG_OWNER_SEQ";
   uint seq = GlobalVariableCheck(seqKey) ? (uint)GlobalVariableGet(seqKey) : 100U;
   seq++;
   if(seq < 100U) seq = 100U;
   GlobalVariableSet(seqKey, (double)seq);
   GlobalVariableTemp(seqKey);
   g_dragOwnerId    = seq;
   g_staleLockTicks = 0;
}

void SB_AcquireDragLock()
{
   string lockKey = SB_DragLockKey();
   GlobalVariableSet(lockKey, (double)g_dragOwnerId);
   GlobalVariableTemp(lockKey);
   g_staleLockTicks = 0;
}

void SB_ReleaseDragLock(const bool force = false)
{
   string lockKey = SB_DragLockKey();
   if(!GlobalVariableCheck(lockKey)) return;
   if(force || (uint)GlobalVariableGet(lockKey) == g_dragOwnerId)
      GlobalVariableDel(lockKey);
}

int SB_CountAllChartIndicators()
{
   int total   = 0;
   int windows = (int)ChartGetInteger(0, CHART_WINDOWS_TOTAL);
   for(int w = 0; w < windows; w++)
      total += ChartIndicatorsTotal(0, w);
   return total;
}

void SB_RemoveSelf()
{
   if(g_dragging)
   {
      g_dragging = false;
      ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
   }
   SB_ReleaseDragLock(false);
   ClearSavedPanelState();
   ObjectsDeleteAll(0, g_pfx);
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
   int fs     = MathMax(6, InpPanelFont);
   int lh     = (int)MathRound(fs * 2.0);
   int hdrH   = (g_hdrH > 0) ? g_hdrH : (lh + 8);
   int btnSz  = MathMax(14, hdrH - 6);
   int btnGap = (btnSz * 2) + 12;
   left   = g_panelX - 6;
   top    = g_panelY - 4;
   right  = left + MathMax(40, g_panelW - btnGap);
   bottom = top + g_hdrH;
}

void UpdateHeaderAppearance()
{
   string hdr = g_pfx + "hdr";
   if(ObjectFind(0, hdr) < 0) return;

   color borderCol = g_dragging ? clrGold : (g_headerHovered ? clrDodgerBlue : InpPanelBorder);
   color fillCol   = g_dragging ? C'44,54,74' : (g_headerHovered ? C'36,46,64' : InpPanelHdrBg);
   ObjectSetInteger(0, hdr, OBJPROP_BGCOLOR, fillCol);
   ObjectSetInteger(0, hdr, OBJPROP_COLOR,   borderCol);
   if(ObjectFind(0, g_pfx + "bg") >= 0)
      ObjectSetInteger(0, g_pfx + "bg", OBJPROP_COLOR, g_dragging ? clrGold : InpPanelBorder);
}

//+------------------------------------------------------------------+
//| Chart UI Object Helpers                                          |
//+------------------------------------------------------------------+
void RectObj(const string name, const int x, const int y, const int w, const int h,
             const color bg, const color border, const int zorder, const string tip = "")
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR, border);
   ObjectSetInteger(0, name, OBJPROP_ZORDER, zorder);
   if(tip != "") ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
}

void PanelLabel(const string name, const int x, const int y, const string text,
                const color clr, const int fontSize, const int zorder = 5,
                const ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER,
                const string fontName = "Consolas")
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetString (0, name, OBJPROP_FONT, fontName);
   ObjectSetString (0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_ZORDER, zorder);
}

void PanelButton(const string name, const int x, const int y, const int w, const int h,
                 const string text, const color bgClr, const color txtClr,
                 const color borderClr, const int fontSize, const string tip = "")
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
   ObjectSetInteger(0, name, OBJPROP_STATE, false);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetString (0, name, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetString (0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bgClr);
   ObjectSetInteger(0, name, OBJPROP_COLOR, txtClr);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, borderClr);
   ObjectSetInteger(0, name, OBJPROP_ZORDER, 10);
   if(tip != "") ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
}

//+------------------------------------------------------------------+
//| Render SignalBars Draggable Panel                                |
//+------------------------------------------------------------------+
void RenderPanel()
{
   int fs = MathMax(6, InpPanelFont);
   int lh = (int)MathRound(fs * 2.0);
   g_panelW = CalcPanelWidth();
   g_hdrH   = lh + 8;
   g_panelH = CalcPanelHeight();

   ClampPanelPosition();
   int x      = g_panelX;
   int y      = g_panelY;
   int innerW = g_panelW - 14;

   int bgH = g_minimized ? g_hdrH : g_panelH;
   RectObj(g_pfx + "bg",  x - 6, y - 4, g_panelW, bgH,    InpPanelBg,    InpPanelBorder, 0);
   RectObj(g_pfx + "hdr", x - 6, y - 4, g_panelW, g_hdrH, InpPanelHdrBg, InpPanelBorder, 1,
           InpDraggable ? "Drag header to move SignalBars panel" : "");
   UpdateHeaderAppearance();

   string dragTag = InpDraggable ? ":: " : "";
   PanelLabel(g_pfx + "h0", x, y,
              StringFormat("%sSIGNAL BARS | %s", dragTag, _Symbol),
              C'96,165,250', fs, 5);

   int btnSz  = MathMax(14, g_hdrH - 6);
   int closeX = (x - 6) + g_panelW - btnSz - 4;
   int btnX   = closeX - btnSz - 3;
   int btnY   = (y - 4) + 3;

   if(g_minimized)
   {
      ObjectsDeleteAll(0, g_pfx + "body_");
      PanelButton(g_pfx + "btn_min", btnX, btnY, btnSz, btnSz, "+",
                  InpPanelBg, InpPanelText, C'75,85,99', fs, "Maximize SignalBars Panel");
      PanelButton(g_pfx + "btn_close", closeX, btnY, btnSz, btnSz, "x",
                  C'168,40,40', clrWhite, C'75,85,99', fs, "Close SignalBars Panel");
      ChartRedraw(0);
      return;
   }

   PanelButton(g_pfx + "btn_min", btnX, btnY, btnSz, btnSz, "-",
               InpPanelBg, InpPanelText, C'75,85,99', fs, "Minimize SignalBars Panel");
   PanelButton(g_pfx + "btn_close", closeX, btnY, btnSz, btnSz, "x",
               C'168,40,40', clrWhite, C'75,85,99', fs, "Close SignalBars Panel");

   int curY = y + g_hdrH + 2;

   //--- 1. Large Live Bid Price with optional Drop Shadow
   if(InpShowPrice)
   {
      int pxFs   = MathMax(12, InpPriceSize);
      int priceH = MathMax(32, (int)MathRound(pxFs * 1.45));
      string pxStr = (g_snap.live_bid > 0.0) ? DoubleToString(g_snap.live_bid, _Digits) : "---";
      color pxClr  = (g_snap.price_dir > 0) ? InpPriceUpColor :
                     ((g_snap.price_dir < 0) ? InpPriceDnColor : InpPriceNeutral);
      int pxX = x + innerW - 2;
      int pxY = curY + 2;

      if(InpPriceShadow)
         PanelLabel(g_pfx + "body_px_sh", pxX + 2, pxY + 2, pxStr, InpPriceShadowClr,
                    pxFs, 4, ANCHOR_RIGHT_UPPER, InpPriceFont);
      else
         ObjectDelete(0, g_pfx + "body_px_sh");

      PanelLabel(g_pfx + "body_px", pxX, pxY, pxStr, pxClr,
                 pxFs, 6, ANCHOR_RIGHT_UPPER, InpPriceFont);

      if(g_snap.syncing)
         PanelLabel(g_pfx + "body_sync", x, curY + (priceH / 2), "Syncing TFs...",
                    clrKhaki, MathMax(6, fs - 1), 5, ANCHOR_LEFT);
      else
         ObjectDelete(0, g_pfx + "body_sync");

      curY += priceH;
   }
   else
   {
      ObjectDelete(0, g_pfx + "body_px_sh");
      ObjectDelete(0, g_pfx + "body_px");
      ObjectDelete(0, g_pfx + "body_sync");
   }

   //--- 2. Timeframe Headers (M1 .. D1)
   int lblW  = MathMax(112, (int)MathRound(fs * 15.0));
   int gridX = x + lblW;
   int gridW = (x + innerW - 2) - gridX;
   int stepW = MathMax(20, gridW / 7);
   int tFs   = MathMax(6, fs);

   for(int j = 0; j < 7; j++)
   {
      int cx = gridX + j * stepW + (stepW / 2);
      PanelLabel(g_pfx + "body_tf_" + g_tfLabels[j], cx, curY + (lh / 2),
                 g_tfLabels[j], InpTitleColor, tFs, 5, ANCHOR_CENTER, "Arial Bold");
   }
   curY += lh + 2;

   //--- 3. 7 Indicator Signal Rows across 7 Timeframes
   string rowTitles[7];
   rowTitles[0] = StringFormat("MACD(%d,%d,%d)", InpMACD1_Fast, InpMACD1_Slow, InpMACD1_Signal);
   rowTitles[1] = StringFormat("MACD(%d,%d,%d)", InpMACD2_Fast, InpMACD2_Slow, InpMACD2_Signal);
   rowTitles[2] = StringFormat("RSI(%d)", InpRSI1_Period);
   rowTitles[3] = StringFormat("RSI(%d)", InpRSI2_Period);
   rowTitles[4] = StringFormat("STOCH(%d,%d,%d)", InpStoch1_K, InpStoch1_D, InpStoch1_S);
   rowTitles[5] = StringFormat("STOCH(%d,%d,%d)", InpStoch2_K, InpStoch2_D, InpStoch2_S);
   rowTitles[6] = StringFormat("EMA(%d,%d)", InpEMA_Fast, InpEMA_Slow);

   int rowH   = MathMax(13, (int)MathRound(fs * 1.8));
   int boxSz  = MathMax(10, MathMin(stepW - 6, rowH - 3));
   int boxOff = (rowH - boxSz) / 2;

   for(int r = 0; r < 7; r++)
   {
      PanelLabel(g_pfx + "body_lbl_" + IntegerToString(r), x, curY + (rowH / 2),
                 rowTitles[r], InpLabelColor, MathMax(6, fs), 5, ANCHOR_LEFT);

      for(int j = 0; j < 7; j++)
      {
         int cx    = gridX + j * stepW + (stepW / 2);
         int state = g_snap.cells[r][j];
         color cBg  = (state == 1)  ? InpArrowUpColor :
                      ((state == -1) ? InpArrowDnColor :
                      ((state == 0)  ? InpArrowNeutral : C'51,65,85'));
         color cBrd = (state == 2) ? C'71,85,105' : C'30,41,59';

         RectObj(g_pfx + "body_c_" + IntegerToString(r) + "_" + g_tfLabels[j],
                 cx - (boxSz / 2), curY + boxOff, boxSz, boxSz, cBg, cBrd, 3,
                 StringFormat("%s | %s", rowTitles[r], g_tfLabels[j]));
      }
      curY += rowH;
   }

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   string uid = InpPanelID;
   StringTrimLeft(uid);
   StringTrimRight(uid);
   if(uid == "") uid = "SBULTRA";
   uint uidHash = HashText(uid);

   g_shortName = (uid == "SBULTRA") ? "SignalBars MTF"
                                    : StringFormat("SignalBars MTF (%s)", uid);
   IndicatorSetString(INDICATOR_SHORTNAME, g_shortName);

   g_pfx      = StringFormat("SB_%08X_", uidHash);
   g_gvPrefix = StringFormat("SB_POS_%08X_%I64d_", uidHash, ChartID());

   g_panelX         = InpPanelX;
   g_panelY         = InpPanelY;
   g_minimized      = false;
   g_dragging       = false;
   g_headerHovered  = false;
   g_prevMouseState = 0;
   g_fastRetry      = false;

   if(GlobalVariableCheck(g_gvPrefix + "X") && GlobalVariableCheck(g_gvPrefix + "Y") &&
      GlobalVariableCheck(g_gvPrefix + "InitX") && GlobalVariableCheck(g_gvPrefix + "InitY") &&
      (int)GlobalVariableGet(g_gvPrefix + "InitX") == InpPanelX &&
      (int)GlobalVariableGet(g_gvPrefix + "InitY") == InpPanelY)
   {
      g_panelX = (int)GlobalVariableGet(g_gvPrefix + "X");
      g_panelY = (int)GlobalVariableGet(g_gvPrefix + "Y");
      if(GlobalVariableCheck(g_gvPrefix + "Min"))
         g_minimized = (GlobalVariableGet(g_gvPrefix + "Min") > 0.5);
   }
   else
   {
      GlobalVariableSet(g_gvPrefix + "InitX", (double)InpPanelX);
      GlobalVariableSet(g_gvPrefix + "InitY", (double)InpPanelY);
      SavePanelState();
   }

   ArrayInitialize(g_hMacd1,  INVALID_HANDLE);
   ArrayInitialize(g_hMacd2,  INVALID_HANDLE);
   ArrayInitialize(g_hRsi1,   INVALID_HANDLE);
   ArrayInitialize(g_hRsi2,   INVALID_HANDLE);
   ArrayInitialize(g_hStoch1, INVALID_HANDLE);
   ArrayInitialize(g_hStoch2, INVALID_HANDLE);
   ArrayInitialize(g_hMaFast, INVALID_HANDLE);
   ArrayInitialize(g_hMaSlow, INVALID_HANDLE);

   if(!CreateAllHandles())
   {
      Print("[ERR] Failed to initialize one or more SignalBars indicator handles.");
      return INIT_FAILED;
   }

   g_origMouseScroll = (bool)ChartGetInteger(0, CHART_MOUSE_SCROLL);
   g_mouseRefHeld    = false;
   SB_AllocDragOwnerId();
   if(InpDraggable)
   {
      ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
      string refKey = StringFormat("MT5_DRAG_MM_REF_%I64d", ChartID());
      int curRef    = GlobalVariableCheck(refKey) ? MathMax(0, (int)GlobalVariableGet(refKey)) : 0;
      GlobalVariableSet(refKey, (double)(curRef + 1));
      GlobalVariableTemp(refKey);
      g_mouseRefHeld = true;
   }

   EventSetTimer(2);
   ComputeSignals();
   RenderPanel();
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Deinitialization                                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   ReleaseAllHandles();

   if(g_mouseRefHeld)
   {
      g_mouseRefHeld = false;
      string refKey = StringFormat("MT5_DRAG_MM_REF_%I64d", ChartID());
      int nextRef   = GlobalVariableCheck(refKey) ? MathMax(0, (int)GlobalVariableGet(refKey) - 1) : 0;
      if(nextRef > 0)
      {
         GlobalVariableSet(refKey, (double)nextRef);
         GlobalVariableTemp(refKey);
      }
      else
      {
         GlobalVariableDel(refKey);
         if(reason == REASON_REMOVE && SB_CountAllChartIndicators() <= 1)
            ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false);
      }
   }

   if(g_dragging)
   {
      g_dragging = false;
      ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
   }
   SB_ReleaseDragLock(false);
   if(reason == REASON_REMOVE)
      ClearSavedPanelState();
   ObjectsDeleteAll(0, g_pfx);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Timer Event (Background TF Warmup & Idle Refresh)                |
//+------------------------------------------------------------------+
void OnTimer()
{
   if(InpDraggable && !(bool)ChartGetInteger(0, CHART_EVENT_MOUSE_MOVE))
      ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
   if(g_dragging) return;
   ComputeSignals();
   RenderPanel();
}

//+------------------------------------------------------------------+
//| Calculation Event                                                |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(InpDraggable && !(bool)ChartGetInteger(0, CHART_EVENT_MOUSE_MOVE))
      ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
   if(g_dragging) return rates_total;

   uint nowMs = GetTickCount();
   if(prev_calculated == 0 || rates_total != prev_calculated || (nowMs - g_lastDrawMs >= 200))
   {
      ComputeSignals();
      RenderPanel();
      g_lastDrawMs = nowMs;
   }
   return rates_total;
}

//+------------------------------------------------------------------+
//| Interactive Dragging & Minimize/Maximize Chart Event Handler     |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE && InpDraggable)
   {
      int oldX = g_panelX, oldY = g_panelY;
      ClampPanelPosition();
      if(g_panelX != oldX || g_panelY != oldY)
      {
         SavePanelState();
         RenderPanel();
      }
      return;
   }

   if(id == CHARTEVENT_OBJECT_CLICK && sparam == g_pfx + "btn_close")
   {
      SB_RemoveSelf();
      return;
   }

   if(id == CHARTEVENT_OBJECT_CLICK && sparam == g_pfx + "btn_min")
   {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(g_dragging)
      {
         g_dragging = false;
         SB_ReleaseDragLock(true);
         ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
      }
      g_minimized = !g_minimized;
      ObjectsDeleteAll(0, g_pfx);
      ClampPanelPosition();
      SavePanelState();
      RenderPanel();
      return;
   }

   if(id == CHARTEVENT_MOUSE_MOVE && InpDraggable)
   {
      int  mouseX     = (int)lparam;
      int  mouseY     = (int)dparam;
      int  mouseState = (int)StringToInteger(sparam);
      bool leftDown   = ((mouseState & 1) != 0);
      bool prevDown   = ((g_prevMouseState & 1) != 0);

      string lockKey  = SB_DragLockKey();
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
         SB_AcquireDragLock();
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
         int dx = mouseX - g_dragMouseX;
         int dy = mouseY - g_dragMouseY;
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
         SB_ReleaseDragLock(true);
         ChartSetInteger(0, CHART_MOUSE_SCROLL, g_origMouseScroll);
         SavePanelState();
         UpdateHeaderAppearance();
         ChartRedraw(0);
      }

      g_prevMouseState = mouseState;
   }
}
//+------------------------------------------------------------------+
