-- Generated from MarksRare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.marksText = [==[
Marks.
local 
then return 
function
end
 NS.isSecret(
 and 
 in ipairs(
call(
,"CreateAnimation
then
route
plates
name
","button","
if not 
ForeverGuide
quests
 in pairs(
=true
type(
left
or 
("PLAYER_REGEN_ENABLED",
setting(kind)
want
if 
 small marker over the
NS.
)=="number"
="table"
State
false
 draws it only with
return
,"SetDuration",0.
add("
are off.","card
C_CVar
M.redraw
float
list
nil
waits
)do
f:SetScript("
and 
=="
db[was]
enemies
Marks
not 
 or
kind
`
`"NS=`1NS
`0`=`S `7`=marksText`'loadstring`'`T`=compiling `#`%
`"`S,`@,P,T=`=`S,`=`@,`=Progress,`=Route.T
`"call=`$(o,`.,...)
`"fn=o`'o[`.]
`;fn `#fn(o,...)`%
`%
`"M={}
`=`SRare.M=M
`"DIGITS="0123456789abcdefghijklmnopqrstuvwxyz"
`"`$ mobsOf(`,,q)
`"key=""
repeat
`"d=q%36
key,q=DIGITS:sub(d+1,d+1).. key,(q-d)/36
until q==0
`C(`,`'`,.mobs`U""):match(" ".. key ..":([%w,;]+)")or""
`%
`"`$ look(task,`,,out,`2)
f`7_,a`(task[T.ACTIONS]`M
`"k,q=P.inner.questOf(a)
`;a[1]`PL"`+
`;`5a[2]`>`+ out[a[2]]`4 `%
else`;k`PC"`+
`"kills,drops=mobsOf(`,,q):match("^([^;]*);?(.*)$")
f`7what,ids`({kills,drops}`M
`"id=0
f`7more in ids:gmatch("%w+"`M
id=id+tonumber(more,36)
`"of=out[id]
`;of==`K `+
of={}
out[id]=of
`%
`;of~`4 `+ of[#of+1],of[#of+2]=q,what `%
`%
`%
`2[q]`4
else`;k`PA"`7k`PT"`+
f`7id,what in(`,`'`,.npcs`U""):gmatch(" n(%d+)([at%d]+)"`M
if(what .."."):find(k:lower().. q .."%D")`+ out[tonumber(id)]`4 `%
`%
`%
`%
`%
`$ `H()
f`7unit`3`!shown`M `!remove(unit)`%
`0`!hears `#`%
`"`J=`@.read(C_NamePlate.GetNamePlates)
f`7_,plate`(`5`J)=`?`O`J`U{}`M
if`&plate)`7`5plate)~`?`#`%
`!add(plate.`.PlateUnitToken)
`%
`%
`"`$ `6Of(q)
`"`J=C_QuestLog`'`@.read(C_QuestLog.GetQuestObjectives,q)
`;`5`J)~`?`7`T`J[1]`#`K `%
`"`6={kill=`A,item=`A,all=""}
f`7_,o`(`J`M
`;`5o)~`?or`&o.finished)or`&o.text)or`&o.type)`#`K `%
`"got,`:=o.numFulfilled,o.numRequired
if`&got)or`&`:)`#`K `%
`"done=o.finished=`4`U(`5`:`>`O`:>0`'`5got`>`Ogot>=`:)
`"words=`5o.text)`Pstring"`Oo.text:lower()or""
`;o.type`Pitem"`7o.type`Pobject"`+
`6.item=`6.item `7`Tdone
else
`6.all=`6.all .."\n".. words
`0done `+
`6.kill`4
`6[#`6+1]=words
`%
`%
`%
`C `6
`%
`$ M.change(task,`,,trip,id,key)
`;id~=`!id `7`,~=`!`, `+ `!muted=`K `%
`"`2={}
`!id,`!key,`!`,,`!ids,`!`6=id,key,task`'`,,{},{}
f`7_,m`(trip`U(task and{{t=task,open`4}})or{}`M
`;m.open `+ look(m.t,`,,`!ids,`2)`%
`%
`!mobs=`K
f`7_,of`3`!ids`M
`;of~`4 `+ `!mobs`4 `%
`%
`!`2={}
f`7q`3`2`M
`!`2[#`!`2+1]=q
`!`6[q]=`6Of(q)
`%
`!bits=`!state()
`!tip="Click to hide `7show the markers over the people`'monsters of this step."
`"hear=next(`!ids)`Otrue `7`K
`;hear~=`!hears `+
`!hears=hear
`"turn=hear`'`=on `7`=off
turn("NAME_PLATE_UNIT_ADDED",`!add)
turn("NAME_PLATE_UNIT_REMOVED",`!remove)
`%
`=safe(`H)
`%
`$ M.mute()
`!muted=`T`!muted
`H()
`%
`$ M.card(add)
`0`=db.`-Asked`'M.`-()==`A `+
`E`1 can put a`< people a step is about. The game`B fri`%ly `.`-,`'they `F")
`ETurn on`/`-",true,2)
`ENot now`/`-",`A,2)
else`;`!mobs`'`T`=db.enemyPlatesAsked`'M.`-("`R")==`A `+
`E`1 can put a`< monsters this step needs. The game`B enemy `.`- (V),`'they `F")
`ETurn on`/enemy`-",true,2)
`ENot now`/enemy`-",`A,2)
`%
`%
`$ M.frame()
`;`!made>=40 `#`%
`!made=`!made+1
`"f=CreateFrame("Frame",`K,UIParent)
f:Hide()
f:SetSize(20,20)
`)f,"EnableMouse",`A)
f.icon=f:CreateTexture(`K,"OVERLAY")
f.icon:SetAllPoints()
f.icon:SetTexture("Interface\\AddOns\\`1\\media\\mark")
`"fade,`I=`)f`*Group"),`)f`*Group")
`"a,b=`)fade`*","Alpha"),`)`I`*","Translation")
`)a,"SetFromAlpha",0)
`)a,"SetToAlpha",1)
`)a`D3)
`)b,"SetOffset",0,5)
`)b`D7)
`)b,"SetSmoothing","IN_OUT")
`)`I,"SetLooping","BOUNCE")
`NOnShow",`$()
`)fade,"Play")
`)`I,"Play")
`%)
`NOnHide",`$()
`)fade,"Stop")
`)`I,"Stop")
`%)
`C f
`%
`"NAMES={fri`%s={"`.plateShowFri`%lyNpcs","`.plateShowFri`%lyNPCs","`.plateShowFri`%s"},`R={"`.plateShowEnemies"}}
`"`$ `9
`"get=`G`'`G.GetCVar `7GetCVar
f`7_,`.`(NAMES[`V`U"fri`%s"]`M
`"v=`@.read(get,`.)
`;`5v)`Pstring"`#`.,v `%
`%
`%
`$ M.`-(`V)
`"`.,v=`9
`;`. `#v~="0"`%
`%
`$ M.turn(on,`V)
`"`.,v=`9
`0`. `#`%
`;`@.combat()`+
`!`:=`!`:`U{}
`!`:[`V`U"fri`%s"]=on
`0`!`L `+
`!`L=`$()
`=off`8`!`L)
`!`L=`K
`@.after(0,`$()
`"`:=`!`:`U{}
`!`:=`K
f`7k,to`3`:`M `!turn(to,k~="fri`%s"`Ok `7`K)`%
`%)
`%
`=on`8`!`L)
`%
`C
`%
`"db,to,was=`=db,"1",`V`P`R"and"enemyPlateWas"or"plateWas"
`0on `+
`;v`P0"`#`%
to=`Qor"0"
`Q=`K
else`;v`P0"`+
`Q=v
else
`C
`%
`=safe(`G`'`G.SetCVar `7SetCVar,`.,to)
`;`=UI `+ `=UI.refresh()`%
`%
]==]
