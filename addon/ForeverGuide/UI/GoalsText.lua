-- Generated from Goals.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.goalsText = [==[
local 
then return end
 in ipairs(
 and 
function
then
want
 or 
level
name
plainly(State.read(
end
ClearAllPoints
if not 
number
,"SetTextColor",
change
for _,
goal
if 
.meter
.text
:SetPoint("
count
plainly(
M.toast(
done
got
 waits under Behind you
bits[
return
".. 
not P.inner.excluded(
%s*%d+%s
:SetWidth(math.max(1
UI.hears
[T.ACTIONS]
true
item
and
State
false
g.lit
or 
not 
TOPLEFT",
list
UI.
call
of[q]
type(
`
`!NS=ForeverGuideNS
`4NS.`3sText`$loadstring`$`MNS.compiling `"
`!UI,P,`I,T=NS.UI,NS.Progress,NS.`I,NS.Route.T
`!`Q,NONE=`P`Q,{}
`!M={}
NS.UIGoals.UI=M
`!`% `9v,kind)
`.NS.isSecret(v)`H `Sv)==kind `& `? v `,
`,
`% M.`3(g)
`!`<,`',`*
`4g.q `&
`!`O=C_QuestLog`$`I.read(C_QuestLog.GetQuestObjectives,g.q)
`!o=`S`O)=="table"`H `O[g.n]
`4`So)~="table"`"
`<,`',`*=`9o.numFulfilled,"`/")`L0,`9o.numRequired,"`/")`L0,`9o`6,"string")
`!`;=`9o.finished,"boolean")or(`'>0`$`<>=`')
`.`* `"
`*=`*:gsub("^`B*/`B*",""):gsub("%s*:?`B*/`B*$","")
`4`'<1 `& `'=1 `,
`4`; `& `<=`' `,
`? `*,`<>`'`$`'`(`<,`',`;
else`4g.`G `&
`!`Gs=C_Item`(NONE
`<=`+`Gs.GetItemCount`(GetItemCount,g.`G),"`/")
`*=`+`Gs.GetItemNameByID`(GetItemInfo,g.`G),"string")or"Items to collect"
`'=g.`'
else
`!`),xp,most=`I.`)(),`+UnitXP,"player"),"`/"),`+UnitXPMax,"player"),"`/")
`.`)`(`Mxp `"
`4`)>g.`) `& `?"Level `@g.`),1,1,`F `,
`4`)==g.`) `&
`<,`',`*=xp,g.extra`(0,"XP into `) `@g.`)
`4`'==0 `& `?"Level `@g.`),1,1,`F `,
else
`<,`',`*=xp,most,"XP to `) `@`)+1 ..(`)+1<g.`) `H" of `@g.`) or"")
`,
`,
`.`<`(`M`'`(`'<1 `"
`? `*,`<>`'`$`'`(`<,`',`<>=`'
`,
`% M`5(g)
`!`*,`<,`',`;=M.`3(g)
`!m=g`5
`.`*`(`Mm `"
`;=`;`(g.ticked
`4g.`<`$`<>g.`< `&
`.`K `& `I.after(0.6,`Punlit)`,
`K=`F
`,
g.`<=`<
`4g.`*~=`* `&
g.`*=`*
g`6:SetText(`*)
`,
m.`8:SetText(g.q`$`'==1 `H(`; `H"Done"or"-")`L`< .."/`@`')
`4`; `&
`Q(m.`8`00.36,0.75,0.45)
`Q(g`6`00.62,0.57,0.48)
else
`!lit=`K`$1`(0
`Q(m.`8`0lit>0`$1`(0.88,lit>0`$1`(0.72,lit>0`$1`(0.35)
`Q(g`6`00.95,0.92,0.84)
`,
`!share=`'>0`$math.min(1,`</`')`L0
m.fill`C,math.floor((m.span`(0)*share+0.5)))
`!fill=m.fill;
(fill.SetColorTexture`(fill.SetTexture)(fill,`;`$0.36`(0.88,`;`$0.75`(0.72,`;`$0.45`(0.35,share>0`$1`(0)
`,
`% M`5All(dim)
`2g`#`P`3s)do
`.dim`(`K `&
`4dim `& `K=nil `,
M`5(g)
`,
`,
`,
`% M.gauge(r,g,k,width,off)
`!m=UI`5s[k]`L`PnewMeter(k)
`!_,_,`'=M.`3(g)
`!`/=`' `H(`'>1`(`Mg.q)`H#(`' .."/`@`')*7+8`(30
g`5,g`6,g.`*=m,r`6,nil
m.row=r
m:SetParent(r)
m:`-()
m:SetAllPoints(r)
m.`8:SetWidth(`/)
m.`8:`-()
m.`8`7`N8+off,-3)
`Q(r`6,"`-")
r`6`7`Nr,"`N10+`/+off,-3)
m.span=width-18-`/-off
m.track:`-()
m.track`7BOTTOMLEFT",r,"BOTTOMLEFT",10+`/+off,2)
m.track`C,m.span))
m:Show()
`? width-14-`/-off
`,
`% M.ungauge()
`2m`#UI`5s)do
`!r=m.row
m:Hide()
`4r `&
m.row=nil
r`6:`-()
r`6`7CENTER")
`,
`,
`,
`% M.`3sOf(rows,quests,add,out,seen,`*d)
`!`O,of={},{}
`!`% `3(g,key,m)
`4seen[key]`L`MM.`3(g)`"
seen[key]=`F
g.ticked=`Mm.open`$P.status(m.t)=="`;"`Lnil
out[#out+1]=g
add((M.`3(g)),"`3",nil,nil,nil,nil,g)
`,
`2m`#rows)do
`2a`#m.t`E)do
`!k,q,n=P.inner.questOf(a)
`4k=="C"`&
`.`R`&
`R={}
`O[#`O+1]=q
`,
table.insert(`R,{m,n})
`,
`,
`,
`2q`#`O)do
`!c=P.inner.code(q)
`!`*=quests[q]`H quests[q][3]or"the quest"
`!own=`S`*d)=="`%"
`4own `H(c%4>=2 or(c%2==0`$`Aq)))`& `*d(q,`R[1][1])`,
`4c%4>=2 `&
`.own `H(`*d or#`O>1)`& add(`*,"head")`,
`!`8=math.floor(c/8)%32
`2e`#`R)do
`!from,to=e[2],e[2]
`.from`(from<1`(from>`8 `& from,to=1,`8 `,
f`Li=from,to do `3({q=q,n=i},q .."/`@i,e[1])`,
`,
else`4c%2==0`$`Aq)`&
add("Not in your quest log: take `@`* .." first.","small")
`,
`,
`2m`#rows)do
`2a`#m.t`E)do
`4a[1]=="I"`H `Ma[4]`H `Sa[3])=="`/"`&
`3({`G=a[2],`'=a[3]},"i`@a[2],m)
else`4a[1]=="X"`&
`3({`)=a[2],extra=a[3]},"x`@a[2].."/"..(a[3]`L0),m)
`,
`,
`,
`,
`!EVENTS={"QUEST_LOG_UPDATE","UNIT_QUEST_LOG_CHANGED","BAG_UPDATE_DELAYED","PLAYER_XP_UPDATE","PLAYER_LEVEL_UP"}
`% M.watch(`3s)
`!old=`P`3s
`P`3s=`3s
`!bits={`J,`J,`J,`J,`J}
`2g`#`3s`(NONE)do
`2o`#old`(NONE)do
`4o.q==g.q`$o.n==g.n`$o.`G==g.`G`$o.`)==g.`) `& g.`<,`K=o.`<,o.lit `,
`,
`4g.q `&
`>1],`>2]=`F,`F
else`4g.`G `&
`>3]=`F
else
`>4],`>5]=`F,`F
`,
M`5(g)
`,
`D=`D or{}
f`Lk,event`#EVENTS)do
`4`>k]~=(`D[k]`L`J)`&
`D[k]=`>k];
(`>k]`H NS.on`(NS.off)(event,`P`8ed)
`,
`,
`,
`% `:text,undo)
`!toast={text,undo}
`Ptold=toast
`Prefresh()
`I.after(undo`$5`(8,`%()
`4`Ptold~=toast `"
`Ptold=nil
`Prefresh()
`,)
`,
`!WORDS={skip="Skipped. It`=.",go="Moved there.",catchup="Catching up.",skipquest="Left f`Llater."}
`% M.news(what,`*)
`!`1=NS.Planner.`1
`4`1~=`Pseen `&
`Pseen=`1
`!first=`1`$`1.kind=="auto"`H `1.tasks[1]
`!a=first`$first`E[1]
`4`1 `& `:a`$a[1]=="L"`H"Trainer visited."`L`1.travel `H"Skipped."`LWORDS[`1.kind]or"Done.",`F)`,
`,
`4what=="later"`&
`:`* .." is too hard f`Lyou now. It comes back later.")
else`4what=="back"`&
`:`* .." fits your `) now. It`=.")
else`4what=="caughtup"`&
`:"All caught up. Back on the route.")
`,
`,
]==]
