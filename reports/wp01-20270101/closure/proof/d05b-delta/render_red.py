from pathlib import Path

root = Path(__file__).resolve().parent
baseline = root.parent / 'd05b' / 'D05BProof.mq5'
source = baseline.read_text(encoding='utf-8')
source = source[:source.index('Binding e,r;')]
source = source.replace('#define TAG "D05BProof|"', '#define TAG "%TAG%|"')
source = source.replace('bool complete, permission;', 'bool complete, permission;\n   ENUM_TIMEFRAMES tf;\n   string key;')
source = source.replace('int failures=0,','int release_attempts=0,kept=0;\nint failures=0,')
source = source.replace('if(IndicatorRelease(h))', 'release_attempts++;\n   if(IndicatorRelease(h))')
source = source.replace('bool valid;','''bool valid;
   int period;
   ENUM_TIMEFRAMES last_tf;
   ENUM_TIMEFRAMES Frame(int i){return i==2?last_tf:frames[i];}
   string Key(){return StringFormat("%d|native-builtin-v1|%s|int:%d|last:%d",provider,_Symbol,period,(int)last_tf);}
   bool Configure(int p,int n,int requested,ENUM_TIMEFRAMES last,int fail_index=-1)
   {
      period=requested;last_tf=last;
      return Bind(p,n,fail_index);
   }''')
source = source.replace('if(n<1||n>3||(slot==0&&p!=MACD&&p!=RSI)||(slot==1&&p!=ADX))return false;',
 '''if(n<1||n>3||(slot==0&&p!=MACD&&p!=RSI)||(slot==1&&p!=ADX)||(slot==2&&p!=MACD))return false;''')
source = source.replace('frames[i],12,26,9,PRICE_CLOSE','Frame(i),12,26,9,PRICE_CLOSE')
source = source.replace('frames[i],14,PRICE_CLOSE','Frame(i),period,PRICE_CLOSE')
source = source.replace('frames[i],14)','Frame(i),period)')
source = source.replace('ENUM_TIMEFRAMES tf=frames[i];','ENUM_TIMEFRAMES tf=Frame(i);')
source = source.replace('out.slot=slot;', 'out.tf=tf;out.key=Key();out.slot=slot;')
source = source.replace('int warmup=p==MACD?35:p==ADX?28:15;', 'int warmup=p==MACD?35:p==ADX?2*period:period+1;')
source += (root / 'driver.mqh').read_text(encoding='utf-8').replace('#include "cases.mqh"',(root/'cases.mqh').read_text(encoding='utf-8'))
(root/'Red.mq5.in').write_text(source, encoding='utf-8', newline='\n')
