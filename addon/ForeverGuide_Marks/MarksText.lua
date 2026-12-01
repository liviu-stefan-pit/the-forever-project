-- Generated from MarksRare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.marksText = [==[
Marks.
then return 
local 
function
call(
,"CreateAnimation
end
plate
 and 
name
or""):gmatch("
route
("PLAYER_REGEN_ENABLED",
then
if not 
ForeverGuide
 in ipairs(
NS.
turn
,"SetDuration",0.
State
if 
 over the people
setting()
task
tonumber(
or 
C_CVar
M.redraw
float
waits
f:SetScript("
","
Marks
type(
=="
]=true
f.icon
`
`#NS=`0NS
`/`2`B `;`2marksText`)loadstring`)not `2compiling `"`'
`#`B,`5,P,T=`2`B,`2`5,`2Progress,`2Route.T
`#call=`$(o,`*,...)
`#fn=o`)o[`*]
`6fn `"fn(o,...)`'
`'
`#M={}
`2`BRare.M=M
`#`$ look(`9,`,)
`#out,mobs={},{}
f`;quest,ids in(`,`)`,.mobs `+(%w+):([%w,]+)")do mobs[`:quest,36)]=ids `'
f`;_,a`1`9[T.ACTIONS])do
`#k,q=P.inner.questOf(a)
`6a[1]`DL"`.
`6`Ca[2])`Dnumber"`. out[a[2]`E `'
else`6k`DC"`.
`#id=0
f`;more in(mobs[q]`+%w+")do
id=id+`:more,36)
out[id`E
`'
else`6k`DA"`;k`DT"`.
f`;id,what in(`,`)`,.npcs `+ n(%d+)([at%d]+)")do
if(what .."."):find(k:lower().. q .."%D")`. out[`:id)`E `'
`'
`'
`'
re`3 out
`'
`$ `=()
f`;unit in pairs(`!shown)do `!remove(unit)`'
`/`!hears `"`'
`#list=`5.read(C_NamePlate.GetNamePlates)
f`;_,`(`1`Clist)`Dtable"and list or{})do
`6`2isSecret(`()`;`C`()~="table"`"`'
`!add(`(.`*PlateUnitToken)
`'
`'
`$ M.change(`9,`,)
`!`9,`!`,,`!muted=`9,`9`)`,,nil
`!ids=`9`)look(`9,`,)or{}
`!tip="Click to hide `;show the markers`7`)monsters of this step."
`#hear=next(`!ids)and true `;nil
`6hear~=`!hears `.
`!hears=hear
`#`3=hear`)`2on `;`2off
`3("NAME_PLATE_UNIT_ADDED",`!add)
`3("NAME_PLATE_UNIT_REMOVED",`!remove)
`'
`2safe(`=)
`'
`$ M.mute()
`!muted=not `!muted
`=()
`'
`$ M.card(add)
`6M.`(s()~=false `"`'
add("`0 can put a small marker`7 a step is about. The game draws it only with fri`'ly `*`(s,`)they are off.`Acard")
add("Turn on`Abutton`A`(s",true,2)
add("Not now`Abutton`A`(s",false,2)
`'
`$ M.frame()
`6`!made>=40 `"`'
`!made=`!made+1
`#f=CreateFrame("Frame",nil,UIParent)
f:Hide()
f:SetSize(20,20)
`%f,"EnableMouse",false)
`F=f:CreateTexture(nil,"OVERLAY")
`F:SetAllPoints()
`F:SetTexture("Interface\\AddOns\\`0\\media\\mark")
`#fade,`>=`%f`&Group"),`%f`&Group")
`#a,b=`%fade`&`AAlpha"),`%`>`&`ATranslation")
`%a,"SetFromAlpha",0)
`%a,"SetToAlpha",1)
`%a`43)
`%b,"SetOffset",0,5)
`%b`47)
`%b,"SetSmoothing`AIN_OUT")
`%`>,"SetLooping`ABOUNCE")
`@OnShow",`$()
`%fade,"Play")
`%`>,"Play")
`')
`@OnHide",`$()
`%fade,"Stop")
`%`>,"Stop")
`')
re`3 f
`'
`#`$ `8
`#get=`<`)`<.GetCVar `;GetCVar
f`;_,`*`1{"`*`(ShowFri`'lyNpcs`A`*`(ShowFri`'lyNPCs`A`*`(ShowFri`'s"})do
`#v=`5.read(get,`*)
`6`Cv)`Dstring"`"`*,v `'
`'
`'
`$ M.`(s()
`#`*,v=`8
`6`* `"v~="0"`'
`'
`$ M.`3(on)
`#`*,v=`8
`/`* `"`'
`6`5.combat()`.
`!want=on
`/`!`? `.
`!`?=`$()
`2off`-`!`?)
`!`?=nil
`5.after(0,`$()`!`3(`!want)`')
`'
`2on`-`!`?)
`'
re`3
`'
`#db,to=`2db,"1"
`/on `.
`6v`D0"`"`'
to=db.`(Was or"0"
db.`(Was=nil
else`6v`D0"`.
db.`(Was=v
else
re`3
`'
`2safe(`<`)`<.SetCVar `;SetCVar,`*,to)
`6`2UI `. `2UI.refresh()`'
`'
]==]
