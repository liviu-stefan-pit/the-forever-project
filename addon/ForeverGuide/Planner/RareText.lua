-- Generated from Rare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.plannerText = [==[
local 
function
return 
 in ipairs(
end
NS.char.
then
if not 
and 
NS.msg(
 commands.
quest
or 
tasks
,first,last=ready()
catchup
"):format(
skip
row
north,west,instance
postponed
out
P.recompute(true)
act({kind="
if 
level
.current()
number
=ready()
first
steps[t[STEP]]
cursor
true
and
not 
nil
table
State.read(
shown
can be done now
"later"
)do
="open"
.pick
change
false
type(
no longer needed",blocked
I.isPassed(i)
hidden(G,i,c)
steps
 the 
 ".. 
marks
satisfied
yards
,_,_
kind
 M.
last
NS.
 or
act(
open
State
`
`!NS=ForeverGuideNS
`9`]plannerText `)loadstring `)`C`]compiling `' `#`%
`!L,P,`b,Geo,T=`]Planner,`]Progress,`]`b,`]Geo,`]R`6e.T
`!I=P.inner
`!STEP,IDX,ACTIONS,TEXT=T.STEP,T.IDX,T.ACTIONS,T.TEXT
`!`,Of,`W,code=I.`,Of,I.`W,I.code
`!M={}
`]PlannerRare.Planner=M
`!`" ready()
`!G,`G,`>,`\,c`B,n,at=L.at()
`9I.at()~=G `' G=`D `%
`#G,G `)I.`@Index(),`G,`>,`\,c`B,n,at
`%
`!`" markOf(t)`#t[STEP].."#".. t[IDX]`%
`!`" `G()`#`]UI `)`]UI.`G `%
`!`" onCard(t)
`!`6={}
f`-_,m`$`G()`)L.trip()or{}`J
`9m.`a `' `6[#`6+1]=m.t `%
`%
`#`6[1]`)`6`^{t}
`%
`!`" indexOf(t)
`!G=L.at()
f`-i,`3`$G `)G.`.`^{}`J
`9`3==t `' `#i `%
`%
`%
`!`" `,Name(q,e)
`!m=e `)e.`,s[q]`-I.meta(q)
`#m `)m[3]or("`,`Uq)
`%
`!`" `_`M,fn,...)
L.moving,L`L=`A,`D
fn(...)
L.update()
L.moving=`D
`9`M `'
`M.at=`FGetTime)`-0
L.`M=`M
`%
`%
`!`" npc()
`!id=`FUnitGUID,"npc")`-`FUnitGUID,"`,npc")
`9`Oid)~="string"`' `#`D `%
`!`Z,`<=id:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
`#`< `B(`Z=="GameObject"`B"o"or"n").. `< `-`D
`%
`"`[count()
`!G=L.at()
`#G `B#G.`. `-0
`%
`"`[`3(i)
`!G,c,_,`>,`\,c`B,n`=
`!t=G `)G.`.[i]
`(t `' `#`D `%
`9t==(L`;)`' `#t,"now"`%
`!st=G.st[i]
`9st~`K`' `#t,st `%
`9`Q`' `#t,"passed"`%
`!`:=I.deferred(i)
`9`: `' `#t,`I,`: `%
`!q=I.blockedBy(i)
`9q `' `#t,"blocked",q `%
`9i<c `-I.aside(i)`' `#t,"`2ped"`%
`9i>=`> `)i<=`\ `'
f`-k=1,n do
`9c`B[k]==i `' `#t,"can"`%
`%
`%
`#t,"`a"
`%
`"`[`3s(from,to,`6)
f`-i=from,to do
`!k=(i-from)*3
`6[k+1],`6[k+2],`6[k+3]=M.`3(i)
`%
`#`6
`%
`!`" `R
`#G.train[i]~=`D `)G.st[i]~="done"`)G.`.[i]~=(L`;)`B(i<c `-`Q)
`%
`"`[listCount()
`!G,c`=
`(G `' `#M.count()`%
`!n=0
f`-i=1,#G.`. do
`(`R`' n=n+1 `%
`%
`#n
`%
`"`[listRows(from,to,`6)
`!G,c`=
`(G `' `#M.`3s(from,to,`6)`%
`!k,i,n=0,0,#G.`.
while k<to `)i<n do
i=i+1
`(`R`'
k=k+1
`9k>=from `'
`!j=(k-from)*3
`6[j+1],`6[j+2],`6[j+3]=M.`3(i)
`%
`%
`%
`#`6
`%
`"`[listPlace(i)
`!G,c`=
`(G `-`Ci `' `#i `%
`!k=0
f`-j=1,math.min(i,#G.`.`J
`(hidden(G,j,c)`' k=k+1 `%
`%
`#k
`%
`!`" groups()
`!`6,by={},{}
`!G,c`=
`!`4=`b.position()
`!back=`&`0.back`^{}
`!`" add(t,`a,e)
`!k=L.key(t)
`!`3=by[k]
`(`3 `'
`3={key=k,`S=0,at=#`6+1}
by[k]=`3
`%
`3.`S=`3.`S+1
`9`a `)`C`3.task `'
`3.task=t
`3.name=`Ok)=="`<"`)`,Name(k,e)`-L.name(t)
`3.guide=e `)e.title `-`D
`3.ab`Boned=`&ab`Boned[k]==`A
`3.back=back[k]==`A
`3.`X=Geo.distance(`4,t[T.MAP],t[T.X],t[T.Y])
`6[#`6+1]=`3
`%
`%
f`-_,e`$I.left`J
`!t=e.task
`(e.travel `)P.status(t)=`K`B(`&`5[L.key(t)]`-0)==0 `' add(t,L.leftOpen(t),e)`%
`%
`!`2ped=`&`2ped
f`-i,t`$G `)G.`.`^{}`J
if(i<c `-`2ped[markOf(t)])`)G.st[i]=`K`)`C`Q`)`CI.deferred(i)
`)`CI.isTravel(G,i)`)t~=P`;`'
add(t,L.isBehind(G,i,c))
`%
`%
f`-_,`3`$`6`J
`3.minutes=`3.`X `)math.ceil(`3.`X/420+`3.`S)`-`D
`%
`#`6
`%
`"`[behind(max)
`!all,`6=groups(),{}
f`-k=#all,math.max(1,#all-(max `-3)+1),-1 do `6[#`6+1]=all[k]`%
`#`6,#all
`%
`"`[`0()
`!cu=`&`0
`(cu.on `' `#`D `%
`!`6={}
f`-_,`3`$groups()`J
`9`3.key==cu`L `'
`E.insert(`6,1,`3)
else`9not(cu.`2 `)cu.`2[`3.key])`'
`6[#`6+1]=`3
`%
`%
`#`6
`%
`"`[`5()
`!`6={}
f`-q,`: in pairs(`&`5`J
`9`:>0 `'
`!name=`,Name(q)
f`-_,e`$I.left`J
`9e.`,s[q]`' name=`,Name(q,e)`%
`%
`6[#`6+1]={`,=q,name=name,`:=`:}
`%
`%
`E.sort(`6,`"(a,b)`#a.`:<b.`:`^(a.`:==b.`: `)a.`,<b.`,)`%)
`#`6
`%
`"`[talk()
`!G`Y`/
`!who=npc()
`(G `-`Cwho `' `#`D `%
`!`6={npc=who,accept={},turnin={},later={},other={}}
`!here=(G.r`6e.npcs`^""):match("`Uwho .."([at][at%d]*) ")or""
f`-`Z,id in here:gmatch("([at])(%d+)"`J
`!q=to`<(id)
`(`W(`Z:upper(),q)`'
`!to=`I
f`-i=`>,`\ do
f`-_,a`$G.`.[i][ACTIONS]`J
`9a[1]==`Z:upper()`)a[2]==q `)G.st[i]=`K`' to=`Z=="a"`B"accept"or"turnin"`%
`%
`%
`!k=G.slot[q]
`9k `)G.info[k]%1048576>0 `' `E.insert(`6[to],`,Name(q))`%
`%
`%
`!list=C_GossipInfo `)`FC_GossipInfo.GetAvailableQuests)
f`-_,o`$`Olist)=="`E"`)list`^{}`J
`9`]isSecret(o)`-`Oo)~="`E"`' break `%
`!q,title=o.`,ID,o.title
`(`]isSecret(q)`)`C`]isSecret(title)`)`Oq)=="`<"`)`CG.r`6e.`,s[q]`'
`E.insert(`6.other,`Otitle)=="string"`)title`^("`,`Uq))
`%
`%
`#`6
`%
`!`" catchUp(k)
`!cu=`&`0
`8`0"},`"()
cu.on,cu`L=`A,k
`9cu.`2 `)k `' cu.`2[k]=`D `%
`%)
`%
`"`[go(x)
`!G,c,`G`/
`(G `' `#`N `%
`9`Ox)=="`<"`'
`!q=x
if(`&`5[q]`-0)>0 `' `&`5[q]=0 `%
`7
G,c,`G`/
f`-i,t`$G.`.`J
f`-_,a`$t[ACTIONS]`J
`!k,id,objective=`,Of(a)
`9k `)id==q `)`C`W(k,id,objective)`)G.st[i]=`K`)`CI.blockedBy(i)`' `#M.go(t)`%
`%
`%
catchUp(q)
`#`A
`%
`9x.key `'
catchUp(x.key)
`#`A
`%
`9P.status(x)~`K`' `#`N `%
`!i=indexOf(x)
f`-_,a`$x[ACTIONS]`J
`!k,q=`,Of(a)
`9k `B(`&`5[q]`-0)>0 `' `&`5[q]=0 `%
`%
`(i `-L.isBehind(G,i,c)`-i<c `'
catchUp(L.key(x))
else`9`G `)i>=`> `)i<=`\ `'
`&`0.on=`D
`_`D,`"()
`&`2ped[markOf(x)]=`D
`7
L`L=i
`%)
else
`!before=`&`@
`&`0.on=`D
`8go",`@=before},P.jump,i)
`%
`#`A
`%
`"`[nearest()
`_`D,`"()L.near=`A `%)
L.near=`D
`%
`"`[`2()
`!G,_,next`Y`Y,at`=
`!t,held=L`;
`!cu,before=`&`0,`&`@
`(G `-held `'
`#`N
else`9cu.on `)t `)`Cat `'
`!k=L.key(t)
`8`2`,",key=k},`"()
cu.`2=cu.`2`^{}
cu.`2[k],cu`L=`A,`D
`%)
else`9`&reaccept `'
`_`D,P.`2)
else`9t `)next `'
`!`V=onCard(t)
f`-k=1,#`V do `V[k]=markOf(`V[k])`%
`8`2",`V=`V,`@=before,travel=I.isTravel(G,indexOf(t))},`"()
f`-_,mark`$`V`J `&`2ped[mark]=`A `%
`7
`%)
else`(P.finished()`)`CP.isWaiting()`'
`8`2",`@=before},P.jump,#G.`.+1)
else
`#`N
`%
`#`A
`%
`"`[stop()
`!cu=`&`0
`_`D,`"()cu.on,cu`L,cu.`2=`D,`D,`D `%)
`%
`!`" record(t)
`!o=`&ticks[t[STEP]]
`#`Oo)=="`E"`)o[t[IDX]]`-`D
`%
`"`[tick(t,done)
`!now=L`;
`!`.,old=t `B{t}`-now `)onCard(now),{}
`(`. `' `#`N `%
f`-k,x`$`.`J old[k]=record(x)`-`N `%
`8tick",`.=`.,old=old,`@=`&`@},`"()
f`-_,x`$`.`J P.tick(x,done~=`N)`%
`%)
`#`A
`%
`"`[undo()
`!c=L.`M
`(c `' `#`N `%
L.`M=`D
`_`D,`"()
`!cu=`&`0
`9c.`Z=="`0"`'
cu.on,cu`L=`D,`D
else`9c.`Z=="`2`,"`'
cu.on=`A
`9cu.`2 `' cu.`2[c.key]=`D `%
else`9c.`. `'
f`-_,t`$c.`.`J
P.undo(t,c.`@,c.`Z=="auto"`)`Crecord(t))
`%
f`-k,t`$c.old `)c.`.`^{}`J
`9c.old[k]`'
`!`S=`&ticks
`?=`O`?)=="`E"`)`?or{}
`?[t[IDX]]=c.old[k]
`7
`%
`%
else
f`-_,mark`$c.`V`^{}`J `&`2ped[mark]=`D `%
P.back(c.`@)
`%
L`L=c.`. `)c.`.[1]`)indexOf(c.`.[1])`-`D
`%)
`#`A
`%
`!`" far(`3)
return(`3.`X `B(", %d yd`1`3.`X)or"")..(`3.minutes `B(", ab`6 %d min`1`3.minutes)or"")
`%
`!`" say(always)
`9`G()`)always~=`A `' `#`%
`!t,held,why=L`;
`(t `'
`9P.loading()`' `#`*"loading`Tnext guide.")`%
`#`*P.finished()`B"the r`6e here is finished."or"everything left here needs a `, you `2ped. /fg `2 goes on with`Tnext guide.")
`%
`*(held `B"done: "`-why=="`0"`B"catching up: "or"").. t[TEXT])
`!_`Y`Y,_,n`=
`9why~="`0"`)n>1 `' `*" `Un .." stops of this step `H; this one starts`Tshortest walk.")`%
`%
`!`" why()
`!G`Y`/
`!_`Y`Y`Y,order=L.at()
`!`4=`b.position()
f`-i=`>,G `)`\ `-0 do
`!t,st,x=M.`3(i)
`!`X=Geo.distance(`4,t[T.MAP],t[T.X],t[T.Y])
`!how=order[i-`>+1]
`*("  %d. %s%s, %s, %s: %s`1t[IDX],
({now="`G now",can="`H",na="`Cneeded",passed="`P="needs a `, `>",`a="waits its turn"})[st]`-st,
st==`I`B" (`:`Ux ..")"`-st=="blocked"`B" (".. `,Name(x)..")"or"",
how==0 `B"in`Twalk"`-how==2 `B"after`Tone before"or"keeps its place",
`X `B("%d yd`1`X)or"distance unknown",L.name(t)))
`%
`!cur=select(10,L.at())
`9cur `'
`!`6={}
f`-k,p`${cur,unpack(cur.seq)}`J
`!names={}
f`-_,i`$p`J names[#names+1]=G.`.[i][IDX]`%
`6[k]=`E.concat(names,"+")
`%
`*("  The shortest walk: %s, %d yd from`T`> place to where it goes on.`1`E.concat(`6," > "),cur.rest))
`%
`9L`L `' `*"  You picked a task `-asked f`-the nearest: until it is done`Torder is free.")`%
`%
`!comm`Bs={}
`"`+next()
M.nearest()
say(`A)
`%
`"`+why()
say(`A)
why()
`%
`"`+behind(rest)
`!`3s,all=M.behind(to`<(rest)`-10)
`9all==0 `' `*"nothing is behind you.")`%
f`-k,`3`$`3s`J
`*("  %d. %s%s: %d %s%s%s`1k,`3.name,`3.ab`Boned `B" (ab`Boned)"`-`3.back `B" (fits you now)"or"",
`3.`S,`3.`S==1 `B"step"or"`S",far(`3),`3.guide `B",`U`3.guide`^""))
`%
if#`3s>0 `' `*"/fg go <`<> catches up, starting there.")`%
f`-_,p`$M.`5()`J `*("  later: %s, needs `: %d`1p.name,p.`:))`%
`%
`"`+go(rest)
`!`3=M.behind(10)[to`<(rest)`-1]
`(`3 `' `#`*"/fg behind shows what you `2ped, /fg go <`<> goes there.")`%
M.go(`3)
say()
`%
`"`+stop()
M.stop()
say()
`%
`"`+list()
`!G`Y`/
f`-i=`>,G `)`\ `-0 do
`!t,st,x=M.`3(i)
`*("  %s%s: %s`1({can="`H",na="`Cneeded",passed="`P="needs a `, `>",`a="to do"})[st]`-st,
st==`I`B" (`:`Ux ..")"or"",t[TEXT]:match("^[^\n]*")))
`%
`%
`"`+here()
`!talk=M.talk()
`(talk `' `#`*"talk to somebody `>.")`%
`!any=`N
f`-_,k`${"turnin","accept",`I,"other"}`J
if#talk[k]>0 `'
any=`A
`*({turnin="turn in",accept="accept",later=`I,other="`Con`Tr`6e"})[k]..":`U`E.concat(talk[k],", "))
`%
`%
`(any `' `*"nothing to do here.")`%
`%
`"`+done()
M.tick()
say()
`%
`"`+`2()
M.`2()
say()
`%
`"`+undo()
`(M.undo()`' `*"nothing to undo.")`%
say()
`%
`"`[comm`B(name,rest)comm`Bs[name](rest)`%
]==]
