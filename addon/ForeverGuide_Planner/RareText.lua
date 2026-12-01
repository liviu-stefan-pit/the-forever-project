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
number
if 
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
not 
nil
="open"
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
`6`aplannerText `(loadstring `(`B`acompiling`& `#`'
`!L,P,State,Geo,T=`aPlanner,`aProgress,`aState,`aGeo,`aR`;e.T
`!I=P.inner
`!STEP,IDX,`M,TEXT=T.STEP,T.IDX,T.`M,T.TEXT
`!`*Of,`K,code=I.`*Of,I.`K,I.code
`!M={}
`aPlannerRare.Planner=M
`!`" ready()
`!G,`@,`.,c`A,n,at=L.at()
`6I.at()~=G`& G=`C `'
`#G,G `(I.`:Index(),`@,`.,c`A,n,at
`'
`!`" markOf(t)`#t[STEP].."#".. t[IDX]`'
`!`" indexOf(t)
`!G=L.at()
f`2i,`F`%G `(G`>`b{}`Y
`6`F==t`& `#i `'
`'
`'
`!`" `*Name(q,e)
`!m=e `(e.`*s[q]`2I.meta(q)
`#m `(m[3]or("`*`Sq)
`'
`!`" `c`E,fn,...)
L.moving,L.pick=`9,`C
fn(...)
L.update()
L.moving=`C
`6`E`&
`E.at=`?GetTime)`20
L.`E=`E
`'
`'
`!`" npc()
`!id=`?UnitGUID,"npc")`2`?UnitGUID,"`*npc")
`6`Lid)~="string"`8 `#`C `'
`!kind,`5=id:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
`#`5 `A(`QGameObject"`A"o"or"n").. `5 `2`C
`'
`" M.count()
`!G=L.at()
`#G `A#G`> `20
`'
`" M.`F(i)
`!G,c,_,`.,c`A,n`4
`!t=G `(G`>[i]
`)t`& `#`C `'
`6t==(L`=)`8 `#t,"now"`'
`!st=G.st[i]
`6st~`D`8 `#t,st `'
`6I.isPassed(i)`8 `#t,"passed"`'
`!`7=I.deferred(i)
`6`7`& `#t,"`J",`7 `'
`!q=I.blockedBy(i)
`6q`& `#t,"blocked",q `'
`6i<c `2I.aside(i)`8 `#t,"`/ped"`'
`6i>=`\ `(i<=last`&
f`2k=1,n do
`6c`A[k]==i`& `#t,"can"`'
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
`6open `(`B`0task`&
`0task=t
`0`U=`Lk)`d`5"`(`*Name(k,e)`2L.`U(t)
`0guide=e `(e.title `2`C
`0ab`Aoned=`$ab`Aoned[k]==`9
`0back=back[k]==`9
`0yards=Geo.distance(`W,t[T.MAP],t[T.X],t[T.Y])
`;[#`;+1]=`F
`'
`'
f`2_,e`%I.left`Y
`!t=e.task
`)e.travel `(P.status(t)=`D`A(`$`1[L`_(t)]`20)==0`& add(t,L.leftOpen(t),e)`'
`'
`!`/ped=`$`/ped
f`2i,t`%G `(G`>`b{}`Y
if(i<c `2`/ped[markOf(t)])`(G.st[i]=`D`(`BI.isPassed(i)`(`BI.deferred(i)
`(`BI.isTravel(G,i)`(t~=P`=`8
add(t,L.isBehind(G,i,c))
`'
`'
f`2_,`F`%`;`Y
`0minutes=`0yards `(math.ceil(`0yards/420+`0`V)`2`C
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
`)`[on`& `#`C `'
`!`;={}
f`2_,`F`%groups()`Y
`6`0key==`[pick`&
`H`;,1,`F)
else`6not(`[`/ `(`[`/[`0key])`8
`;[#`;+1]=`F
`'
`'
`#`;
`'
`" M.`1()
`!`;={}
f`2q,`7 in pairs(`$`1`Y
`6`7>0`&
`!`U=`*Name(q)
f`2_,e`%I.left`Y
`6e.`*s[q]`8 `U=`*Name(q,e)`'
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
`)G `2`Bwho`& `#`C `'
`!`;={npc=who,`R={},turnin={},`J={},other={}}
`!here=(G.r`;e.npcs`b""):match("`Swho .."([at][at%d]*) ")or""
f`2kind,id in here:gmatch("([at])(%d+)"`Y
`!q=to`5(id)
`)`K(kind:upper(),q)`8
`!to="`J"
f`2i=`. do
f`2_,a`%G`>[i][`M]`Y
`6a[1]==kind:upper()`(a[2]==q `(G.st[i]=`D`8 to=`Qa"`A"`R"or"turnin"`'
`'
`'
`!k=G.slot[q]
`6k `(G.info[k]%1048576>0`& `H`;[to],`*Name(q))`'
`'
`'
`!list=C_GossipInfo `(`?C_GossipInfo.GetAvailableQuests)
f`2_,o`%`Llist)`d`^"`(list`b{}`Y
`6`No)`2`Lo)~="`^"`8 break `'
`!q,title=o.`*ID,o.title
`)`Nq)`(`B`Ntitle)`(`Lq)`d`5"`(`BG.r`;e.`*s[q]`8
`H`;.other,`Ltitle)`dstring"`(title`b("`*`Sq))
`'
`'
`#`;
`'
`!`" `Tk)
`!cu=`$`-
`3`-"},`"()
`G=`9,k
`6`[`/ `(k`& `[`/[k]=`C `'
`')
`'
`" M.go(x)
`!G,c,`@,`.`4
`)G`& `#`I `'
`6`Lx)`d`5"`8
`!q=x
if(`$`1[q]`20)>0`& `$`1[q]=0 `'
`O`9)
G,c,`@,`.`4
f`2i,t`%G`>`Y
f`2_,a`%t[`M]`Y
`!k,id,objective=`*Of(a)
`6k `(id==q `(`B`K(k,id,objective)`(G.st[i]=`D`(`BI.blockedBy(i)`8 `#M.go(t)`'
`'
`'
`Tq)
`#`9
`'
`6x`_`&
`Tx`_)
`#`9
`'
`6P.status(x)~`D`8 `#`I `'
`!i=indexOf(x)
f`2_,a`%x[`M]`Y
`!k,q=`*Of(a)
`6k `A(`$`1[q]`20)>0`& `$`1[q]=0 `'
`'
`)i `2L.isBehind(G,i,c)`2i<c`&
`TL`_(x))
else`6`@ `(i>=`\ `(i<=last`&
`$`-.on=`C
`c`C,`"()
`$`/ped[markOf(x)]=`C
`O`9)
L.pick=i
`')
else
`!`Z=`$`:
`$`-.on=`C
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
else`6`[on `(t `(`Bat`&
`!k=L`_(t)
`3`/`*",key=k},`"()
`[`/=`[`/`b{}
`[`/[k],`[pick=`9,`C
`')
else`6`$re`R`&
`c`C,P.`/)
else`6t `(`@`&
`!mark=markOf(t)
`3`/",mark=mark,`:=`Z,travel=I.isTravel(G,indexOf(t))},`"()
`$`/ped[mark]=`9
`O`9)
`')
else`)P.finished()`(`BP.isWaiting()`8
`3`/",`:=`Z},P.jump,#G`>+1)
else
`#`I
`'
`#`9
`'
`" M.stop()
`!cu=`$`-
`c`C,`"()`G,`[`/=`C,`C,`C `')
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
L.`E=`C
`c`C,`"()
`!cu=`$`-
`6c.`Q`-"`8
`G=`C,`C
else`6c.`Q`/`*"`8
`[on=`9
`6`[`/`& `[`/[c`_]=`C `'
else`6c`>`&
f`2_,t`%c`>`Y
`!o=`$ticks[t[STEP]]
P.undo(t,c.`:,c.`Qauto"`(not(`Lo)`d`^"`(o[t[IDX]]))
`'
else
`6c.mark`& `$`/ped[c.mark]=`C `'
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
`6`@()`(always~=`9`& `#`'
`!t,held,why=L`=
`)t`&
`6P.loading()`8 `#`+"loading the next guide.")`'
`#`+P.finished()`A"the r`;e here is finished."or"everything left here needs a `* you `/ped. /fg `/ goes on with the next guide.")
`'
`+(held `A"done: "`2why`d`-"`A"catching up: "or"").. t[TEXT])
`!_`]_`]n`4
`6why~="`-"`(n>1`& `+" `Sn .." stops of this step can be done now; this one is the nearest.")`'
`'
`!comm`As={}
`"`,next()say(`9)`'
`"`,`P`X
`!`Fs,all=M.`P(to`5`X`210)
`6all==0`& `+"nothing is `P you.")`'
f`2k,`F`%`Fs`Y
`+("  %d. %s%s: %d %s%s%s`<k,`0`U,`0ab`Aoned `A" (ab`Aoned)"`2`0back `A" (fits you now)"or"",
`0`V,`0`V==1 `A"step"or"`V",far(`F),`0guide `A",`S`0guide`b""))
`'
if#`Fs>0`& `+"/fg go <`5> catches up, starting there.")`'
f`2_,p`%M.`1()`Y `+("  `J: %s, needs `7 %d`<p.`U,p.`7))`'
`'
`"`,go`X
`!`F=M.`P(10)[to`5`X`21]
`)`F`& `#`+"/fg `P shows what you `/ped, /fg go <`5> goes there.")`'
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
`+("  %s%s: %s`<({can="can be done now",na="`Bneeded",passed="no longer needed",blocked="needs a `* `\",open="to do"})[st]`2st,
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
`+({turnin="turn in",`R="`R",`J="`J",other="`Bon the r`;e"})[k]..":`S`^.concat(talk[k],", "))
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
