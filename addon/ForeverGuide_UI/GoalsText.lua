-- Generated from Goals.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.goalsText = [==[
local 
then return end
 in ipairs(
function M.
 then
want
level
 and 
plainly(State.read(
name
end
or 
if not 
change
number
goal
if 
plainly(
.text
ClearAllPoints
".. 
 waits under Behind you
bits[
got
toast
meter
return
t[T.ACTIONS]
UI.
%s*%d+%s
true
count
item
"SetTextColor",c,c,
then
not 
State
false
g.lit
done
list
function
and 
P.inner.
 .."
)do
,"player"),"
=="
GetItemCount
NS.
from
`
`!NS=ForeverGuideNS
`1`R`0sText`(loadstring`(`D`Rcompiling `"
`!UI,P,`E,T=`RUI,`RProgress,`R`E,`RRoute.T
`!call,NONE=`=call,{}
`!M={}
`RUIGoals.UI=M
`!`J `2v,kind)
`-`RisSecret(v)`Ktype(v)==kind`% `; v `+
`+
`$`0(g)
`!`8,`&,`*
`1g.q`%
`!`I=C_QuestLog`(`E.read(C_QuestLog.GetQuestObjectives,g.q)
`!o=type(`I)`Ptable"`K`I[g.n]
`1type(o)~="table"`"
`8,`&,`*=`2o.numFulfilled,"`/")`,0,`2o.numRequired,"`/")`,0,`2o`3,"string")
`!`H=`2o.finished,"boolean")or(`&>0`(`8>=`&)
`-`* `"
`*=`*:gsub("^`>*/`>*",""):gsub("%s*:?`>*/`>*$","")
`1`&<1`% `&=1 `+
`1`H`% `8=`& `+
`; `*,`8>`&`(`& `,`8,`&,`H
else`1g.`A`%
`!`As=C_Item `,NONE
`8=`)`As.`Q `,`Q,g.`A),"`/")
`*=`)`As.GetItemNameByID `,GetItemInfo,g.`A),"string")or"Items to collect"
`&=g.`&
else
`!`',xp,most=`E.`'(),`)UnitXP`O`/"),`)UnitXPMax`O`/")
`-`' `,`Dxp `"
`1`'>g.`'`% `;"Level `5g.`',1,1,`? `+
`1`'==g.`'`%
`8,`&,`*=xp,g.extra `,0,"XP into `' `5g.`'
`1`&==0`% `;"Level `5g.`',1,1,`? `+
else
`8,`&,`*=xp,most,"XP to `' `5`'+1 ..(`'+1<g.`' and" of `5g.`' or"")
`+
`+
`-`8 `,`D`& `,`&<1 `"
`; `*,`8>`&`(`& `,`8,`&,`8>=`&
`+
`$`:(g)
`!`*,`8,`&,`H=M.`0(g)
`!m=g.`:
`-`* `,`Dm `"
`H=`H `,g.ticked
`1g.`8`(`8>g.`8`%
`-`G`% `E.after(0.6,`=unlit)`+
`G=`?
`+
g.`8=`8
`!c=`H`(0.55 `,`G`(1 `,0.82
`1g.`*~=`*`%
g.`*=`*
g`3:SetText(`*)
`+
m.`@:SetText(g.q`(`&==1 and"-"or"- `5`8`M/`5`&)
call(m.`@,`Bc)
call(g`3,`Bc)
`+
`$`:All(dim)
f`,_,g`#`=`0s`N
`-dim `,`G`%
`1dim`% `G=nil `+
M.`:(g)
`+
`+
`+
`$gauge(r,g,k,width)
`!m=`=`:s[k]`,`=newMeter(k)
`!_,_,`&=M.`0(g)
`!`/=`& and(`&>1 `,`Dg.q)and#(`&`M/`5`&)*7+14 `,10
g.`:,g`3,g.`*=m,r`3,nil
m.row=r
m:SetParent(r)
m:`4()
m:SetAllPoints(r)
m.`@:SetWidth(`/)
call(r`3,"`4")
r`3:SetPoint("TOPLEFT",r,"TOPLEFT",10+`/,-3)
m:Show()
`; width-14-`/
`+
`$ungauge()
f`,_,m`#`=`:s`N
`!r=m.row
m:Hide()
`1r`%
m.row=nil
r`3:`4()
r`3:SetPoint("CENTER")
`+
`+
`+
`$`0sOf(rows,quests,add,out,seen,`*d)
`!`I,of={},{}
`!`J `0(g,key,m)
`1seen[key]`,`DM.`0(g)`"
seen[key]=`?
g.ticked=`Dm.open`(P.status(m.t)`P`H"`,nil
out[#out+1]=g
add((M.`0(g)),"`0",nil,nil,nil,nil,g)
`+
f`,_,m`#rows`N
f`,_,a`#m.`<`N
`!k,q,n=`LquestOf(a)
`1k`PC"`C
`-of[q]`C
of[q]={}
`I[#`I+1]=q
`+
table.insert(of[q],{m,n})
`+
`+
`+
f`,_,q`#`I`N
`!c=`Lcode(q)
`!`*=quests[q]`Kquests[q][3]or"the quest"
`1c%4>=2`%
`1`*d or#`I>1`% add(`*,"head")`+
`!`@=math.floor(c/8)%32
f`,_,e`#of[q]`N
`!`S,to=e[2],e[2]
`-`S `,`S<1 `,`S>`@`% `S,to=1,`@ `+
f`,i=`S,to do `0({q=q,n=i},q`M/`5i,e[1])`+
`+
else`1c%2==0`(`D`Lexcluded(q)`C
add("Not in your quest log: take `5`*`M first.","small")
`+
`+
f`,_,m`#rows`N
f`,_,a`#m.`<`N
`1a[1]`PI"`K`Da[4]`Ktype(a[3])`P`/"`C
`0({`A=a[2],`&=a[3]},"i`5a[2],m)
else`1a[1]`PX"`C
`0({`'=a[2],extra=a[3]},"x`5a[2].."/"..(a[3]`,0),m)
`+
`+
`+
`+
`!EVENTS={"QUEST_LOG_UPDATE","UNIT_QUEST_LOG_CHANGED","BAG_UPDATE_DELAYED","PLAYER_XP_UPDATE","PLAYER_LEVEL_UP"}
`$watch(`0s)
`!old=`=`0s
`=`0s=`0s
`!bits={`F,`F,`F,`F,`F}
f`,_,g`#`0s `,NONE`N
f`,_,o`#old `,NONE`N
`1o.q==g.q`(o.n==g.n`(o.`A==g.`A`(o.`'==g.`'`% g.`8,`G=o.`8,o.lit `+
`+
`1g.q`%
`71],`72]=`?,`?
else`1g.`A`%
`73]=`?
else
`74],`75]=`?,`?
`+
M.`:(g)
`+
`=hears=`=hears or{}
f`,k,event`#EVENTS`N
`1`7k]~=(`=hears[k]`,`F)`C
`=hears[k]=`7k];
(`7k]`K`Ron `,`Roff)(event,`=`@ed)
`+
`+
`+
`$`9(text,undo)
`!`9={text,undo}
`=told=`9
`=refresh()
`E.after(undo`(5 `,8,`J()
`1`=told~=`9 `"
`=told=nil
`=refresh()
`+)
`+
`!WORDS={skip="Skipped. It`6.",go="Moved there.",catchup="Catching up.",skipquest="Left f`,later."}
`$news(what,`*)
`!`.=`RPlanner.`.
`1`.~=`=seen`%
`=seen=`.
`!first=`.`(`..kind`Pauto"`K`..tasks[1]
`!a=first`(firs`<[1]
`1`.`% M.`9(a`(a[1]`PL"and"Trainer visited."`,`..travel and"Skipped."`,WORDS[`..kind]or"Done.",`?)`+
`+
`1what`Plater"`C
M.`9(`*`M is too hard f`,you now. It comes back later.")
else`1what`Pback"`C
M.`9(`*`M fits your `' now. It`6.")
else`1what`Pcaughtup"`C
M.`9("All caught up. Back on the route.")
`+
`+
]==]
