//------------------------------------------------------------------
// Currency_X.mq5
// Converted from MQL4 to MQL5 - with draggable window panel
//------------------------------------------------------------------
#property copyright "c. 2019, www.forex-station.com"
#property link      "https://forex-station.com/post1295388450.html#p1295388450"
#property version   "1.11"
#property indicator_chart_window
#property indicator_plots 0

// FOR THOSE OF YOU THAT IMPROVE UPON THIS HERE CODE I ASK YOU ONE THING
// PLEASE POST A COPY UP ON THE FOREX FORUMS FOR YOUR FELLOW TRADERS

input int     Window          = 0;
input int     Corner          = 2;
input int     UpDown          = 60;
input int     LeftRight       = 0;
input color   BackGroundColor = clrWhite;
input bool    SortedDisplay   = true;
input string  Symbol_Suffix   = "";
input color   PanelColor2     = C'20,20,20';
input color   PanelColor3     = C'180,30,50';
input bool    InpDraggable    = true;

int    X_position  = 0;
int    Y_position  = 0;
color  PanelColor1 = C'144,144,144';

string buffer_name = "XCP";
int    Font_size   = 12;

#define Majors_Number 8

int    chartpair[2];
string buffer;
string Majors[] = {"USD","EUR","GBP","JPY","CHF","XAU","NZD","AUD"};

string Symbols[] = {
   "EURUSD","GBPUSD","USDJPY","USDCHF","XAUUSD","AUDUSD","NZDUSD",
   "EURGBP","EURJPY","EURCHF","EURAUD","EURNZD",
   "GBPJPY","GBPCHF","GBPAUD","GBPNZD",
   "AUDJPY","AUDCHF","AUDNZD",
   "CHFJPY","NZDJPY",
   "USDSGD"
};

string space = "";
string NomeIndi;
int    Xoffset[4] = {135,150,135,150};

//--- panel/window state
#define CX_PREFIX "CX_"
int    g_panelX      = 0;   // screen left-top X
int    g_panelY      = 0;   // screen left-top Y
int    g_panelW      = 168;
int    g_headerH     = 24;
int    g_rowH        = 18;
int    g_panelPad    = 6;
bool   g_minimized   = false;
bool   g_dragging    = false;
int    g_dragMouseX  = 0;
int    g_dragMouseY  = 0;
int    g_dragStartX  = 0;
int    g_dragStartY  = 0;
bool   g_closed      = false;
int    g_prevMouseState = 0;
bool   g_posInitialized = false;
bool   g_mouseRefHeld = false;

struct CurrencyValue
{
   double value;
   int    index;
};

//+------------------------------------------------------------------+
int Translate(string symbol)
{
   for(int i = 0; i < Majors_Number; i++)
      if(Majors[i] == symbol)
         return(i);
   return(Majors_Number - 1);
}

//+------------------------------------------------------------------+
int PanelBodyH()
{
   return(g_panelPad + Majors_Number * g_rowH + g_panelPad);
}

int PanelTotalH()
{
   return(g_minimized ? g_headerH : g_headerH + PanelBodyH());
}

//+------------------------------------------------------------------+
string MouseMoveRefKey()
{
   return StringFormat("MT5_DRAG_MM_REF_%I64d", ChartID());
}

int CountAllChartIndicators()
{
   int total = 0;
   int windows = (int)ChartGetInteger(0, CHART_WINDOWS_TOTAL);
   for(int w = 0; w < windows; w++)
      total += ChartIndicatorsTotal(0, w);
   return total;
}

void AcquireMouseMoveRef()
{
   if(g_mouseRefHeld)
      return;
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
   string key = MouseMoveRefKey();
   int curRef = GlobalVariableCheck(key) ? MathMax(0, (int)GlobalVariableGet(key)) : 0;
   GlobalVariableSet(key, (double)(curRef + 1));
   GlobalVariableTemp(key);
   g_mouseRefHeld = true;
}

void ReleaseMouseMoveRef(const int reason)
{
   if(!g_mouseRefHeld)
      return;
   g_mouseRefHeld = false;
   string key = MouseMoveRefKey();
   int nextRef = GlobalVariableCheck(key) ? MathMax(0, (int)GlobalVariableGet(key) - 1) : 0;
   if(nextRef > 0)
   {
      GlobalVariableSet(key, (double)nextRef);
      GlobalVariableTemp(key);
   }
   else
   {
      GlobalVariableDel(key);
      if(reason == REASON_REMOVE && CountAllChartIndicators() <= 1)
         ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false);
   }
}

