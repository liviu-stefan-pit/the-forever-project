-- Generated from MarksRare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.marksText = [==[
Marks.
local 
then return 
function
end
 NS.isSecret(
 in ipairs(
call(
,"CreateAnimation
plate
 and 
route
then
quests
name
if 
type(
left
("PLAYER_REGEN_ENABLED",
or 
ForeverGuide
)=="number"
="table"
=true
State
not 
turn
NS.
,"SetDuration",0.
 over the people
setting()
C_CVar
M.redraw
false
float
list
waits
want
f:SetScript("
","
task
Marks
=="
)do
kills,drops
nil
and 
 in pairs(
.read(
C_QuestLog
f.icon
o.finished
o.text
o.type
):match("
:gmatch("
tonumber(
`
`"NS=`5NS
`0`:`<`J `4`<marksText`+loadstring`+`:`<compiling `#`%
`"`J,`9,P,T=`<`J,`<`9,`<Progress,`<Route.T
`"call=`$(o,`/,...)
`"fn=o`+o[`/]
`0fn `#fn(o,...)`%
`%
`"M={}
`<`JRare.M=M
`"DIGITS="0123456789abcdefghijklmnopqrstuvwxyz"
`"`$ mobsOf(`,,q)
`"key=""
repeat
`"d=q%36
key,q=DIGITS:sub(d+1,d+1).. key,(q-d)/36
until q==0
re`;(`,`+`,.mobs or""`W ".. key ..":([%w,;]+)")or""
`%
`"`$ look(`I,`,,out,`.)
f`4_,a`'`I[T.ACTIONS]`L
`"k,q=P.inner.questOf(a)
`0a[1]`KL"`-
`0`1a[2]`6`- out[a[2]]`8 `%
else`0k`KC"`-
`"`M=mobsOf(`,,q`W^([^;]*);?(.*)$")
f`4what,ids`'{`M}`L
`"id=0
f`4more in ids`X%w+"`L
id=id+`Ymore,36)
`"of=out[id]
`0of==`N `-
of={}
out[id]=of
`%
`0of~`8 `- of[#of+1],of[#of+2]=q,what `%
`%
`%
`.[q]`8
else`0k`KA"`4k`KT"`-
f`4id,what in(`,`+`,.npcs or"")`X n(%d+)([at%d]+)"`L
if(what .."."):find(k:lower().. q .."%D")`- out[`Yid)]`8 `%
`%
`%
`%
`%
`$ `A()
f`4unit`P`!shown`L `!remove(unit)`%
`0`:`!hears `#`%
`"`D=`9`QC_NamePlate.GetNamePlates)
f`4_,`*`'`1`D)=`7`O`D or{}`L
if`&`*)`4`1`*)~`7`#`%
`!add(`*.`/PlateUnitToken)
`%
`%
`"`$ `2Of(q)
`"`D=`R`+`9`Q`R.GetQuestObjectives,q)
`0`1`D)~`7`4`:`D[1]`#`N `%
`"`2={kill=`B,item=`B,all=""}
f`4_,o`'`D`L
`0`1o)~`7or`&`T)or`&`U)or`&`V)`#`N `%
`"got,`F=o.numFulfilled,o.numRequired
if`&got)or`&`F)`#`N `%
`"done=`T=`8 or(`1`F`6`O`F>0`+`1got`6`Ogot>=`F)
`"words=`1`U)`Kstring"`O`U:lower()or""
`0`V`Kitem"`4`V`Kobject"`-
`2.item=`2.item `4`:done
else
`2.all=`2.all .."\n".. words
`0`:done `-
`2.kill`8
`2[#`2+1]=words
`%
`%
`%
re`; `2
`%
`$ M.change(`I,`,,trip,id,key)
`0id~=`!id `4`,~=`!`, `- `!muted=`N `%
`"`.={}
`!id,`!key,`!`,,`!ids,`!`2=id,key,`I`+`,,{},{}
f`4_,m`'trip or(`I and{{t=`I,open`8}})or{}`L
`0m.open `- look(m.t,`,,`!ids,`.)`%
`%
`!`.={}
f`4q`P`.`L
`!`.[#`!`.+1]=q
`!`2[q]=`2Of(q)
`%
`!bits=`!state()
`!tip="Click to hide `4show the markers`>`+monsters of this step."
`"hear=next(`!ids)`Otrue `4`N
`0hear~=`!hears `-
`!hears=hear
`"`;=hear`+`<on `4`<off
`;("NAME_PLATE_UNIT_ADDED",`!add)
`;("NAME_PLATE_UNIT_REMOVED",`!remove)
`%
`<safe(`A)
`%
`$ M.mute()
`!muted=`:`!muted
`A()
`%
`$ M.card(add)
`0M.`*s()~=`B `#`%
add("`5 can put a small marker`> a step is about. The game draws it only with fri`%ly `/`*s,`+they are off.`Hcard")
add("Turn on`Hbutton`H`*s",true,2)
add("Not now`Hbutton`H`*s",`B,2)
`%
`$ M.frame()
`0`!made>=40 `#`%
`!made=`!made+1
`"f=CreateFrame("Frame",`N,UIParent)
f:Hide()
f:SetSize(20,20)
`(f,"EnableMouse",`B)
`S=f:CreateTexture(`N,"OVERLAY")
`S:SetAllPoints()
`S:SetTexture("Interface\\AddOns\\`5\\media\\mark")
`"fade,`C=`(f`)Group"),`(f`)Group")
`"a,b=`(fade`)`HAlpha"),`(`C`)`HTranslation")
`(a,"SetFromAlpha",0)
`(a,"SetToAlpha",1)
`(a`=3)
`(b,"SetOffset",0,5)
`(b`=7)
`(b,"SetSmoothing`HIN_OUT")
`(`C,"SetLooping`HBOUNCE")
`GOnShow",`$()
`(fade,"Play")
`(`C,"Play")
`%)
`GOnHide",`$()
`(fade,"Stop")
`(`C,"Stop")
`%)
re`; f
`%
`"`$ `?
`"get=`@`+`@.GetCVar `4GetCVar
f`4_,`/`'{"`/`*ShowFri`%lyNpcs`H`/`*ShowFri`%lyNPCs`H`/`*ShowFri`%s"}`L
`"v=`9`Qget,`/)
`0`1v)`Kstring"`#`/,v `%
`%
`%
`$ M.`*s()
`"`/,v=`?
`0`/ `#v~="0"`%
`%
`$ M.`;(on)
`"`/,v=`?
`0`:`/ `#`%
`0`9.combat()`-
`!`F=on
`0`:`!`E `-
`!`E=`$()
`<off`3`!`E)
`!`E=`N
`9.after(0,`$()`!`;(`!`F)`%)
`%
`<on`3`!`E)
`%
re`;
`%
`"db,to=`<db,"1"
`0`:on `-
`0v`K0"`#`%
to=db.`*Was or"0"
db.`*Was=`N
else`0v`K0"`-
db.`*Was=v
else
re`;
`%
`<safe(`@`+`@.SetCVar `4SetCVar,`/,to)
`0`<UI `- `<UI.refresh()`%
`%
]==]
