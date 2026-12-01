-- Generated from MarksRare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.marksText = [==[
Marks.
then return 
local 
function
end
call(
,"CreateAnimation
plate
 in ipairs(
 and 
route
name
then
or""):gmatch("
("PLAYER_REGEN_ENABLED",
if 
ForeverGuide
NS.
or 
,"SetDuration",0.
State
 over the people
setting()
tonumber(
turn
C_CVar
M.redraw
float
not 
waits
f:SetScript("
","
or{})do
task
true
Marks
type(
 look(
=="
f.icon
`
`#NS=`1NS
`0`=`2`D `3`2marksText`*loadstring`*`=`2compiling `"`%
`#`D,`5,P,T=`2`D,`2`5,`2Progress,`2Route.T
`#call=`$(o,`,,...)
`#fn=o`*o[`,]
`0fn `"fn(o,...)`%
`%
`#M={}
`2`DRare.M=M
`#`$`F`B,`+,out)
`#mobs={}
f`3quest,ids in(`+`*`+.mobs `.(%w+):([%w,]+)")do mobs[`8quest,36)]=ids `%
f`3_,a`)`B[T.ACTIONS])do
`#k,q=P.inner.questOf(a)
`0a[1]`GL"`-
`0`Ea[2])`Gnumber"`- out[a[2]]=`C `%
else`0k`GC"`-
`#id=0
f`3more in(mobs[q]`.%w+")do
id=id+`8more,36)
out[id]=`C
`%
else`0k`GA"`3k`GT"`-
f`3id,what in(`+`*`+.npcs `. n(%d+)([at%d]+)")do
if(what .."."):find(k:lower().. q .."%D")`- out[`8id)]=`C `%
`%
`%
`%
`%
`$ `;()
f`3unit in pairs(`!shown)do `!remove(unit)`%
`0`=`!hears `"`%
`#list=`5.read(C_NamePlate.GetNamePlates)
f`3_,`(`)`Elist)`Gtable"and list `A
`0`2isSecret(`()`3`E`()~="table"`"`%
`!add(`(.`,PlateUnitToken)
`%
`%
`$ M.change(`B,`+,trip,id,key)
`0id~=`!id `3`+~=`!`+ `- `!muted=nil `%
`!id,`!key,`!`+,`!ids=id,key,`B`*`+,{}
f`3_,m`)trip or(`B and{{t=`B,open=`C}})`A
`0m.open `-`Fm.t,`+,`!ids)`%
`%
f`3_,m`)trip`*trip.also `A`Fm.t,`+,`!ids)`%
`!tip="Click to hide `3show the markers`6`*monsters of this step."
`#hear=next(`!ids)and `C `3nil
`0hear~=`!hears `-
`!hears=hear
`#`9=hear`*`2on `3`2off
`9("NAME_PLATE_UNIT_ADDED",`!add)
`9("NAME_PLATE_UNIT_REMOVED",`!remove)
`%
`2safe(`;)
`%
`$ M.mute()
`!muted=`=`!muted
`;()
`%
`$ M.card(add)
`0M.`(s()~=false `"`%
add("`1 can put a small marker`6 a step is about. The game draws it only with fri`%ly `,`(s,`*they are off.`@card")
add("Turn on`@button`@`(s",`C,2)
add("Not now`@button`@`(s",false,2)
`%
`$ M.frame()
`0`!made>=40 `"`%
`!made=`!made+1
`#f=CreateFrame("Frame",nil,UIParent)
f:Hide()
f:SetSize(20,20)
`&f,"EnableMouse",false)
`H=f:CreateTexture(nil,"OVERLAY")
`H:SetAllPoints()
`H:SetTexture("Interface\\AddOns\\`1\\media\\mark")
`#fade,`<=`&f`'Group"),`&f`'Group")
`#a,b=`&fade`'`@Alpha"),`&`<`'`@Translation")
`&a,"SetFromAlpha",0)
`&a,"SetToAlpha",1)
`&a`43)
`&b,"SetOffset",0,5)
`&b`47)
`&b,"SetSmoothing`@IN_OUT")
`&`<,"SetLooping`@BOUNCE")
`?OnShow",`$()
`&fade,"Play")
`&`<,"Play")
`%)
`?OnHide",`$()
`&fade,"Stop")
`&`<,"Stop")
`%)
re`9 f
`%
`#`$ `7
`#get=`:`*`:.GetCVar `3GetCVar
f`3_,`,`){"`,`(ShowFri`%lyNpcs`@`,`(ShowFri`%lyNPCs`@`,`(ShowFri`%s"})do
`#v=`5.read(get,`,)
`0`Ev)`Gstring"`"`,,v `%
`%
`%
`$ M.`(s()
`#`,,v=`7
`0`, `"v~="0"`%
`%
`$ M.`9(on)
`#`,,v=`7
`0`=`, `"`%
`0`5.combat()`-
`!want=on
`0`=`!`> `-
`!`>=`$()
`2off`/`!`>)
`!`>=nil
`5.after(0,`$()`!`9(`!want)`%)
`%
`2on`/`!`>)
`%
re`9
`%
`#db,to=`2db,"1"
`0`=on `-
`0v`G0"`"`%
to=db.`(Was or"0"
db.`(Was=nil
else`0v`G0"`-
db.`(Was=v
else
re`9
`%
`2safe(`:`*`:.SetCVar `3SetCVar,`,,to)
`0`2UI `- `2UI.refresh()`%
`%
]==]