void EnsureMouseMoveEnabled()
{
   if(InpDraggable && !(bool)ChartGetInteger(0, CHART_EVENT_MOUSE_MOVE))
      ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
}

//+------------------------------------------------------------------+
bool TryApplyInitialCornerPlacement()
{
   if(g_posInitialized)
      return(true);

   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);

   bool needW = (Corner == CORNER_RIGHT_UPPER || Corner == CORNER_RIGHT_LOWER);
   bool needH = (Corner == CORNER_LEFT_LOWER  || Corner == CORNER_RIGHT_LOWER);
   if((needW && cw <= 0) || (needH && ch <= 0))
      return(false);

   int totalH = PanelTotalH();
   int offX = LeftRight;
   int offY = UpDown;

   switch(Corner)
   {
      case CORNER_RIGHT_UPPER:
         g_panelX = cw - offX - g_panelW;
         g_panelY = offY;
         break;
      case CORNER_LEFT_LOWER:
         g_panelX = offX;
         g_panelY = ch - offY - totalH;
         break;
      case CORNER_RIGHT_LOWER:
         g_panelX = cw - offX - g_panelW;
         g_panelY = ch - offY - totalH;
         break;
      case CORNER_LEFT_UPPER:
      default:
         g_panelX = offX;
         g_panelY = offY;
         break;
   }

   ClampPanelPosition();
   g_posInitialized = true;
   return(true);
}

//+------------------------------------------------------------------+
void ClampPanelPosition()
{
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(cw <= 0 || ch <= 0)
      return;

   int totalH = PanelTotalH();
   int minX = 4;
   int minY = 4;
   int maxX = MathMax(minX, cw - g_panelW - 4);
   int maxY = MathMax(minY, ch - totalH - 4);

   g_panelX = MathMax(minX, MathMin(maxX, g_panelX));
   g_panelY = MathMax(minY, MathMin(maxY, g_panelY));
}

//+------------------------------------------------------------------+
int OnInit()
{
   X_position = LeftRight;
   Y_position = UpDown;
   g_minimized = false;
   g_dragging  = false;
   g_closed    = false;
   g_prevMouseState = 0;
   g_posInitialized = false;
   NomeIndi    = MQLInfoString(MQL_PROGRAM_NAME);

   string currency = StringSubstr(Symbol(), 0, 3);
   chartpair[0] = Translate(currency);
   currency = StringSubstr(Symbol(), 3, 3);
   chartpair[1] = Translate(currency);

   AcquireMouseMoveRef();

   TryApplyInitialCornerPlacement();
   Show_Panel();
   displayMeter();
   ChartRedraw(0);
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   g_dragging = false;
   ChartSetInteger(0, CHART_MOUSE_SCROLL, true); // restore scroll
   ReleaseMouseMoveRef(reason);
   DeleteAllPanelObjects();
   ChartRedraw(0);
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
   EnsureMouseMoveEnabled();
   if(!g_closed)
      displayMeter();
   return(rates_total);
}

//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(g_closed)
      return;

   if(id == CHARTEVENT_OBJECT_CLICK)
   {
      // reset button state after click
      if(ObjectFind(0, sparam) >= 0)
         ObjectSetInteger(0, sparam, OBJPROP_STATE, false);

      //--- Close button
      if(sparam == CX_PREFIX + "BTN_CLOSE")
      {
         g_closed = true;
         DeleteAllPanelObjects();
         ChartRedraw(0);
         int subwin = ChartWindowFind(0, NomeIndi);
         if(subwin < 0) subwin = Window;
         ChartIndicatorDelete(0, subwin, NomeIndi);
         return;
      }

      //--- Minimize button
      if(sparam == CX_PREFIX + "BTN_MIN")
      {
         g_minimized = !g_minimized;
         Show_Panel();
         displayMeter();
         ChartRedraw(0);
         return;
      }

      //--- Maximize / Restore button
      if(sparam == CX_PREFIX + "BTN_MAX")
      {
         if(g_minimized)
            g_minimized = false;
         else
            g_minimized = true;
         Show_Panel();
         displayMeter();
         ChartRedraw(0);
         return;
      }
      return;
   }

   if(id == CHARTEVENT_MOUSE_MOVE && InpDraggable)
   {
      int  mouseX     = (int)lparam;
      int  mouseY     = (int)dparam;
      int  mouseState = (int)sparam;
      bool leftDown   = ((mouseState & 1) != 0);

      if(g_dragging)
      {
         if(!leftDown)
         {
            g_dragging = false;
            ChartSetInteger(0, CHART_MOUSE_SCROLL, true);
            Show_Panel();
            displayMeter();
            ChartRedraw(0);
         }
         else
         {
            int dx = mouseX - g_dragMouseX;
            int dy = mouseY - g_dragMouseY;
            g_panelX = g_dragStartX + dx;
            g_panelY = g_dragStartY + dy;
            ClampPanelPosition();
            Show_Panel();
            displayMeter();
            ChartRedraw(0);
         }
         g_prevMouseState = mouseState;
         return;
      }

      if(leftDown && !g_dragging)
      {
         if(MouseInHeader(mouseX, mouseY))
         {
            g_dragging   = true;
            g_dragMouseX = mouseX;
            g_dragMouseY = mouseY;
            g_dragStartX = g_panelX;
            g_dragStartY = g_panelY;
            ChartSetInteger(0, CHART_MOUSE_SCROLL, false);
         }
      }

      g_prevMouseState = mouseState;
      return;
   }

   if(id == CHARTEVENT_CHART_CHANGE)
   {
      if(!g_posInitialized)
      {
         if(TryApplyInitialCornerPlacement())
         {
            Show_Panel();
            displayMeter();
            ChartRedraw(0);
         }
         return;
      }

      int oldX = g_panelX, oldY = g_panelY;
      ClampPanelPosition();
      if(oldX != g_panelX || oldY != g_panelY)
      {
         Show_Panel();
         displayMeter();
         ChartRedraw(0);
      }
      return;
   }
}

