-- Generated from Rare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.plannerText = [==[
local 
function
return 
NS.char.
 in ipairs(
 then
end
and 
if not 
quest
NS.msg(
 commands.
catchup
first,last
skip
row.
postponed
or 
act({kind="
=ready()
if 
number
level
then
true
cursor
out
"):format(
.current()
.tasks
State.read(
shown
and
nil
="open"
not 
change
row
cu.on,cu.pick
table.insert(
false
later
satisfied
type(
ACTIONS
NS.isSecret(
P.recompute(
behind
kind=="
accept
 ".. 
catchUp(
name
steps
north,west,instance
(rest)
)do
before
cu.
first
,_,_,
table
.key
NS.
 or
act(
=="
`
`!NS=ForeverGuideNS
`5`aplannerText `(loadstring `(`D`acompiling`& `#`'
`!L,P,State,Geo,T=`aPlanner,`aProgress,`aState,`aGeo,`aR`;e.T
`!I=P.inner
`!STEP,IDX,`M,TEXT=T.STEP,T.IDX,T.`M,T.TEXT
`!`*Of,`K,code=I.`*Of,I.`K,I.code
`!M={}
`aPlannerRare.Planner=M
`!`" ready()
`!G,`@,`.,c`A,n,at=L.at()
`5I.at()~=G`& G=`B `'
`#G,G `(I.`:Index(),`@,`.,c`A,n,at
`'
`!`" markOf(t)`#t[STEP].."#".. t[IDX]`'
`!`" indexOf(t)
`!G=L.at()
f`2i,`F`%G `(G`>`b{}`Y
`5`F==t`& `#i `'
`'
`'
`!`" `*Name(q,e)
`!m=e `(e.`*s[q]`2I.meta(q)
`#m `(m[3]or("`*`Sq)
`'
`!`" `c`E,fn,...)
L.moving,L.pick=`9,`B
fn(...)
L.update()
L.moving=`B
`5`E`&
`E.at=`?GetTime)`20
L.`E=`E
`'
`'
`!`" npc()
`!id=`?UnitGUID,"npc")`2`?UnitGUID,"`*npc")
`5`Lid)~="string"`8 `#`B `'
`!kind,`6=id:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
`#`6 `A(`QGameObject"`A"o"or"n").. `6 `2`B
`'
`" M.count()
`!G=L.at()
`#G `A#G`> `20
`'
`" M.`F(i)
`!G,c,_,`.,c`A,n`4
`!t=G `(G`>[i]
`)t`& `#`B `'
`5t==(L`=)`8 `#t,"now"`'
`!st=G.st[i]
`5st~`C`8 `#t,st `'
`5I.isPassed(i)`8 `#t,"passed"`'
`!`7=I.deferred(i)
`5`7`& `#t,"`J",`7 `'
`!q=I.blockedBy(i)
`5q`& `#t,"blocked",q `'
`5i<c `2I.aside(i)`8 `#t,"`/ped"`'
`5i>=`\ `(i<=last`&
f`2k=1,n do
`5c`A[k]==i`& `#t,"can"`'
`'
`'
`#t,"open"
`'
`" M.`Fs(from,to,`;)
f`2i=from,to do
`!k=(i-from)*3
`;[k+1],`;[k+2],`;[k+3]=M.`F(i)
`'
`#`;
`'
`!`" groups()
`!`;,by={},{}
`!G,c`4
`!`W=State.position()
`!back=`$`-.back`b{}
`!`" add(t,open,e)
`!k=L`_(t)
`!`F=by[k]
`)`F`&
`F={key=k,`V=0,at=#`;+1}
by[k]=`F
`'
`0`V=`0`V+1
`5open `(`D`0task`&
`0task=t
`0`U=`Lk)`d`6"`(`*Name(k,e)`2L.`U(t)
`0guide=e `(e.title `2`B
`0ab`Aoned=`$ab`Aoned[k]==`9
`0back=back[k]==`9
`0yards=Geo.distance(`W,t[T.MAP],t[T.X],t[T.Y])
`;[#`;+1]=`F
`'
`'
f`2_,e`%I.left`Y
`!t=e.task
`5P.status(t)=`C`A(`$`1[L`_(t)]`20)==0`& add(t,L.leftOpen(t),e)`'
`'
`!`/ped=`$`/ped
f`2i,t`%G `(G`>`b{}`Y
if(i<c `2`/ped[markOf(t)])`(G.st[i]=`C`(`DI.isPassed(i)`(`DI.deferred(i)
`(t~=P`=`8
add(t,L.isBehind(G,i,c))
`'
`'
f`2_,`F`%`;`Y
`0minutes=`0yards `(math.ceil(`0yards/420+`0`V)`2`B
`'
`#`;
`'
`" M.`P(max)
`!all,`;=groups(),{}
f`2k=#all,math.max(1,#all-(max `23)+1),-1 do `;[#`;+1]=all[k]`'
`#`;,#all
`'
`" M.`-()
`!cu=`$`-
`)`[on`& `#`B `'
`!`;={}
f`2_,`F`%groups()`Y
`5`0key==`[pick`&
`H`;,1,`F)
else`5not(`[`/ `(`[`/[`0key])`8
`;[#`;+1]=`F
`'
`'
`#`;
`'
`" M.`1()
`!`;={}
f`2q,`7 in pairs(`$`1`Y
`5`7>0`&
`!`U=`*Name(q)
f`2_,e`%I.left`Y
`5e.`*s[q]`8 `U=`*Name(q,e)`'
`'
`;[#`;+1]={`*=q,`U=`U,`7=`7}
`'
`'
`^.sort(`;,`"(a,b)`#a.`7<b.`7`b(a.`7==b.`7 `(a.`*<b.`*)`')
`#`;
`'
`" M.talk()
`!G`]`.`4
`!who=npc()
`)G `2`Dwho`& `#`B `'
`!`;={npc=who,`R={},turnin={},`J={},other={}}
`!here=(G.r`;e.npcs`b""):match("`Swho .."([at][at%d]*) ")or""
f`2kind,id in here:gmatch("([at])(%d+)"`Y
`!q=to`6(id)
`)`K(kind:upper(),q)`8
`!to="`J"
f`2i=`. do
f`2_,a`%G`>[i][`M]`Y
`5a[1]==kind:upper()`(a[2]==q `(G.st[i]=`C`8 to=`Qa"`A"`R"or"turnin"`'
`'
`'
`!k=G.slot[q]
`5k `(G.info[k]%1048576>0`& `H`;[to],`*Name(q))`'
`'
`'
`!list=C_GossipInfo `(`?C_GossipInfo.GetAvailableQuests)
f`2_,o`%`Llist)`d`^"`(list`b{}`Y
`5`No)`2`Lo)~="`^"`8 break `'
`!q,title=o.`*ID,o.title
`)`Nq)`(`D`Ntitle)`(`Lq)`d`6"`(`DG.r`;e.`*s[q]`8
`H`;.other,`Ltitle)`dstring"`(title`b("`*`Sq))
`'
`'
`#`;
`'
`!`" `Tk)
`!cu=`$`-
`3`-"},`"()
`G=`9,k
`5`[`/ `(k`& `[`/[k]=`B `'
`')
`'
`" M.go(x)
`!G,c,`@,`.`4
`)G`& `#`I `'
`5`Lx)`d`6"`8
`!q=x
if(`$`1[q]`20)>0`& `$`1[q]=0 `'
`O`9)
G,c,`@,`.`4
f`2i,t`%G`>`Y
f`2_,a`%t[`M]`Y
`!k,id,objective=`*Of(a)
`5k `(id==q `(`D`K(k,id,objective)`(G.st[i]=`C`(`DI.blockedBy(i)`8 `#M.go(t)`'
`'
`'
`Tq)
`#`9
`'
`5x`_`&
`Tx`_)
`#`9
`'
`5P.status(x)~`C`8 `#`I `'
`!i=indexOf(x)
f`2_,a`%x[`M]`Y
`!k,q=`*Of(a)
`5k `A(`$`1[q]`20)>0`& `$`1[q]=0 `'
`'
`)i `2L.isBehind(G,i,c)`2i<c`&
`TL`_(x))
else`5`@ `(i>=`\ `(i<=last`&
`$`-.on=`B
`c`B,`"()
`$`/ped[markOf(x)]=`B
`O`9)
L.pick=i
`')
else
`!`Z=`$`:
`$`-.on=`B
`3go",`:=`Z},P.jump,i)
`'
`#`9
`'
`" M.`/()
`!G,_,`@`]_,_,at`4
`!t,held=L`=
`!cu,`Z=`$`-,`$`:
`)G `2held`&
`#`I
else`5`[on `(t `(`Dat`&
`!k=L`_(t)
`3`/`*",key=k},`"()
`[`/=`[`/`b{}
`[`/[k],`[pick=`9,`B
`')
else`5`$re`R`&
`c`B,P.`/)
else`5t `(`@`&
`!mark=markOf(t)
`3`/",mark=mark,`:=`Z},`"()
`$`/ped[mark]=`9
`O`9)
`')
else`)P.finished()`(`DP.isWaiting()`8
`3`/",`:=`Z},P.jump,#G`>+1)
else
`#`I
`'
`#`9
`'
`" M.stop()
`!cu=`$`-
`c`B,`"()`G,`[`/=`B,`B,`B `')
`'
`" M.tick(t,done)
t=t`b(L`=)
`)t`& `#`I `'
`3tick",tasks={t},`:=`$`:},P.tick,t,done~=`I)
`#`9
`'
`" M.undo()
`!c=L.`E
`)c`& `#`I `'
L.`E=`B
`c`B,`"()
`!cu=`$`-
`5c.`Q`-"`8
`G=`B,`B
else`5c.`Q`/`*"`8
`[on=`9
`5`[`/`& `[`/[c`_]=`B `'
else`5c`>`&
f`2_,t`%c`>`Y
`!o=`$ticks[t[STEP]]
P.undo(t,c.`:,c.`Qauto"`(not(`Lo)`d`^"`(o[t[IDX]]))
`'
else
`5c.mark`& `$`/ped[c.mark]=`B `'
P.back(c.`:)
`'
`')
`#`9
`'
`!`" far(`F)
return(`0yards `A(", %d yd`<`0yards)or"")..(`0minutes `A(", ab`; %d min`<`0minutes)or"")
`'
`!`" `@()`#`aUI `(`aUI.`@ `'
`!`" say(always)
`5`@()`(always~=`9`& `#`'
`!t,held,why=L`=
`)t`&
`5P.loading()`8 `#`+"loading the next guide.")`'
`#`+P.finished()`A"the r`;e here is finished."or"everything left here needs a `* you `/ped. /fg `/ goes on with the next guide.")
`'
`+(held `A"done: "`2why`d`-"`A"catching up: "or"").. t[TEXT])
`!_`]_`]n`4
`5why~="`-"`(n>1`& `+" `Sn .." stops of this step can be done now; this one is the nearest.")`'
`'
`!comm`As={}
`"`,next()say(`9)`'
`"`,`P`X
`!`Fs,all=M.`P(to`6`X`210)
`5all==0`& `+"nothing is `P you.")`'
f`2k,`F`%`Fs`Y
`+("  %d. %s%s: %d %s%s%s`<k,`0`U,`0ab`Aoned `A" (ab`Aoned)"`2`0back `A" (fits you now)"or"",
`0`V,`0`V==1 `A"step"or"`V",far(`F),`0guide `A",`S`0guide`b""))
`'
if#`Fs>0`& `+"/fg go <`6> catches up, starting there.")`'
f`2_,p`%M.`1()`Y `+("  `J: %s, needs `7 %d`<p.`U,p.`7))`'
`'
`"`,go`X
`!`F=M.`P(10)[to`6`X`21]
`)`F`& `#`+"/fg `P shows what you `/ped, /fg go <`6> goes there.")`'
M.go(`F)
say()
`'
`"`,stop()
M.stop()
say()
`'
`"`,list()
`!G`]`.`4
f`2i=`\,G `(last `20 do
`!t,st,x=M.`F(i)
`+("  %s%s: %s`<({can="can be done now",na="`Dneeded",passed="no longer needed",blocked="needs a `* `\",open="to do"})[st]`2st,
st`d`J"`A" (`7`Sx ..")"or"",t[TEXT]:match("^[^\n]*")))
`'
`'
`"`,here()
`!talk=M.talk()
`)talk`& `#`+"talk to somebody `\.")`'
`!any=`I
f`2_,k`%{"turnin","`R","`J","other"}`Y
if#talk[k]>0`&
any=`9
`+({turnin="turn in",`R="`R",`J="`J",other="`Don the r`;e"})[k]..":`S`^.concat(talk[k],", "))
`'
`'
`)any`& `+"nothing to do here.")`'
`'
`"`,done()
M.tick()
say()
`'
`"`,`/()
M.`/()
say()
`'
`"`,undo()
`)M.undo()`8 `+"nothing to undo.")`'
say()
`'
`" M.comm`A(`U,rest)comm`As[`U]`X`'
]==]
