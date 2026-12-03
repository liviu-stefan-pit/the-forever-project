-- Generated from Rare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.plannerText = [==[
local 
function
return 
 in ipairs(
NS.char.
end
 then
and 
if not 
NS.msg(
 commands.
quest
,first,last=ready()
or 
catchup
tasks
"):format(
skip
north,west,instance
row.
postponed
P.recompute(true)
act({kind="
if 
level
out
then
number
first
steps[t[STEP]]
cursor
true
and
.current()
not 
nil
table
name
State.read(
shown
can be done now
"later"
="open"
or{})do
row
.pick
change
false
type(
no longer needed",blocked
steps
 the 
 ".. 
marks
satisfied
yards
ready()
ACTIONS
NS.isSecret(
before
behind
kind=="
,_,_
)do
cu.
last
act(
open
NS.
State
`
`!NS=ForeverGuideNS
`8`fplannerText `(loadstring `(`C`fcompiling`' `#`&
`!L,P,`g,Geo,T=`fPlanner,`fProgress,`f`g,`fGeo,`fR`:e.T
`!I=P.inner
`!STEP,IDX,`Z,TEXT=T.STEP,T.IDX,T.`Z,T.TEXT
`!`,Of,`W,code=I.`,Of,I.`W,I.code
`!M={}
`fPlannerRare.Planner=M
`!`" `Y
`!G,`H,`=,`c,c`A,n,at=L.at()
`8I.at()~=G`' G=`D `&
`#G,G `(I.`?Index(),`H,`=,`c,c`A,n,at
`&
`!`" markOf(t)`#t[STEP].."#".. t[IDX]`&
`!`" `H()`#`fUI `(`fUI.`H `&
`!`" onCard(t)
`!`:={}
f`._,m`$`H()`(L.trip()`L
`8m.`e`' `:[#`:+1]=m.t `&
`&
`#`:[1]`(`: or{t}
`&
`!`" indexOf(t)
`!G=L.at()
f`.i,`M`$G `(G.`0 `L
`8`M==t`' `#i `&
`&
`&
`!`" `,Name(q,e)
`!m=e `(e.`,s[q]`.I.meta(q)
`#m `(m[3]or("`,`Uq)
`&
`!`" `d`O,fn,...)
L.moving,L`N=`@,`D
fn(...)
L.update()
L.moving=`D
`8`O`'
`O.at=`GGetTime)`.0
L.`O=`O
`&
`&
`!`" npc()
`!id=`GUnitGUID,"npc")`.`GUnitGUID,"`,npc")
`8`Qid)~="string"`; `#`D `&
`!kind,`<=id:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
`#`< `A(`^GameObject"`A"o"or"n").. `< `.`D
`&
`" M.count()
`!G=L.at()
`#G `A#G.`0 `.0
`&
`" M.`M(i)
`!G,c,_,`=,`c,c`A,n=`Y
`!t=G `(G.`0[i]
`)t`' `#`D `&
`8t==(L`B)`; `#t,"now"`&
`!st=G.st[i]
`8st~`K`; `#t,st `&
`8I.isPassed(i)`; `#t,"passed"`&
`!`9=I.deferred(i)
`8`9`' `#t,`J,`9 `&
`!q=I.blockedBy(i)
`8q`' `#t,"blocked",q `&
`8i<c `.I.aside(i)`; `#t,"`2ped"`&
`8i>=`= `(i<=`c`'
f`.k=1,n do
`8c`A[k]==i`' `#t,"can"`&
`&
`&
`#t,"`e"
`&
`" M.`Ms(from,to,`:)
f`.i=from,to do
`!k=(i-from)*3
`:[k+1],`:[k+2],`:[k+3]=M.`M(i)
`&
`#`:
`&
`!`" groups()
`!`:,by={},{}
`!G,c=`Y
`!`3=`g.position()
`!back=`%`/.back or{}
`!`" add(t,`e,e)
`!k=L.key(t)
`!`M=by[k]
`)`M`'
`M={key=k,`S=0,at=#`:+1}
by[k]=`M
`&
`4`S=`4`S+1
`8`e `(`C`4task`'
`4task=t
`4`F=`Qk)=="`<"`(`,Name(k,e)`.L.`F(t)
`4guide=e `(e.title `.`D
`4ab`Aoned=`%ab`Aoned[k]==`@
`4back=back[k]==`@
`4`X=Geo.distance(`3,t[T.MAP],t[T.X],t[T.Y])
`:[#`:+1]=`M
`&
`&
f`._,e`$I.left`a
`!t=e.task
`)e.travel `(P.status(t)=`K`A(`%`5[L.key(t)]`.0)==0`' add(t,L.leftOpen(t),e)`&
`&
`!`2ped=`%`2ped
f`.i,t`$G `(G.`0 `L
if(i<c `.`2ped[markOf(t)])`(G.st[i]=`K`(`CI.isPassed(i)`(`CI.deferred(i)
`(`CI.isTravel(G,i)`(t~=P`B`;
add(t,L.isBehind(G,i,c))
`&
`&
f`._,`M`$`:`a
`4minutes=`4`X `(math.ceil(`4`X/420+`4`S)`.`D
`&
`#`:
`&
`" M.`](max)
`!all,`:=groups(),{}
f`.k=#all,math.max(1,#all-(max `.3)+1),-1 do `:[#`:+1]=all[k]`&
`#`:,#all
`&
`" M.`/()
`!cu=`%`/
`)`bon`' `#`D `&
`!`:={}
f`._,`M`$groups()`a
`8`4key==cu`N`'
`E.insert(`:,1,`M)
else`8not(`b`2 `(`b`2[`4key])`;
`:[#`:+1]=`M
`&
`&
`#`:
`&
`" M.`5()
`!`:={}
f`.q,`9 in pairs(`%`5`a
`8`9>0`'
`!`F=`,Name(q)
f`._,e`$I.left`a
`8e.`,s[q]`; `F=`,Name(q,e)`&
`&
`:[#`:+1]={`,=q,`F=`F,`9=`9}
`&
`&
`E.sort(`:,`"(a,b)`#a.`9<b.`9 or(a.`9==b.`9 `(a.`,<b.`,)`&)
`#`:
`&
`" M.talk()
`!G`_`-
`!who=npc()
`)G `.`Cwho`' `#`D `&
`!`:={npc=who,accept={},turnin={},later={},other={}}
`!here=(G.r`:e.npcs or""):match("`Uwho .."([at][at%d]*) ")or""
f`.kind,id in here:gmatch("([at])(%d+)"`a
`!q=to`<(id)
`)`W(kind:upper(),q)`;
`!to=`J
f`.i=`=,`c do
f`._,a`$G.`0[i][`Z]`a
`8a[1]==kind:upper()`(a[2]==q `(G.st[i]=`K`; to=`^a"`A"accept"or"turnin"`&
`&
`&
`!k=G.slot[q]
`8k `(G.info[k]%1048576>0`' `E.insert(`:[to],`,Name(q))`&
`&
`&
`!list=C_GossipInfo `(`GC_GossipInfo.GetAvailableQuests)
f`._,o`$`Qlist)=="`E"`(list `L
`8`[o)`.`Qo)~="`E"`; break `&
`!q,title=o.`,ID,o.title
`)`[q)`(`C`[title)`(`Qq)=="`<"`(`CG.r`:e.`,s[q]`;
`E.insert(`:.other,`Qtitle)=="string"`(title or("`,`Uq))
`&
`&
`#`:
`&
`!`" catchUp(k)
`!cu=`%`/
`7`/"},`"()
`bon,cu`N=`@,k
`8`b`2 `(k`' `b`2[k]=`D `&
`&)
`&
`" M.go(x)
`!G,c,`H`-
`)G`' `#`P `&
`8`Qx)=="`<"`;
`!q=x
if(`%`5[q]`.0)>0`' `%`5[q]=0 `&
`6
G,c,`H`-
f`.i,t`$G.`0`a
f`._,a`$t[`Z]`a
`!k,id,objective=`,Of(a)
`8k `(id==q `(`C`W(k,id,objective)`(G.st[i]=`K`(`CI.blockedBy(i)`; `#M.go(t)`&
`&
`&
catchUp(q)
`#`@
`&
`8x.key`'
catchUp(x.key)
`#`@
`&
`8P.status(x)~`K`; `#`P `&
`!i=indexOf(x)
f`._,a`$x[`Z]`a
`!k,q=`,Of(a)
`8k `A(`%`5[q]`.0)>0`' `%`5[q]=0 `&
`&
`)i `.L.isBehind(G,i,c)`.i<c`'
catchUp(L.key(x))
else`8`H `(i>=`= `(i<=`c`'
`%`/.on=`D
`d`D,`"()
`%`2ped[markOf(x)]=`D
`6
L`N=i
`&)
else
`!`\=`%`?
`%`/.on=`D
`7go",`?=`\},P.jump,i)
`&
`#`@
`&
`" M.nearest()
`d`D,`"()L.near=`@ `&)
L.near=`D
`&
`" M.`2()
`!G,_,next`_`_,at=`Y
`!t,held=L`B
`!cu,`\=`%`/,`%`?
`)G `.held`'
`#`P
else`8`bon `(t `(`Cat`'
`!k=L.key(t)
`7`2`,",key=k},`"()
`b`2=`b`2 or{}
`b`2[k],cu`N=`@,`D
`&)
else`8`%reaccept`'
`d`D,P.`2)
else`8t `(next`'
`!`V=onCard(t)
f`.k=1,#`V do `V[k]=markOf(`V[k])`&
`7`2",`V=`V,`?=`\,travel=I.isTravel(G,indexOf(t))},`"()
f`._,mark`$`V`a `%`2ped[mark]=`@ `&
`6
`&)
else`)P.finished()`(`CP.isWaiting()`;
`7`2",`?=`\},P.jump,#G.`0+1)
else
`#`P
`&
`#`@
`&
`" M.stop()
`!cu=`%`/
`d`D,`"()`bon,cu`N,`b`2=`D,`D,`D `&)
`&
`!`" record(t)
`!o=`%ticks[t[STEP]]
`#`Qo)=="`E"`(o[t[IDX]]`.`D
`&
`" M.tick(t,done)
`!now=L`B
`!`0,old=t `A{t}`.now `(onCard(now),{}
`)`0`' `#`P `&
f`.k,x`$`0`a old[k]=record(x)`.`P `&
`7tick",`0=`0,old=old,`?=`%`?},`"()
f`._,x`$`0`a P.tick(x,done~=`P)`&
`&)
`#`@
`&
`" M.undo()
`!c=L.`O
`)c`' `#`P `&
L.`O=`D
`d`D,`"()
`!cu=`%`/
`8c.`^`/"`;
`bon,cu`N=`D,`D
else`8c.`^`2`,"`;
`bon=`@
`8`b`2`' `b`2[c.key]=`D `&
else`8c.`0`'
f`._,t`$c.`0`a
P.undo(t,c.`?,c.`^auto"`(`Crecord(t))
`&
f`.k,t`$c.old `(c.`0 `L
`8c.old[k]`;
`!`S=`%ticks
`>=`Q`>)=="`E"`(`>or{}
`>[t[IDX]]=c.old[k]
`6
`&
`&
else
f`._,mark`$c.`V `L `%`2ped[mark]=`D `&
P.back(c.`?)
`&
L`N=c.`0 `(c.`0[1]`(indexOf(c.`0[1])`.`D
`&)
`#`@
`&
`!`" far(`M)
return(`4`X `A(", %d yd`1`4`X)or"")..(`4minutes `A(", ab`: %d min`1`4minutes)or"")
`&
`!`" say(always)
`8`H()`(always~=`@`' `#`&
`!t,held,why=L`B
`)t`'
`8P.loading()`; `#`*"loading`Tnext guide.")`&
`#`*P.finished()`A"the r`:e here is finished."or"everything left here needs a `, you `2ped. /fg `2 goes on with`Tnext guide.")
`&
`*(held `A"done: "`.why=="`/"`A"catching up: "or"").. t[TEXT])
`!_`_`_,_,n=`Y
`8why~="`/"`(n>1`' `*" `Un .." stops of this step `I; this one starts`Tshortest walk.")`&
`&
`!`" why()
`!G`_`-
`!_`_`_`_,order=L.at()
`!`3=`g.position()
f`.i=`=,G `(`c `.0 do
`!t,st,x=M.`M(i)
`!`X=Geo.distance(`3,t[T.MAP],t[T.X],t[T.Y])
`!how=order[i-`=+1]
`*("  %d. %s%s, %s, %s: %s`1t[IDX],
({now="`H now",can="`I",na="`Cneeded",passed="`R="needs a `, `=",`e="waits its turn"})[st]`.st,
st==`J`A" (`9`Ux ..")"`.st=="blocked"`A" (".. `,Name(x)..")"or"",
how==0 `A"in`Twalk"`.how==2 `A"after`Tone `\"or"keeps its place",
`X `A("%d yd`1`X)or"distance unknown",L.`F(t)))
`&
`!cur=select(10,L.at())
`8cur`'
`!`:={}
f`.k,p`${cur,unpack(cur.seq)}`a
`!`Fs={}
f`._,i`$p`a `Fs[#`Fs+1]=G.`0[i][IDX]`&
`:[k]=`E.concat(`Fs,"+")
`&
`*("  The shortest walk: %s, %d yd from`T`= place to where it goes on.`1`E.concat(`:," > "),cur.rest))
`&
`8L`N`' `*"  You picked a task `.asked f`.the nearest: until it is done`Torder is free.")`&
`&
`!comm`As={}
`"`+next()
M.nearest()
say(`@)
`&
`"`+why()
say(`@)
why()
`&
`"`+`](rest)
`!`Ms,all=M.`](to`<(rest)`.10)
`8all==0`' `*"nothing is `] you.")`&
f`.k,`M`$`Ms`a
`*("  %d. %s%s: %d %s%s%s`1k,`4`F,`4ab`Aoned `A" (ab`Aoned)"`.`4back `A" (fits you now)"or"",
`4`S,`4`S==1 `A"step"or"`S",far(`M),`4guide `A",`U`4guide or""))
`&
if#`Ms>0`' `*"/fg go <`<> catches up, starting there.")`&
f`._,p`$M.`5()`a `*("  later: %s, needs `9 %d`1p.`F,p.`9))`&
`&
`"`+go(rest)
`!`M=M.`](10)[to`<(rest)`.1]
`)`M`' `#`*"/fg `] shows what you `2ped, /fg go <`<> goes there.")`&
M.go(`M)
say()
`&
`"`+stop()
M.stop()
say()
`&
`"`+list()
`!G`_`-
f`.i=`=,G `(`c `.0 do
`!t,st,x=M.`M(i)
`*("  %s%s: %s`1({can="`I",na="`Cneeded",passed="`R="needs a `, `=",`e="to do"})[st]`.st,
st==`J`A" (`9`Ux ..")"or"",t[TEXT]:match("^[^\n]*")))
`&
`&
`"`+here()
`!talk=M.talk()
`)talk`' `#`*"talk to somebody `=.")`&
`!any=`P
f`._,k`${"turnin","accept",`J,"other"}`a
if#talk[k]>0`'
any=`@
`*({turnin="turn in",accept="accept",later=`J,other="`Con`Tr`:e"})[k]..":`U`E.concat(talk[k],", "))
`&
`&
`)any`' `*"nothing to do here.")`&
`&
`"`+done()
M.tick()
say()
`&
`"`+`2()
M.`2()
say()
`&
`"`+undo()
`)M.undo()`; `*"nothing to undo.")`&
say()
`&
`" M.comm`A(`F,rest)comm`As[`F](rest)`&
]==]