//+------------------------------------------------------------------+
bool MouseInHeader(int mx, int my)
{
   return(mx >= g_panelX && mx <= g_panelX + g_panelW &&
          my >= g_panelY && my <= g_panelY + g_headerH);
}

//+------------------------------------------------------------------+
void Show_Panel()
{
   if(g_closed)
      return;

   int totalH = PanelTotalH();

   //--- background
   EnsureRectLabel(CX_PREFIX + "BG", g_panelX, g_panelY, g_panelW, totalH, PanelColor2, C'60,60,60');

   //--- header
   EnsureRectLabel(CX_PREFIX + "HDR", g_panelX, g_panelY, g_panelW, g_headerH, PanelColor3, PanelColor3);

   //--- title
   EnsureLabel(CX_PREFIX + "TITLE", g_panelX + 8, g_panelY + 4, "Currency X", 9, "Arial Bold", clrWhite);

   //--- buttons
   int btnW = 20;
   int btnH = 18;
   int btnY = g_panelY + 3;
   int btnXClose = g_panelX + g_panelW - btnW - 4;
   int btnXMax   = btnXClose - btnW - 2;
   int btnXMin   = btnXMax - btnW - 2;

   string btnMaxTxt = g_minimized ? "R" : "[]";
   string btnMinTxt = "_";

   EnsureButton(CX_PREFIX + "BTN_MIN",   btnXMin,   btnY, btnW, btnH, btnMinTxt, 9);
   EnsureButton(CX_PREFIX + "BTN_MAX",   btnXMax,   btnY, btnW, btnH, btnMaxTxt, 8);
   EnsureButton(CX_PREFIX + "BTN_CLOSE", btnXClose, btnY, btnW, btnH, "X", 9);
}

//+------------------------------------------------------------------+
void EnsureRectLabel(string name, int x, int y, int w, int h, color bg, color border)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, Window, 0, 0);

   ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,  x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,  y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,      w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,      h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,    bg);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_COLOR,      border);
   ObjectSetInteger(0, name, OBJPROP_BACK,       false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,     0);
}

//+------------------------------------------------------------------+
void EnsureLabel(string name, int x, int y, string text, int fontsize, string font, color clr)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_LABEL, Window, 0, 0);

   ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,  x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,  y);
   ObjectSetInteger(0, name, OBJPROP_COLOR,      clr);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,   fontsize);
   ObjectSetString(0,  name, OBJPROP_FONT,       font);
   ObjectSetString(0,  name, OBJPROP_TEXT,       text);
   ObjectSetInteger(0, name, OBJPROP_BACK,       false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,     10);
}

//+------------------------------------------------------------------+
void EnsureButton(string name, int x, int y, int w, int h, string text, int fontsize)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_BUTTON, Window, 0, 0);

   ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,  x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,  y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,      w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,      h);
   ObjectSetString(0,  name, OBJPROP_TEXT,       text);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,   fontsize);
   ObjectSetString(0,  name, OBJPROP_FONT,       "Arial Bold");
   ObjectSetInteger(0, name, OBJPROP_COLOR,      clrWhite);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,    C'70,70,70');
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, C'100,100,100');
   ObjectSetInteger(0, name, OBJPROP_BACK,       false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
   ObjectSetInteger(0, name, OBJPROP_ZORDER,     20);
}

