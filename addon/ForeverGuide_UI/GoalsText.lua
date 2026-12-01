-- Generated from Goals.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.goalsText = [==[
local 
then return end
 in ipairs(
function M.
 then
 and 
want
level
plainly(State.read(
end
name
 or 
if not 
change
for _,
goal
,"number")
if 
done
plainly(
.text
ClearAllPoints
got
 ".. 
 waits under Behind you
bits[
toast
meter
return
UI.
%s*%d+%s
[T.ACTIONS]
m.bar
true
count
item
then
not 
r,gr,b
State
false
g.lit
and
,"SetTextColor",
list
or 
function
number
 .." 
*0.5+0.5
P.inner.
)do
=="
GetItemCount
NS.
from
`
`!NS=ForeverGuideNS
`2`W`0sText`&loadstring`&`F`Wcompiling `"
`!UI,P,`H,T=`WUI,`WProgress,`W`H,`WRoute.T
`!call,NONE=`>call,{}
`!M={}
`WUIGoals.UI=M
`!`O `4v,kind)
`-`WisSecret(v)`K type(v)==kind`% `= v `*
`*
`$`0(g)
`!`7,`',`+
`2g.q`%
`!`M=C_QuestLog`&`H.read(C_QuestLog.GetQuestObjectives,g.q)
`!o=type(`M)`Utable"`K `M[g.n]
`2type(o)~="table"`"
`7,`',`+=`4o.numFulfilled`1`N0,`4o.numRequired`1`N0,`4o`5,"string")
`!`3=`4o.finished,"boolean")or(`'>0`&`7>=`')
`-`+ `"
`+=`+:gsub("^`?*/`?*",""):gsub("%s*:?`?*/`?*$","")
`2`'<1`% `'=1 `*
`2`3`% `7=`' `*
`= `+,`7>`'`&`'`,`7,`',`3
else`2g.`D`%
`!`Ds=C_Item`,NONE
`7=`)`Ds.`V`,`V,g.`D)`1
`+=`)`Ds.GetItemNameByID`,GetItemInfo,g.`D),"string")or"Items to collect"
`'=g.`'
else
`!`(,xp,most=`H.`((),`)UnitXP,"player")`1,`)UnitXPMax,"player")`1
`-`(`,`Fxp `"
`2`(>g.`(`% `="Level`8g.`(,1,1,`B `*
`2`(==g.`(`%
`7,`',`+=xp,g.extra`,0,"XP into `(`8g.`(
`2`'==0`% `="Level`8g.`(,1,1,`B `*
else
`7,`',`+=xp,most,"XP to `(`8`(+1 ..(`(+1<g.`( `K" of`8g.`( or"")
`*
`*
`-`7`,`F`'`,`'<1 `"
`= `+,`7>`'`&`'`,`7,`',`7>=`'
`*
`$`<(g)
`!`+,`7,`',`3=M.`0(g)
`!m=g.`<
`-`+`,`Fm `"
`3=`3`,g.ticked
`2g.`7`&`7>g.`7`%
`-`J`% `H.after(0.6,`>unlit)`*
`J=`B
`*
g.`7=`7
`!`G=0.88,0.72,0.35
`2`3`% `G=0.36,0.75,0.45 `*
`2`J`% `G=r`R,gr`R,b`R `*
`2g.`+~=`+`%
g.`+=`+
g`5:SetText(`+)
`*
m.`C:SetText(g.q`&`'==1 `K(`3 `K"`3"or"")`N`7`Q/`8`')
call(m.`C`L`G)
call(g`5`L`3`&0.62`,0.95,`3`&0.78`,0.92,`3`&0.64`,0.84)
m.box:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\"..(`3 `K"here"or"box"));
(`A.SetColorTexture`,`A.SetTexture)(`A,`G,1)
`A:SetWidth(math.max(1,m.wide*`7/`'));
(`7>0`&`A.Show`,`A.Hide)(`A)
`*
`$`<All(dim)
`/g`#`>`0s`T
`-dim`,`J`%
`2dim`% `J=nil `*
M.`<(g)
`*
`*
`*
`$gauge(r,g,k,width)
`!m=`>`<s[k]`N`>newMeter(k)
`!_,_,`'=M.`0(g)
`!`P=`' `K(`'>1`,`Fg.q)`K#(`'`Q/`8`')*8+4`,40
g.`<,g`5,g.`+=m,r`5,nil
m.row=r
m:SetParent(r)
m:`6()
m:SetAllPoints(r)
m.wide=width-26
m.`C:SetWidth(`P)
call(r`5,"`6")
r`5:SetPoint("TOPLEFT",r,"TOPLEFT",22,-3)
m:Show()
`= width-30-`P
`*
`$ungauge()
`/m`#`>`<s`T
`!r=m.row
m:Hide()
`2r`%
m.row=nil
r`5:`6()
r`5:SetPoint("CENTER")
`*
`*
`*
`$`0sOf(rows,quests,add,out,seen,`+d)
`!`M,of={},{}
`!`O `0(g,key,m)
`2seen[key]`N`FM.`0(g)`"
seen[key]=`B
g.ticked=`Fm.open`&P.status(m.t)`U`3"`Nnil
out[#out+1]=g
add((M.`0(g)),"`0",nil,nil,nil,nil,g)
`*
`/m`#rows`T
`/a`#m.t`@`T
`!k,q,n=`SquestOf(a)
`2k`UC"`E
`-of[q]`E
of[q]={}
`M[#`M+1]=q
`*
table.insert(of[q],{m,n})
`*
`*
`*
`/q`#`M`T
`!c=`Scode(q)
`!`+=quests[q]`K quests[q][3]or"the quest"
`2c%4>=2`%
`2`+d or#`M>1`% add(`+,"head")`*
`!`C=math.floor(c/8)%32
`/e`#of[q]`T
`!`X,to=e[2],e[2]
`-`X`,`X<1`,`X>`C`% `X,to=1,`C `*
f`Ni=`X,to do `0({q=q,n=i},q .."/".. i,e[1])`*
`*
else`2c%2==0`&`F`Sexcluded(q)`E
add("Not in your quest log: take`8`+`Qfirst.","small")
`*
`*
`/m`#rows`T
`/a`#m.t`@`T
`2a[1]`UI"`K `Fa[4]`K type(a[3])`U`P"`E
`0({`D=a[2],`'=a[3]},"i".. a[2],m)
else`2a[1]`UX"`E
`0({`(=a[2],extra=a[3]},"x".. a[2].."/"..(a[3]`N0),m)
`*
`*
`*
`*
`!EVENTS={"QUEST_LOG_UPDATE","UNIT_QUEST_LOG_CHANGED","BAG_UPDATE_DELAYED","PLAYER_XP_UPDATE","PLAYER_LEVEL_UP"}
`$watch(`0s)
`!old=`>`0s
`>`0s=`0s
`!bits={`I,`I,`I,`I,`I}
`/g`#`0s`,NONE`T
`/o`#old`,NONE`T
`2o.q==g.q`&o.n==g.n`&o.`D==g.`D`&o.`(==g.`(`% g.`7,`J=o.`7,o.lit `*
`*
`2g.q`%
`:1],`:2]=`B,`B
else`2g.`D`%
`:3]=`B
else
`:4],`:5]=`B,`B
`*
M.`<(g)
`*
`>hears=`>hears or{}
f`Nk,event`#EVENTS`T
`2`:k]~=(`>hears[k]`N`I)`E
`>hears[k]=`:k];
(`:k]`K `Won`,`Woff)(event,`>`Ced)
`*
`*
`*
`$`;(text,undo)
`!`;={text,undo}
`>told=`;
`>refresh()
`H.after(undo`&5`,8,`O()
`2`>told~=`; `"
`>told=nil
`>refresh()
`*)
`*
`!WORDS={skip="Skipped. It`9.",go="Moved there.",catchup="Catching up.",skipquest="Left f`Nlater."}
`$news(what,`+)
`!`.=`WPlanner.`.
`2`.~=`>seen`%
`>seen=`.
`!first=`.`&`..kind`Uauto"`K `..tasks[1]
`!a=first`&first`@[1]
`2`.`% M.`;(a`&a[1]`UL"`K"Trainer visited."`N`..travel `K"Skipped."`NWORDS[`..kind]or"Done.",`B)`*
`*
`2what`Ulater"`E
M.`;(`+`Qis too hard f`Nyou now. It comes back later.")
else`2what`Uback"`E
M.`;(`+`Qfits your `( now. It`9.")
else`2what`Ucaughtup"`E
M.`;("All caught up. Back on the route.")
`*
`*
]==]
