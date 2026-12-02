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
skip
north,west,instance
row.
postponed
"):format(
P.recompute(true)
act({kind="
tasks
level
if 
then
out[#out+1]=
number
first
steps[t[STEP]]
cursor
true
and
.current()
not 
out
nil
State.read(
shown
can be done now
"later"
="open"
or{})do
row
change
false
table
type(
no longer needed",blocked
cu.on,cu.pick
steps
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
name
nearest
,_,_
)do
last
cu.
act(
open
NS.
State
 or
=="
`
`!NS=ForeverGuideNS
`9`gplannerText `(loadstring `(`C`gcompiling`' `#`&
`!L,P,`h,Geo,T=`gPlanner,`gProgress,`g`h,`gGeo,`gR`De.T
`!I=P.inner
`!STEP,IDX,`Y,TEXT=T.STEP,T.IDX,T.`Y,T.TEXT
`!`,Of,`V,code=I.`,Of,I.`V,I.code
`!M={}
`gPlannerRare.Planner=M
`!`" `X
`!G,`G,`=,`c,c`A,n,at=L.at()
`9I.at()~=G`' G=`E `&
`#G,G `(I.`?Index(),`G,`=,`c,c`A,n,at
`&
`!`" markOf(t)`#t[STEP].."#".. t[IDX]`&
`!`" `G()`#`gUI `(`gUI.`G `&
`!`" onCard(t)
`!`D={}
f`._,m`$`G()`(L.trip()`K
`9m.`f`' `;m.t `&
`&
`#`D[1]`(`D`i{t}
`&
`!`" indexOf(t)
`!G=L.at()
f`.i,`L`$G `(G.`7 `K
`9`L==t`' `#i `&
`&
`&
`!`" `,Name(q,e)
`!m=e `(e.`,s[q]`.I.meta(q)
`#m `(m[3]or("`,`Tq)
`&
`!`" `e`M,fn,...)
L.moving,L.pick=`@,`E
fn(...)
L.update()
L.moving=`E
`9`M`'
`M.at=`FGetTime)`.0
L.`M=`M
`&
`&
`!`" npc()
`!id=`FUnitGUID,"npc")`.`FUnitGUID,"`,npc")
`9`Pid)~="string"`: `#`E `&
`!kind,`<=id:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
`#`< `A(`]GameObject"`A"o"or"n").. `< `.`E
`&
`" M.count()
`!G=L.at()
`#G `A#G.`7 `.0
`&
`" M.`L(i)
`!G,c,_,`=,`c,c`A,n=`X
`!t=G `(G.`7[i]
`)t`' `#`E `&
`9t==(L`B)`: `#t,"now"`&
`!st=G.st[i]
`9st~`J`: `#t,st `&
`9I.isPassed(i)`: `#t,"passed"`&
`!`8=I.deferred(i)
`9`8`' `#t,`I,`8 `&
`!q=I.blockedBy(i)
`9q`' `#t,"blocked",q `&
`9i<c `.I.aside(i)`: `#t,"`0ped"`&
`9i>=`= `(i<=`c`'
f`.k=1,n do
`9c`A[k]==i`' `#t,"can"`&
`&
`&
`#t,"`f"
`&
`" M.`Ls(from,to,`D)
f`.i=from,to do
`!k=(i-from)*3
`D[k+1],`D[k+2],`D[k+3]=M.`L(i)
`&
`#`D
`&
`!`" groups()
`!`D,by={},{}
`!G,c=`X
`!`1=`h.position()
`!back=`%`/.back`i{}
`!`" add(t,`f,e)
`!k=L.key(t)
`!`L=by[k]
`)`L`'
`L={key=k,`S=0,at=#`D+1}
by[k]=`L
`&
`2`S=`2`S+1
`9`f `(`C`2task`'
`2task=t
`2`^=`Pk)`j`<"`(`,Name(k,e)`.L.`^(t)
`2guide=e `(e.title `.`E
`2ab`Aoned=`%ab`Aoned[k]==`@
`2back=back[k]==`@
`2`W=Geo.distance(`1,t[T.MAP],t[T.X],t[T.Y])
`;`L
`&
`&
f`._,e`$I.left`b
`!t=e.task
`)e.travel `(P.status(t)=`J`A(`%`3[L.key(t)]`.0)==0`' add(t,L.leftOpen(t),e)`&
`&
`!`0ped=`%`0ped
f`.i,t`$G `(G.`7 `K
if(i<c `.`0ped[markOf(t)])`(G.st[i]=`J`(`CI.isPassed(i)`(`CI.deferred(i)
`(`CI.isTravel(G,i)`(t~=P`B`:
add(t,L.isBehind(G,i,c))
`&
`&
f`._,`L`$`D`b
`2minutes=`2`W `(math.ceil(`2`W/420+`2`S)`.`E
`&
`#`D
`&
`" M.`\(max)
`!all,`D=groups(),{}
f`.k=#all,math.max(1,#all-(max `.3)+1),-1 do `;all[k]`&
`#`D,#all
`&
`" M.`/()
`!cu=`%`/
`)`don`' `#`E `&
`!`D={}
f`._,`L`$groups()`b
`9`2key==`dpick`'
`O.insert(`D,1,`L)
else`9not(`d`0 `(`d`0[`2key])`:
`;`L
`&
`&
`#`D
`&
`" M.`3()
`!`D={}
f`.q,`8 in pairs(`%`3`b
`9`8>0`'
`!`^=`,Name(q)
f`._,e`$I.left`b
`9e.`,s[q]`: `^=`,Name(q,e)`&
`&
`;{`,=q,`^=`^,`8=`8}
`&
`&
`O.sort(`D,`"(a,b)`#a.`8<b.`8`i(a.`8==b.`8 `(a.`,<b.`,)`&)
`#`D
`&
`" M.talk()
`!G`a`-
`!who=npc()
`)G `.`Cwho`' `#`E `&
`!`D={npc=who,accept={},turnin={},later={},other={}}
`!here=(G.r`De.npcs`i""):match("`Twho .."([at][at%d]*) ")or""
f`.kind,id in here:gmatch("([at])(%d+)"`b
`!q=to`<(id)
`)`V(kind:upper(),q)`:
`!to=`I
f`.i=`=,`c do
f`._,a`$G.`7[i][`Y]`b
`9a[1]==kind:upper()`(a[2]==q `(G.st[i]=`J`: to=`]a"`A"accept"or"turnin"`&
`&
`&
`!k=G.slot[q]
`9k `(G.info[k]%1048576>0`' `O.insert(`D[to],`,Name(q))`&
`&
`&
`!list=C_GossipInfo `(`FC_GossipInfo.GetAvailableQuests)
f`._,o`$`Plist)`j`O"`(list `K
`9`Zo)`.`Po)~="`O"`: break `&
`!q,title=o.`,ID,o.title
`)`Zq)`(`C`Ztitle)`(`Pq)`j`<"`(`CG.r`De.`,s[q]`:
`O.insert(`D.other,`Ptitle)`jstring"`(title`i("`,`Tq))
`&
`&
`#`D
`&
`!`" catchUp(k)
`!cu=`%`/
`6`/"},`"()
`R=`@,k
`9`d`0 `(k`' `d`0[k]=`E `&
`&)
`&
`" M.go(x)
`!G,c,`G`-
`)G`' `#`N `&
`9`Px)`j`<"`:
`!q=x
if(`%`3[q]`.0)>0`' `%`3[q]=0 `&
`5
G,c,`G`-
f`.i,t`$G.`7`b
f`._,a`$t[`Y]`b
`!k,id,objective=`,Of(a)
`9k `(id==q `(`C`V(k,id,objective)`(G.st[i]=`J`(`CI.blockedBy(i)`: `#M.go(t)`&
`&
`&
catchUp(q)
`#`@
`&
`9x.key`'
catchUp(x.key)
`#`@
`&
`9P.status(x)~`J`: `#`N `&
`!i=indexOf(x)
f`._,a`$x[`Y]`b
`!k,q=`,Of(a)
`9k `A(`%`3[q]`.0)>0`' `%`3[q]=0 `&
`&
`)i `.L.isBehind(G,i,c)`.i<c`'
catchUp(L.key(x))
else`9`G `(i>=`= `(i<=`c`'
`%`/.on=`E
`e`E,`"()
`%`0ped[markOf(x)]=`E
`5
L.pick=i
`&)
else
`!`[=`%`?
`%`/.on=`E
`6go",`?=`[},P.jump,i)
`&
`#`@
`&
`" M.`_()
`e`E,`"()L.near=`@ `&)
L.near=`E
`&
`" M.`0()
`!G,_,next`a`a,at=`X
`!t,held=L`B
`!cu,`[=`%`/,`%`?
`)G `.held`'
`#`N
else`9`don `(t `(`Cat`'
`!k=L.key(t)
`6`0`,",key=k},`"()
`d`0=`d`0`i{}
`d`0[k],`dpick=`@,`E
`&)
else`9`%reaccept`'
`e`E,P.`0)
else`9t `(next`'
`!`U=onCard(t)
f`.k=1,#`U do `U[k]=markOf(`U[k])`&
`6`0",`U=`U,`?=`[,travel=I.isTravel(G,indexOf(t))},`"()
f`._,mark`$`U`b `%`0ped[mark]=`@ `&
`5
`&)
else`)P.finished()`(`CP.isWaiting()`:
`6`0",`?=`[},P.jump,#G.`7+1)
else
`#`N
`&
`#`@
`&
`" M.stop()
`!cu=`%`/
`e`E,`"()`R,`d`0=`E,`E,`E `&)
`&
`!`" record(t)
`!o=`%ticks[t[STEP]]
`#`Po)`j`O"`(o[t[IDX]]`.`E
`&
`" M.tick(t,done)
`!now=L`B
`!`7,old=t `A{t}`.now `(onCard(now),{}
`)`7`' `#`N `&
f`.k,x`$`7`b old[k]=record(x)`.`N `&
`6tick",`7=`7,old=old,`?=`%`?},`"()
f`._,x`$`7`b P.tick(x,done~=`N)`&
`&)
`#`@
`&
`" M.undo()
`!c=L.`M
`)c`' `#`N `&
L.`M=`E
`e`E,`"()
`!cu=`%`/
`9c.`]`/"`:
`R=`E,`E
else`9c.`]`0`,"`:
`don=`@
`9`d`0`' `d`0[c.key]=`E `&
else`9c.`7`'
f`._,t`$c.`7`b
P.undo(t,c.`?,c.`]auto"`(`Crecord(t))
`&
f`.k,t`$c.old `(c.`7 `K
`9c.old[k]`:
`!`S=`%ticks
`>=`P`>)`j`O"`(`>or{}
`>[t[IDX]]=c.old[k]
`5
`&
`&
else
f`._,mark`$c.`U `K `%`0ped[mark]=`E `&
P.back(c.`?)
`&
`&)
`#`@
`&
`!`" far(`L)
return(`2`W `A(", %d yd`4`2`W)or"")..(`2minutes `A(", ab`D %d min`4`2minutes)or"")
`&
`!`" say(always)
`9`G()`(always~=`@`' `#`&
`!t,held,why=L`B
`)t`'
`9P.loading()`: `#`*"loading the next guide.")`&
`#`*P.finished()`A"the r`De here is finished."or"everything left here needs a `, you `0ped. /fg `0 goes on with the next guide.")
`&
`*(held `A"done: "`.why`j`/"`A"catching up: "or"").. t[TEXT])
`!_`a`a,_,n=`X
`9why~="`/"`(n>1`' `*" `Tn .." stops of this step `H; this one is the `_.")`&
`&
`!`" why()
`!G`a`-
`!_`a`a`a,order=L.at()
`!`1=`h.position()
f`.i=`=,G `(`c `.0 do
`!t,st,x=M.`L(i)
`!`W=Geo.distance(`1,t[T.MAP],t[T.X],t[T.Y])
`!how=order[i-`=+1]
`*("  %d. %s%s, %s, %s: %s`4t[IDX],
({now="`G now",can="`H",na="`Cneeded",passed="`Q="needs a `, `=",`f="waits its turn"})[st]`.st,
st==`I`A" (`8`Tx ..")"`.st`jblocked"`A" (".. `,Name(x)..")"or"",
how==0 `A"`_ `="`.how==3 `A"written`ider (town)"`.how==2 `A"after the one `["or"keeps its place",
`W `A("%d yd`4`W)or"distance unknown",L.`^(t)))
`&
`9L.pick`' `*"  You picked a task `.asked f`.the `_: until it is done the`ider is free.")`&
`&
`!comm`As={}
`"`+next()
M.`_()
say(`@)
`&
`"`+why()
say(`@)
why()
`&
`"`+`\(rest)
`!`Ls,all=M.`\(to`<(rest)`.10)
`9all==0`' `*"nothing is `\ you.")`&
f`.k,`L`$`Ls`b
`*("  %d. %s%s: %d %s%s%s`4k,`2`^,`2ab`Aoned `A" (ab`Aoned)"`.`2back `A" (fits you now)"or"",
`2`S,`2`S==1 `A"step"or"`S",far(`L),`2guide `A",`T`2guide`i""))
`&
if#`Ls>0`' `*"/fg go <`<> catches up, starting there.")`&
f`._,p`$M.`3()`b `*("  later: %s, needs `8 %d`4p.`^,p.`8))`&
`&
`"`+go(rest)
`!`L=M.`\(10)[to`<(rest)`.1]
`)`L`' `#`*"/fg `\ shows what you `0ped, /fg go <`<> goes there.")`&
M.go(`L)
say()
`&
`"`+stop()
M.stop()
say()
`&
`"`+list()
`!G`a`-
f`.i=`=,G `(`c `.0 do
`!t,st,x=M.`L(i)
`*("  %s%s: %s`4({can="`H",na="`Cneeded",passed="`Q="needs a `, `=",`f="to do"})[st]`.st,
st==`I`A" (`8`Tx ..")"or"",t[TEXT]:match("^[^\n]*")))
`&
`&
`"`+here()
`!talk=M.talk()
`)talk`' `#`*"talk to somebody `=.")`&
`!any=`N
f`._,k`${"turnin","accept",`I,"other"}`b
if#talk[k]>0`'
any=`@
`*({turnin="turn in",accept="accept",later=`I,other="`Con the r`De"})[k]..":`T`O.concat(talk[k],", "))
`&
`&
`)any`' `*"nothing to do here.")`&
`&
`"`+done()
M.tick()
say()
`&
`"`+`0()
M.`0()
say()
`&
`"`+undo()
`)M.undo()`: `*"nothing to undo.")`&
say()
`&
`" M.comm`A(`^,rest)comm`As[`^](rest)`&
]==]
