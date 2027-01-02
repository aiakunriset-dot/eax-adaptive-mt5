"""Render the three WP01 correction cases using the existing R2 kernel."""
from pathlib import Path
import sys

base=Path(__file__).resolve().parent
name=sys.argv[1]
assert name in ("R3TempRed","R3Fixed")
r2=(base/"R2Fixed.mq5").read_text()
kernel=r2.split("\nBinding e,x;")[0].replace("R2Fixed|",name+"|")
catalog=kernel[kernel.index('   string catalog='):kernel.index('\n   return catalog')]
import re
a,b=re.findall(r'v([\d.]+)\|([0-9a-f]{64})',catalog)
defines=f'''
#define A_VERSION "v{a[0]}"
#define A_HASH "{a[1]}"
#define B_VERSION "v{b[0]}"
#define B_HASH "{b[1]}"
#define MUTANT {str(name=="R3TempRed").lower()}
union DoubleIdentity {{ double value; ulong bits; }};
'''
kernel=kernel.replace("struct Observation",defines+"struct Observation",1)
kernel=kernel.replace("string binding_key;","string binding_key,requested_version,requested_hash;\n   double requested_shift;")
kernel=kernel.replace("ENUM_TIMEFRAMES last)","ENUM_TIMEFRAMES last,double shift,string version,string digest)")
kernel=kernel.replace("requested_period=period;","requested_period=period;requested_shift=shift;requested_version=version;requested_hash=digest;")
start=kernel.index("string KeyFor")
end=kernel.index("int CreateHandle",start)
kernel=kernel[:start]+r'''
int Params(int which,MqlParam &p[])
{
   p[0].type=TYPE_STRING;
   p[0].string_value=which==0?"EAX_TPV\\TPV_PinProviderA":"EAX_TPV\\TPV_PinProviderB";
   p[1].type=TYPE_INT;p[1].integer_value=requested_period;
   if(which==0)return 2;
   p[2].type=TYPE_DOUBLE;p[2].double_value=requested_shift;
   return 3;
}
string KeyFor(int which)
{
   MqlParam p[3];
   int count=Params(which,p);
   string key=p[0].string_value+"|"+requested_version+"|"+requested_hash
      +StringFormat("|int:%I64d",p[1].integer_value);
   if(count==3)
   {
      DoubleIdentity identity;
      identity.value=p[2].double_value;
      key+=StringFormat("|double:%I64u",identity.bits);
   }
   return key+StringFormat("|TF:%d,%d,%d",(int)frames[0],(int)frames[1],(int)frames[2]);
}
'''+kernel[end:]
start=kernel.index("      MqlParam p[3];",kernel.index("bool Bind("))
end=kernel.index("      if(temporary[i]==INVALID_HANDLE)",start)
kernel=kernel[:start]+'''      MqlParam p[3];
      int count=Params(which,p);
      temporary[i]=CreateHandle(_Symbol,frames[i],IND_CUSTOM,count,p);
      if(temporary[i]!=INVALID_HANDLE)
         PrintFormat(TAG+"CREATE slot=%d p=%d tf=%d id=%d",slot,which,i+1,temporary[i]);
'''+kernel[end:]
kernel=kernel.replace("ReleaseHandle(temporary[k]);temporary[k]=INVALID_HANDLE;",'''PrintFormat(TAG+"TEMP slot=%d tf=%d id=%d peer=%d",slot,k+1,temporary[k],PeerOwns(slot,temporary[k]));
            if(MUTANT)PrintFormat(TAG+"MUTANT temp release ok=%d",IndicatorRelease(temporary[k]));
            if(MUTANT){owned--;released++;}else ReleaseHandle(temporary[k]);
            temporary[k]=INVALID_HANDLE;''')
cases=(base/"correction_cases.mq5.in").read_text()
peer=r2[r2.index("\nbool PeerOwns(int slot,int handle)\n{"):r2.index("\nObservation prior;")]
cases=cases.replace("Binding e,x;","Binding e,x;"+peer)
(base/(name+".mq5")).write_text(kernel+"\n"+cases,encoding="utf8",newline="\n")
