-- Generated from Plan.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.planText = [==[
local 
return 
 and 
function 
then
tasks[
,q,objective
end
postponed
NS.char.
skipped
first
or 
ACTIONS
actions
flags:find("
:match("^
[STEP]
satisfied
 in ipairs(
if 
level
not 
name
questOf
and 
isBehind
leftOpen
last
need
false
other
.task
=I.cursorIndex()
G.route.steps[t
M.ordered(text)
head
people
true
=nil
C_PlayerInfo
base
code(q)
cu.back
placeOf(G,i,
)~="number"
shown
`
`!NS=ForeverGuideNS
`5NS.planText`#loadstring`#`7NS.compiling `% `"`(
`!L,P,T=NS.Planner,NS.Progress,NS.Route.T
`!I=P.inner
`!STEP,IDX,`.,TEXT=T.STEP,T.IDX,T.`.,T.TEXT
`!`9,`3,code=I.`9,I.`3,I.code
`!M={}
NS.PlannerPlan.Planner=M
`$M.`8(t)
`!line=t[TEXT]`1[^\n]*")or""
`!`8=line`1(.-) %(")`-line
`8=`8`1(.-):")`-`8
if#`8>40 `% `8=`8`1(.+) ")`:`8:sub(1,40)`1(.+) ")`-`8:sub(1,40)`(
`"`8
`(
`!FREE="ATCIHFRVL"
`!WORDS={"[Aa]fter","[Tt]hen","[Bb]efore","[Ll]ast","`,","[Oo]nce","[Uu]ntil"}
`$`D
f`-k=1,#WORDS do
`5text:find("%f[%a]".. WORDS[k].."%f[%A]")`% `"`G `(
`(
`"`?
`(
`!`$`M`,)
`!t=G.`&i]
`!text,`/,`E=t[TEXT],t[`.],`C`2]
`5`7t[T.X]`-`7`/[1]or(`E`#`E.flags`#`E.`0[AS]"))`% `"1 `(
f`-k=1,#`/ do
`5`7FREE:find(`/[k][1],1,`G)`% `"1 `(
`(
`5`D`% `"1 `(
`5i>`,`#G.`&i-1][TEXT]==text `% `"2 `(
`"t[T.KIND]==1`#3 `-0
`(
`$M.prepare(G,`O,was,`,,`=,order)
`!tasks,id,`+=G`As,G.`&`O]`2,`*`+
`5next(`+)~`H `%
`!c`B
f`-i=`,,was==G`#`= `-0 do
`5i<c `% `+[`&i]`2.."#".. `&i][IDX]]`H `(
`(
`5was`#was~=G `% `*`+={}`(
`(
`!`F=`?
`,,`==`O,`O
while `&`,-1]`:`&`,-1]`2==id do `,=`,-1 `(
while `&`=+1]`:`&`=+1]`2==id do `==`=+1 `(
f`-i=`,,`= do
order[i-`,+1]=`M`,)
f`-_,a`4`&i][`.])do `F=`F `-a[1]=="A"`-a[1]=="T"`(
`(
`"`,,`=,`F
`(
`$M.hard(G,t)
`!`/=t[`.]
f`-k=1,#`/ do
`!kind`'=`9(`/[k])
`5kind=="C"`:`7`3(kind`')`:`*`)[q]~=0 `%
`!m,`6=G.route.quests[q],G.`6
`!`J=m`#m[1]`-nil
`!how=`K%4>=2`#`I`#NS.State.read(`I.GetContentDifficultyQuestForPlayer,q)`-nil
`5type(how`N`%
how=`J and(`J-`6>=5`#4 `-`J-`6>=3`#3)`-0
`(
`!`E,sim=`C`2],t[T.SIM]`:math.floor(t[T.SIM])-1
`!flags=`E`#`E.flags or""
`5how>=3`#not(sim`#`6>=sim)`:`7`0D")`:not(how==3`#`0E"))`%
`!`>=`J`#`J-(`0E")`:4 `-2)`-`6+1
`5sim`#sim<`> `% `>=sim `(
`"`>>`6`#`> `-`6+1,q,m`#m[3]
`(
`(
`(
`(
`!`$key(t)
f`-_,a`4t[`.])do
`!k`'=`9(a)
`5k`#`7`3(k`')`% `"q `(
`(
`"t`2
`(
M.key=key
`!`$`;(G,i,c)
`5G.st[i]~="open"`-I.isPassed(i)`-I.blockedBy(i)`-I.isTravel(G,i)`% `"`? `(
`5i<c `% `"`G `(
`!t,`+=G.`&i],`*`+
`"next(`+)~`H`#`+[t`2.."#".. t[IDX]]==`G
`(
M.`;=`;
`!`$`<(t)
`5P.status(t)~="open"`% `"`? `(
f`-_,a`4t[`.])do
`!k`'=`9(a)
`5k`#`7`3(k`')and((k~="A"`:`K%4<2)or(`*`)[q]`-0)>0)`%
`"`?
`(
`(
`"`G
`(
M.`<=`<
`$M.nextBehind(pick)
`!G=L.at()
`!skip=`*catchup.skip or{}
`!c,`@,at`B,nil,nil
f`-_,e`4I.left)do
`5`7e.travel`#`<(e`A)`%
`!k=key(e`A)
`5k==pick `% `"e`A `(
`5`7skip[k]`% `@=`@ `-e`A `(
`(
`(
f`-i=1,#G`As do
`5`;(G,i,c)`%
`!k=key(G.`&i])
`5k==pick `% `"G.`&i],i `(
`5`7`@`#`7skip[k]`% `@,at=G.`&i],i `(
`(
`(
`"`@,at
`(
`$M.returns(G)
`!`),again=`*`),`?
f`-q,`> in next,`) do
`5type(`>`N`%
`)[q]`H
else`5`>>0 `%
`!c,m=`K,I.meta(q)
`5c%2==1 `-c%8>=4 `%
`)[q]`H
else`5G.`6>=`> `%
`)[q],again`H,`G
`!cu=`*catchup
`L=`L or{}
`L[q]=`G
L.tell("back",m`#m[3]`-q)
`(
`(
`(
`"again
`(
]==]