//+------------------------------------------------------------------+
void HideBodyObjects()
{
   for(int i = 0; i < Majors_Number; i++)
   {
      string base = buffer_name + Majors[i];
      SetObjectHidden(base + "_nom", true);
      SetObjectHidden(base + "_rnk", true);
      SetObjectHidden(base + "_cur", true);
      SetObjectHidden(base + "_val", true);
   }
   // legacy panels
   for(int i = 1; i <= 9; i++)
      SetObjectHidden("XAA-Panel-" + IntegerToString(i), true);
}

void SetObjectHidden(string name, bool hidden)
{
   if(ObjectFind(0, name) >= 0)
      ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES, hidden ? OBJ_NO_PERIODS : OBJ_ALL_PERIODS);
}

//+------------------------------------------------------------------+
void SortCurrencyValues(CurrencyValue &arr[], int count, bool descending)
{
   for(int i = 0; i < count - 1; i++)
   {
      for(int j = i + 1; j < count; j++)
      {
         bool swap = descending ? (arr[j].value > arr[i].value) : (arr[j].value < arr[i].value);
         if(swap)
         {
            CurrencyValue tmp = arr[i];
            arr[i] = arr[j];
            arr[j] = tmp;
         }
      }
   }
}

//+------------------------------------------------------------------+
void displayMeter()
{
   if(g_closed)
      return;

   CurrencyValue ValoreZero[Majors_Number];

   for(int currency = 0; currency < Majors_Number; currency++)
   {
      ValoreZero[currency].value = currency_strength(Majors[currency]);
      ValoreZero[currency].index = currency;
   }

   if(SortedDisplay)
   {
      bool descending = (Corner <= 1);
      SortCurrencyValues(ValoreZero, Majors_Number, descending);
   }

   int yStart = g_panelY + g_headerH + g_panelPad;

   for(int i = 0; i < Majors_Number; i++)
   {
      int    j     = ValoreZero[i].index;
      color  Color = C'210,210,210';
      string Font  = "Courier New Bold";
      double value = ValoreZero[i].value * 10.0;
      buffer = buffer_name + Majors[j];

      string Name;
      switch(Corner)
      {
         case 0:  Name = IntegerToString(i + 1) + " " + Majors[j]; break;
         case 1:  Name = IntegerToString(i + 1) + " " + Majors[j]; break;
         case 2:  Name = IntegerToString(8 - i) + " " + Majors[j]; break;
         case 3:  Name = IntegerToString(8 - i) + " " + Majors[j]; break;
         default: Name = IntegerToString(i + 1) + " " + Majors[j]; break;
      }

      if(j == chartpair[0] || j == chartpair[1])
      {
         Font  = "Courier New Bold";
         Color = clrWhite;
      }

      int rowY = yStart + i * g_rowH;

      //--- rank number
      string rankStr;
      switch(Corner)
      {
         case 0:  rankStr = IntegerToString(i + 1) + " "; break;
         case 1:  rankStr = IntegerToString(i + 1) + " "; break;
         case 2:  rankStr = IntegerToString(8 - i) + " "; break;
         case 3:  rankStr = IntegerToString(8 - i) + " "; break;
         default: rankStr = IntegerToString(i + 1) + " "; break;
      }

      color rankClr = (j == chartpair[0] || j == chartpair[1]) ? clrWhite : C'210,210,210';
      color symClr  = (Majors[j] == "XAU") ? C'255,215,0' : ((j == chartpair[0] || j == chartpair[1]) ? clrWhite : C'210,210,210');
      color valClr  = (j == chartpair[0] || j == chartpair[1]) ? clrWhite : C'210,210,210';

      objectCreate(buffer + "_rnk", Corner, g_panelX + 8,  rowY, 0, rankStr,   Font_size, Font, rankClr);
      objectCreate(buffer + "_cur", Corner, g_panelX + 22, rowY, 0, Majors[j], Font_size, Font, symClr);
      objectCreate(buffer + "_val", Corner, g_panelX + g_panelW - 44, rowY, 0, DoubleToString(value, 0) + "%", Font_size, Font, valClr);
      SetObjectHidden(buffer + "_rnk", g_minimized);
      SetObjectHidden(buffer + "_cur", g_minimized);
      SetObjectHidden(buffer + "_val", g_minimized);
   }

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
double currency_strength(string couple)
{
   double ld_ret_36 = 0;
   int    cnt = 0;

   for(int i = 0; i < ArraySize(Symbols); i++)
   {
      int    index = 0;
      string Pair  = Symbols[i] + Symbol_Suffix;

      if(couple == StringSubstr(Pair, 0, 3) || couple == StringSubstr(Pair, 3, 3))
      {
         Pair = Pair + space;
         SymbolSelect(Pair, true);

         double dayHigh = iHigh(Pair, PERIOD_D1, 0);
         double dayLow  = iLow(Pair,  PERIOD_D1, 0);
         double bid     = SymbolInfoDouble(Pair, SYMBOL_BID);
         double point   = SymbolInfoDouble(Pair, SYMBOL_POINT);

         if(dayHigh == 0.0 || dayLow == 0.0 || point == 0.0)
            continue;

         double HiLo = (dayHigh - dayLow) * point;
         if(HiLo != 0.0)
         {
            double ld_28 = 100.0 * ((bid - dayLow) / HiLo * point);
            if(ld_28 >  3.0) index = 1;
            if(ld_28 > 10.0) index = 2;
            if(ld_28 > 25.0) index = 3;
            if(ld_28 > 40.0) index = 4;
            if(ld_28 > 50.0) index = 5;
            if(ld_28 > 60.0) index = 6;
            if(ld_28 > 75.0) index = 7;
            if(ld_28 > 90.0) index = 8;
            if(ld_28 > 97.0) index = 9;
            cnt++;
            if(couple == StringSubstr(Pair, 3, 3))
               index = 9 - index;
            ld_ret_36 += index;
         }
      }
   }

   if(cnt > 0)
      ld_ret_36 /= cnt;

   return(ld_ret_36);
}

//+------------------------------------------------------------------+
void objectCreate(string nome, int angolo, int val_x, int val_y, int val_ang, string testo = "-", int fontsize = 42, string fontname = "Arial", color color1 = clrNONE)
{
   if(ObjectFind(0, nome) < 0)
      ObjectCreate(0, nome, OBJ_LABEL, Window, 0, 0);

   ObjectSetInteger(0, nome, OBJPROP_CORNER,     CORNER_LEFT_UPPER);
   ObjectSetInteger(0, nome, OBJPROP_COLOR,      color1);
   ObjectSetInteger(0, nome, OBJPROP_BACK,       false);
   ObjectSetInteger(0, nome, OBJPROP_XDISTANCE,  val_x);
   ObjectSetInteger(0, nome, OBJPROP_YDISTANCE,  val_y);
   ObjectSetDouble(0,  nome, OBJPROP_ANGLE,      (double)val_ang);
   ObjectSetInteger(0, nome, OBJPROP_FONTSIZE,   fontsize);
   ObjectSetString(0,  nome, OBJPROP_FONT,       fontname);
   ObjectSetString(0,  nome, OBJPROP_TEXT,       testo);
   ObjectSetInteger(0, nome, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nome, OBJPROP_HIDDEN,     true);
   ObjectSetInteger(0, nome, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   ObjectSetInteger(0, nome, OBJPROP_ZORDER,     10);
}

//+------------------------------------------------------------------+
void DeleteExistingLabels()
{
   int total = ObjectsTotal(0, Window, OBJ_LABEL);
   for(int i = total - 1; i >= 0; i--)
   {
      string name = ObjectName(0, i, Window, OBJ_LABEL);
      if(StringFind(name, buffer_name, 0) >= 0)
         ObjectDelete(0, name);
   }
}

//+------------------------------------------------------------------+
void DeleteAllPanelObjects()
{
   DeleteExistingLabels();
   for(int i = 0; i < Majors_Number; i++)
   {
      ObjectDelete(0, Majors[i] + "_val");
      ObjectDelete(0, Majors[i] + "_nom");
      ObjectDelete(0, Majors[i] + "_rnk");
      ObjectDelete(0, Majors[i] + "_cur");
      ObjectDelete(0, Majors[i] + "_pos");
   }

   for(int i = 1; i <= 9; i++)
      ObjectDelete(0, "XAA-Panel-" + IntegerToString(i));

   ObjectDelete(0, CX_PREFIX + "BG");
   ObjectDelete(0, CX_PREFIX + "HDR");
   ObjectDelete(0, CX_PREFIX + "TITLE");
   ObjectDelete(0, CX_PREFIX + "BTN_MIN");
   ObjectDelete(0, CX_PREFIX + "BTN_MAX");
   ObjectDelete(0, CX_PREFIX + "BTN_CLOSE");
}
//+------------------------------------------------------------------+
