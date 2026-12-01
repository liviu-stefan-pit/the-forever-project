-- Generated from Goals.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.goalsText = [==[
local 
then return end
 and 
function M.
 then
want
level
name
plainly(State.read(
 or 
end
 in ipairs(
if 
not 
change
,"number")
goal
heads[q
return
plainly(
.text
ClearAllPoints
true
got
 ".. 
 waits under Behind you
bits[
toast
meter
done
UI.
then
and 
%s*%d+%s
P.inner.
[T.ACTIONS]
false
m.bar
count
item
for 
r,gr,b
State
g.lit
 .."
,"SetTextColor",
function
number
*0.5+0.5
 and
,nil
`
`!NS=ForeverGuideNS
`-NS.`1sText`#loadstring`#`.NS.compiling `"
`!UI,P,`K,T=NS.UI,NS.Progress,NS.`K,NS.Route.T
`!call,NONE=`?call,{}
`!M={}
NS.UIGoals.UI=M
`!`O `4v,kind)
`-`.NS.isSecret(v)`Atype(v)==kind`% `3 v `+
`+
`$`1(g)
`!`8,`&,`(
`-g.q`%
`!list=C_QuestLog`#`K.read(C_QuestLog.GetQuestObjectives,g.q)
`!o=type(list)=="table"`Alist[g.n]
`-type(o)~="table"`"
`8,`&,`(=`4o.numFulfilled`0or 0,`4o.numRequired`0or 0,`4o`5,"string")
`!`>=`4o.finished,"boolean")or(`&>0`#`8>=`&)
`-`.`( `"
`(=`(:gsub("^`B*/`B*",""):gsub("%s*:?`B*/`B*$","")
`-`&<1`% `&=1 `+
`-`>`% `8=`& `+
`3 `(,`8>`&`#`&`*`8,`&,`>
else`-g.`H`%
`!`Hs=C_Item`*NONE
`8=`)`Hs.GetItemCount`*GetItemCount,g.`H)`0
`(=`)`Hs.GetItemNameByID`*GetItemInfo,g.`H),"string")or"Items to collect"
`&=g.`&
else
`!`',xp,most=`K.`'(),`)UnitXP,"player")`0,`)UnitXPMax,"player")`0
`-`.`'`*`.xp `"
`-`'>g.`'`% `3"Level`9g.`',1,1,`7 `+
`-`'==g.`'`%
`8,`&,`(=xp,g.extra`*0,"XP into `'`9g.`'
`-`&==0`% `3"Level`9g.`',1,1,`7 `+
else
`8,`&,`(=xp,most,"XP to `'`9`'+1 ..(`'+1<g.`'`R" of`9g.`' or"")
`+
`+
`-`.`8`*`.`&`*`&<1 `"
`3 `(,`8>`&`#`&`*`8,`&,`8>=`&
`+
`$`=(g)
`!`(,`8,`&,`>=M.`1(g)
`!m=g.`=
`-`.`(`*`.m `"
`-g.`8`#`8>g.`8`%
`-`.`L`% `K.after(0.6,`?unlit)`+
`L=`7
`+
g.`8=`8
`!`J=0.88,0.72,0.35
`-`>`% `J=0.36,0.75,0.45 `+
`-`L`% `J=r`Q,gr`Q,b`Q `+
`-g.`(~=`(`%
g.`(=`(
g`5:SetText(`()
`+
m.`G:SetText(g.q`#`&==1`R(`>`R"`>"or"")or `8`M /`9`&)
call(m.`G`N`J)
call(g`5`N`>`#0.62`*0.95,`>`#0.78`*0.92,`>`#0.64`*0.84)
m.box:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\"..(`>`R"here"or"box"));
(`F.SetColorTexture`*`F.SetTexture)(`F,`J,1)
`F:SetWidth(math.max(1,m.wide*`8/`&));
(`8>0`#`F.Show`*`F.Hide)(`F)
`+
`$`=All(dim)
`I_,g`,`?`1s)do
`-`.dim`*`L`%
`-dim`% `L=nil `+
M.`=(g)
`+
`+
`+
`$gauge(r,g,k,width)
`!m=`?`=s[k]or `?newMeter(k)
`!_,_,`&=M.`1(g)
`!`P=`&`R(`&>1`*`.g.q)and#(`&`M /`9`&)*8+4`*40
g.`=,g`5,g.`(=m,r`5`S
m.row=r
m:SetParent(r)
m:`6()
m:SetAllPoints(r)
m.wide=width-26
m.`G:SetWidth(`P)
call(r`5,"`6")
r`5:SetPoint("TOPLEFT",r,"TOPLEFT",22,-3)
m:Show()
`3 width-30-`P
`+
`$ungauge()
`I_,m`,`?`=s)do
`!r=m.row
m:Hide()
`-r`%
m.row=nil
r`5:`6()
r`5:SetPoint("CENTER")
`+
`+
`+
`$`1sOf(t,quests,add)
`!out,heads={},{}
`!several,only=`E`S
`I_,a`,t`D)do
`!k,q=`CquestOf(a)
`-k=="C"`@
`-only`#q~=only`% several=`7 `+
only=q
`+
`+
`!`O `1(g)
`!`(=M.`1(g)
`-`.`( `"
out[#out+1]=g
add(`(,"`1"`S`S`S`S,g)
`+
`I_,a`,t`D)do
`!k,q,n=`CquestOf(a)
`-k=="C"`A`.`2`M/"..(n`*0)]`A`.`2`M/0"]`@
`2`M/"..(n`*0)]=`7
`!c=`Ccode(q)
`!`(=quests[q]`Aquests[q][3]or"the quest"
`-c%4>=2`%
`-several`#`.`2]`@ add(`(,"head")`+
`2]=`7
`!`G=math.floor(c/8)%32
`!from,to=n,n
`-`.n`*n<1`*n>`G`% from,to=1,`G `+
`Ii=from,to do `1({q=q,n=i})`+
else`-c%2==0`#`.`2]`A`.`Cexcluded(q)`@
`2]=`7
add("Not in your quest log: take`9`(`M first.","small")
`+
else`-a[1]=="I"`A`.k`#type(a[3])=="`P"`@
`1({`H=a[2],`&=a[3]})
else`-a[1]=="X"`@
`1({`'=a[2],extra=a[3]})
`+
`+
`3 out[1]`Aout`*nil
`+
`!EVENTS={"QUEST_LOG_UPDATE","UNIT_QUEST_LOG_CHANGED","BAG_UPDATE_DELAYED","PLAYER_XP_UPDATE","PLAYER_LEVEL_UP"}
`$watch(`1s)
`!old=`?`1s
`?`1s=`1s
`!bits={`E,`E,`E,`E,`E}
`Ik,g`,`1s`*NONE)do
`!o=old`#old[k]
`-o`#o.q==g.q`#o.n==g.n`#o.`H==g.`H`#o.`'==g.`'`% g.`8,`L=o.`8,o.lit `+
`-g.q`%
`;1],`;2]=`7,`7
else`-g.`H`%
`;3]=`7
else
`;4],`;5]=`7,`7
`+
M.`=(g)
`+
`?hears=`?hears or{}
`Ik,event`,EVENTS)do
`-`;k]~=(`?hears[k]or `E)`@
`?hears[k]=`;k];
(`;k]`ANS.on`*NS.off)(event,`?`Ged)
`+
`+
`+
`$`<(text,undo)
`!`<={text,undo}
`?told=`<
`?refresh()
`K.after(undo`#5`*8,`O()
`-`?told~=`< `"
`?told=nil
`?refresh()
`+)
`+
`!WORDS={skip="Skipped. It`:.",go="Moved there.",catchup="Catching up.",skipquest="Left `Ilater."}
`$news(what,`()
`!`/=NS.Planner.`/
`-`/~=`?seen`%
`?seen=`/
`!first=`/`#`/.kind=="auto"`A`/.tasks[1]
`!a=first`#first`D[1]
`-`/`% M.`<(a`#a[1]=="L"and"Trainer visited."or `/.travel`R"Skipped."or WORDS[`/.kind]or"Done.",`7)`+
`+
`-what=="later"`@
M.`<(`(`M is too hard `Iyou now. It comes back later.")
else`-what=="back"`@
M.`<(`(`M fits your `' now. It`:.")
else`-what=="caughtup"`@
M.`<("All caught up. Back on the route.")
`+
`+
]==]
