-- Generated from Plan.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.planText = [==[
local 
return 
 and 
function 
tasks[
then
,q,objective
postponed
end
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
other
.task
=I.cursorIndex()
G.route.steps[t
false
head
people
=nil
C_PlayerInfo
base
code(q)
cu.back
placeOf(G,i,
true
)~="number"
shown
 do
","[
`
`!NS=ForeverGuideNS
`5NS.planText`#loadstring`#`7NS.compiling `& `"`)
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
if#`8>40 `& `8=`8`1(.+) ")`:`8:sub(1,40)`1(.+) ")`-`8:sub(1,40)`)
`"`8
`)
`!FREE="ATCIHFRVL"
`!WORDS={"[Aa]fter`PTt]hen`PBb]efore`PLl]ast","`,`POo]nce`PUu]ntil"}
`!`$`K`,)
`!t=G.`%i]
`!text,`/,`D=t[TEXT],t[`.],`B`2]
`5`7t[T.X]`-`7`/[1]or(`D`#`D.flags`#`D.`0[AS]"))`& `"1 `)
f`-k=1,#`/`O
`5`7FREE:find(`/[k][1],1,`L)`& `"1 `)
`)
f`-k=1,#WORDS`O
`5text:find("%f[%a]".. WORDS[k].."%f[%A]")`& `"1 `)
`)
`"i>`,`#G.`%i-1][TEXT]==text`#2 `-0
`)
`$M.prepare(G,`N,was,`,,`=,order)
`!tasks,id,`+=G`@s,G.`%`N]`2,`*`+
`5next(`+)~`F `&
`!c`A
f`-i=`,,was==G`#`= `-0`O
`5i<c `& `+[`%i]`2.."#".. `%i][IDX]]`F `)
`)
`5was`#was~=G `& `*`+={}`)
`)
`!`E=`C
`,,`==`N,`N
while `%`,-1]`:`%`,-1]`2==id`O `,=`,-1 `)
while `%`=+1]`:`%`=+1]`2==id`O `==`=+1 `)
f`-i=`,,`=`O
order[i-`,+1]=`K`,)
f`-_,a`4`%i][`.])do `E=`E `-a[1]=="A"`-a[1]=="T"`)
`)
`"`,,`=,`E
`)
`$M.hard(G,t)
`!`/=t[`.]
f`-k=1,#`/`O
`!kind`'=`9(`/[k])
`5kind=="C"`:`7`3(kind`')`:`*`([q]~=0 `&
`!m,`6=G.route.quests[q],G.`6
`!`H=m`#m[1]`-nil
`!how=`I%4>=2`#`G`#NS.State.read(`G.GetContentDifficultyQuestForPlayer,q)`-nil
`5type(how`M`&
how=`H and(`H-`6>=5`#4 `-`H-`6>=3`#3)`-0
`)
`!`D,sim=`B`2],t[T.SIM]`:math.floor(t[T.SIM])-1
`!flags=`D`#`D.flags or""
`5how>=3`#not(sim`#`6>=sim)`:`7`0D")`:not(how==3`#`0E"))`&
`!`>=`H`#`H-(`0E")`:4 `-2)`-`6+1
`5sim`#sim<`> `& `>=sim `)
`"`>>`6`#`> `-`6+1,q,m`#m[3]
`)
`)
`)
`)
`!`$key(t)
f`-_,a`4t[`.])do
`!k`'=`9(a)
`5k`#`7`3(k`')`& `"q `)
`)
`"t`2
`)
M.key=key
`!`$`;(G,i,c)
`5G.st[i]~="open"`-I.isPassed(i)`-I.blockedBy(i)`-I.isTravel(G,i)`& `"`C `)
`5i<c `& `"`L `)
`!t,`+=G.`%i],`*`+
`"next(`+)~`F`#`+[t`2.."#".. t[IDX]]==`L
`)
M.`;=`;
`!`$`<(t)
`5P.status(t)~="open"`& `"`C `)
f`-_,a`4t[`.])do
`!k`'=`9(a)
`5k`#`7`3(k`')and((k~="A"`:`I%4<2)or(`*`([q]`-0)>0)`&
`"`C
`)
`)
`"`L
`)
M.`<=`<
`$M.nextBehind(pick)
`!G=L.at()
`!skip=`*catchup.skip or{}
`!c,`?,at`A,nil,nil
f`-_,e`4I.left)do
`5`7e.travel`#`<(e`@)`&
`!k=key(e`@)
`5k==pick `& `"e`@ `)
`5`7skip[k]`& `?=`? `-e`@ `)
`)
`)
f`-i=1,#G`@s`O
`5`;(G,i,c)`&
`!k=key(G.`%i])
`5k==pick `& `"G.`%i],i `)
`5`7`?`#`7skip[k]`& `?,at=G.`%i],i `)
`)
`)
`"`?,at
`)
`$M.returns(G)
`!`(,again=`*`(,`C
f`-q,`> in next,`(`O
`5type(`>`M`&
`([q]`F
else`5`>>0 `&
`!c,m=`I,I.meta(q)
`5c%2==1 `-c%8>=4 `&
`([q]`F
else`5G.`6>=`> `&
`([q],again`F,`L
`!cu=`*catchup
`J=`J or{}
`J[q]=`L
L.tell("back",m`#m[3]`-q)
`)
`)
`)
`"again
`)
]==]
