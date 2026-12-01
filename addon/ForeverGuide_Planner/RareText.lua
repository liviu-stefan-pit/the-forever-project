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
quest
NS.msg(
 commands.
catchup
first,last
for 
skip
row.
postponed
P.recompute(true)
act({kind="
tasks
=ready()
if 
out[#out+1]=
number
level
steps[t[STEP]]
cursor
"):format(
.current()
true
out
not 
and
State.read(
nil
or 
="open"
or{})do
change
false
shown
table
type(
row
cu.on,cu.pick
steps
later
marks
satisfied
ACTIONS
NS.isSecret(
behind
kind=="
 ".. 
catchUp(
name
north,west,instance
)do
cu.
first
,_,_,
NS.
act(
open
=="
`
`!NS=ForeverGuideNS
`7`_plannerText `(loadstring `(`A`_compiling `' `#`&
`!L,P,State,Geo,T=`_Planner,`_Progress,`_State,`_Geo,`_R`@e.T
`!I=P.inner
`!STEP,IDX,`S,TEXT=T.STEP,T.IDX,T.`S,T.TEXT
`!`*Of,`R,code=I.`*Of,I.`R,I.code
`!M={}
`_PlannerRare.Planner=M
`!`" ready()
`!G,`J,`.,c`B,n,at=L.at()
`7I.at()~=G `' G=`D `&
`#G,G `(I.`<Index(),`J,`.,c`B,n,at
`&
`!`" markOf(t)`#t[STEP].."#".. t[IDX]`&
`!`" `J()`#`_UI `(`_UI.`J `&
`!`" onCard(t)
`!`@={}
`/_,m`$`J()`(L.trip()`G
`7m.`b `' `8m.t `&
`&
`#`@[1]`(`@ or{t}
`&
`!`" indexOf(t)
`!G=L.at()
`/i,`M`$G `(G.`5 `G
`7`M==t `' `#i `&
`&
`&
`!`" `*Name(q,e)
`!m=e `(e.`*s[q]`EI.meta(q)
`#m `(m[3]or("`*`Wq)
`&
`!`" `a`H,fn,...)
L.moving,L.pick=`?,`D
fn(...)
L.update()
L.moving=`D
`7`H `'
`H.at=`CGetTime)`E0
L.`H=`H
`&
`&
`!`" npc()
`!id=`CUnitGUID,"npc")`E`CUnitGUID,"`*npc")
`7`Lid)~="string"`' `#`D `&
`!kind,`9=id:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
`#`9 `B(`VGameObject"`B"o"or"n").. `9 `E`D
`&
`" M.count()
`!G=L.at()
`#G `B#G.`5 `E0
`&
`" M.`M(i)
`!G,c,_,`.,c`B,n`6
`!t=G `(G.`5[i]
`)t `' `#`D `&
`7t==(L`>)`' `#t,"now"`&
`!st=G.st[i]
`7st~`F`' `#t,st `&
`7I.isPassed(i)`' `#t,"passed"`&
`!`:=I.deferred(i)
`7`: `' `#t,"`P",`: `&
`!q=I.blockedBy(i)
`7q `' `#t,"blocked",q `&
`7i<c `EI.aside(i)`' `#t,"`0ped"`&
`7i>=`] `(i<=last `'
`/k=1,n do
`7c`B[k]==i `' `#t,"can"`&
`&
`&
`#t,"`b"
`&
`" M.`Ms(from,to,`@)
`/i=from,to do
`!k=(i-from)*3
`@[k+1],`@[k+2],`@[k+3]=M.`M(i)
`&
`#`@
`&
`!`" groups()
`!`@,by={},{}
`!G,c`6
`!`Z=State.position()
`!back=`%`-.back or{}
`!`" add(t,`b,e)
`!k=L.key(t)
`!`M=by[k]
`)`M `'
`M={key=k,`O=0,at=#`@+1}
by[k]=`M
`&
`1`O=`1`O+1
`7`b `(`A`1task `'
`1task=t
`1`Y=`Lk)`c`9"`(`*Name(k,e)`EL.`Y(t)
`1guide=e `(e.title `E`D
`1ab`Boned=`%ab`Boned[k]==`?
`1back=back[k]==`?
`1yards=Geo.distance(`Z,t[T.MAP],t[T.X],t[T.Y])
`8`M
`&
`&
`/_,e`$I.left`[
`!t=e.task
`)e.travel `(P.status(t)=`F`B(`%`2[L.key(t)]`E0)==0 `' add(t,L.leftOpen(t),e)`&
`&
`!`0ped=`%`0ped
`/i,t`$G `(G.`5 `G
if(i<c `E`0ped[markOf(t)])`(G.st[i]=`F`(`AI.isPassed(i)`(`AI.deferred(i)
`(`AI.isTravel(G,i)`(t~=P`>`'
add(t,L.isBehind(G,i,c))
`&
`&
`/_,`M`$`@`[
`1minutes=`1yards `(math.ceil(`1yards/420+`1`O)`E`D
`&
`#`@
`&
`" M.`U(max)
`!all,`@=groups(),{}
`/k=#all,math.max(1,#all-(max `E3)+1),-1 do `8all[k]`&
`#`@,#all
`&
`" M.`-()
`!cu=`%`-
`)`\on `' `#`D `&
`!`@={}
`/_,`M`$groups()`[
`7`1key==`\pick `'
`K.insert(`@,1,`M)
else`7not(`\`0 `(`\`0[`1key])`'
`8`M
`&
`&
`#`@
`&
`" M.`2()
`!`@={}
`/q,`: in pairs(`%`2`[
`7`:>0 `'
`!`Y=`*Name(q)
`/_,e`$I.left`[
`7e.`*s[q]`' `Y=`*Name(q,e)`&
`&
`8{`*=q,`Y=`Y,`:=`:}
`&
`&
`K.sort(`@,`"(a,b)`#a.`:<b.`: or(a.`:==b.`: `(a.`*<b.`*)`&)
`#`@
`&
`" M.talk()
`!G`^`.`6
`!who=npc()
`)G `E`Awho `' `#`D `&
`!`@={npc=who,accept={},turnin={},`P={},other={}}
`!here=(G.r`@e.npcs or""):match("`Wwho .."([at][at%d]*) ")or""
`/kind,id in here:gmatch("([at])(%d+)"`[
`!q=to`9(id)
`)`R(kind:upper(),q)`'
`!to="`P"
`/i=`. do
`/_,a`$G.`5[i][`S]`[
`7a[1]==kind:upper()`(a[2]==q `(G.st[i]=`F`' to=`Va"`B"accept"or"turnin"`&
`&
`&
`!k=G.slot[q]
`7k `(G.info[k]%1048576>0 `' `K.insert(`@[to],`*Name(q))`&
`&
`&
`!list=C_GossipInfo `(`CC_GossipInfo.GetAvailableQuests)
`/_,o`$`Llist)`c`K"`(list `G
`7`To)`E`Lo)~="`K"`' break `&
`!q,title=o.`*ID,o.title
`)`Tq)`(`A`Ttitle)`(`Lq)`c`9"`(`AG.r`@e.`*s[q]`'
`K.insert(`@.other,`Ltitle)`cstring"`(title or("`*`Wq))
`&
`&
`#`@
`&
`!`" `Xk)
`!cu=`%`-
`4`-"},`"()
`N=`?,k
`7`\`0 `(k `' `\`0[k]=`D `&
`&)
`&
`" M.go(x)
`!G,c,`J,`.`6
`)G `' `#`I `&
`7`Lx)`c`9"`'
`!q=x
if(`%`2[q]`E0)>0 `' `%`2[q]=0 `&
`3
G,c,`J,`.`6
`/i,t`$G.`5`[
`/_,a`$t[`S]`[
`!k,id,objective=`*Of(a)
`7k `(id==q `(`A`R(k,id,objective)`(G.st[i]=`F`(`AI.blockedBy(i)`' `#M.go(t)`&
`&
`&
`Xq)
`#`?
`&
`7x.key `'
`Xx.key)
`#`?
`&
`7P.status(x)~`F`' `#`I `&
`!i=indexOf(x)
`/_,a`$x[`S]`[
`!k,q=`*Of(a)
`7k `B(`%`2[q]`E0)>0 `' `%`2[q]=0 `&
`&
`)i `EL.isBehind(G,i,c)`Ei<c `'
`XL.key(x))
else`7`J `(i>=`] `(i<=last `'
`%`-.on=`D
`a`D,`"()
`%`0ped[markOf(x)]=`D
`3
L.pick=i
`&)
else
`!before=`%`<
`%`-.on=`D
`4go",`<=before},P.jump,i)
`&
`#`?
`&
`" M.`0()
`!G,_,next`^_,_,at`6
`!t,held=L`>
`!cu,before=`%`-,`%`<
`)G `Eheld `'
`#`I
else`7`\on `(t `(`Aat `'
`!k=L.key(t)
`4`0`*",key=k},`"()
`\`0=`\`0 or{}
`\`0[k],`\pick=`?,`D
`&)
else`7`%reaccept `'
`a`D,P.`0)
else`7t `(next `'
`!`Q=onCard(t)
`/k=1,#`Q do `Q[k]=markOf(`Q[k])`&
`4`0",`Q=`Q,`<=before,travel=I.isTravel(G,indexOf(t))},`"()
`/_,mark`$`Q`[ `%`0ped[mark]=`? `&
`3
`&)
else`)P.finished()`(`AP.isWaiting()`'
`4`0",`<=before},P.jump,#G.`5+1)
else
`#`I
`&
`#`?
`&
`" M.stop()
`!cu=`%`-
`a`D,`"()`N,`\`0=`D,`D,`D `&)
`&
`!`" record(t)
`!o=`%ticks[t[STEP]]
`#`Lo)`c`K"`(o[t[IDX]]`E`D
`&
`" M.tick(t,done)
`!now=L`>
`!`5,old=t `B{t}`Enow `(onCard(now),{}
`)`5 `' `#`I `&
`/k,x`$`5`[ old[k]=record(x)`E`I `&
`4tick",`5=`5,old=old,`<=`%`<},`"()
`/_,x`$`5`[ P.tick(x,done~=`I)`&
`&)
`#`?
`&
`" M.undo()
`!c=L.`H
`)c `' `#`I `&
L.`H=`D
`a`D,`"()
`!cu=`%`-
`7c.`V`-"`'
`N=`D,`D
else`7c.`V`0`*"`'
`\on=`?
`7`\`0 `' `\`0[c.key]=`D `&
else`7c.`5 `'
`/_,t`$c.`5`[
P.undo(t,c.`<,c.`Vauto"`(`Arecord(t))
`&
`/k,t`$c.old `(c.`5 `G
`7c.old[k]`'
`!`O=`%ticks
`;=`L`;)`c`K"`(`;or{}
`;[t[IDX]]=c.old[k]
`3
`&
`&
else
`/_,mark`$c.`Q `G `%`0ped[mark]=`D `&
P.back(c.`<)
`&
`&)
`#`?
`&
`!`" far(`M)
return(`1yards `B(", %d yd`=`1yards)or"")..(`1minutes `B(", ab`@ %d min`=`1minutes)or"")
`&
`!`" say(always)
`7`J()`(always~=`? `' `#`&
`!t,held,why=L`>
`)t `'
`7P.loading()`' `#`+"loading the next guide.")`&
`#`+P.finished()`B"the r`@e here is finished."or"everything left here needs a `* you `0ped. /fg `0 goes on with the next guide.")
`&
`+(held `B"done: "`Ewhy`c`-"`B"catching up: "or"").. t[TEXT])
`!_`^_`^n`6
`7why~="`-"`(n>1 `' `+" `Wn .." stops of this step can be done now; this one is the nearest.")`&
`&
`!comm`Bs={}
`"`,next()say(`?)`&
`"`,`U(rest)
`!`Ms,all=M.`U(to`9(rest)`E10)
`7all==0 `' `+"nothing is `U you.")`&
`/k,`M`$`Ms`[
`+("  %d. %s%s: %d %s%s%s`=k,`1`Y,`1ab`Boned `B" (ab`Boned)"`E`1back `B" (fits you now)"or"",
`1`O,`1`O==1 `B"step"or"`O",far(`M),`1guide `B",`W`1guide or""))
`&
if#`Ms>0 `' `+"/fg go <`9> catches up, starting there.")`&
`/_,p`$M.`2()`[ `+("  `P: %s, needs `: %d`=p.`Y,p.`:))`&
`&
`"`,go(rest)
`!`M=M.`U(10)[to`9(rest)`E1]
`)`M `' `#`+"/fg `U shows what you `0ped, /fg go <`9> goes there.")`&
M.go(`M)
say()
`&
`"`,stop()
M.stop()
say()
`&
`"`,list()
`!G`^`.`6
`/i=`],G `(last `E0 do
`!t,st,x=M.`M(i)
`+("  %s%s: %s`=({can="can be done now",na="`Aneeded",passed="no longer needed",blocked="needs a `* `]",`b="to do"})[st]`Est,
st`c`P"`B" (`:`Wx ..")"or"",t[TEXT]:match("^[^\n]*")))
`&
`&
`"`,here()
`!talk=M.talk()
`)talk `' `#`+"talk to somebody `].")`&
`!any=`I
`/_,k`${"turnin","accept","`P","other"}`[
if#talk[k]>0 `'
any=`?
`+({turnin="turn in",accept="accept",`P="`P",other="`Aon the r`@e"})[k]..":`W`K.concat(talk[k],", "))
`&
`&
`)any `' `+"nothing to do here.")`&
`&
`"`,done()
M.tick()
say()
`&
`"`,`0()
M.`0()
say()
`&
`"`,undo()
`)M.undo()`' `+"nothing to undo.")`&
say()
`&
`" M.comm`B(`Y,rest)comm`Bs[`Y](rest)`&
]==]
