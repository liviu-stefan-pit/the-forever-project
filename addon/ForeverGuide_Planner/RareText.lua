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
act({kind="
or 
=ready()
number
level
if 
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
ACTIONS
P.recompute(
behind
kind=="
accept
 ".. 
catchUp(
name
steps
type(
north,west,instance
(rest)
)do
before
cu.
first
,_,_,
.key
NS.
 or
table
act(
=="
`
`!NS=ForeverGuideNS
`7`^plannerText `(loadstring `(`D`^compiling`& `#`'
`!L,P,State,Geo,T=`^Planner,`^Progress,`^State,`^Geo,`^R`;e.T
`!I=P.inner
`!STEP,IDX,`L,TEXT=T.STEP,T.IDX,T.`L,T.TEXT
`!`*Of,`K,code=I.`*Of,I.`K,I.code
`!M={}
`^PlannerRare.Planner=M
`!`" ready()
`!G,`@,`.,c`A,n,at=L.at()
`7I.at()~=G`& G=`B `'
`#G,G `(I.`:Index(),`@,`.,c`A,n,at
`'
`!`" markOf(t)`#t[STEP].."#".. t[IDX]`'
`!`" indexOf(t)
`!G=L.at()
f`3i,`F`%G `(G`>`_{}`X
`7`F==t`& `#i `'
`'
`'
`!`" `*Name(q,e)
`!m=e `(e.`*s[q]`3I.meta(q)
`#m `(m[3]or("`*`Qq)
`'
`!`" `b`E,fn,...)
L.moving,L.pick=`9,`B
fn(...)
L.update()
L.moving=`B
`7`E`&
`E.at=`?GetTime)`30
L.`E=`E
`'
`'
`!`" npc()
`!id=`?UnitGUID,"npc")`3`?UnitGUID,"`*npc")
`7`Uid)~="string"`8 `#`B `'
`!kind,`5=id:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
`#`5 `A(`OGameObject"`A"o"or"n").. `5 `3`B
`'
`" M.count()
`!G=L.at()
`#G `A#G`> `30
`'
`" M.`F(i)
`!G,c,_,`.,c`A,n`4
`!t=G `(G`>[i]
`)t`& `#`B `'
`7t==(L`=)`8 `#t,"now"`'
`!st=G.st[i]
`7st~`C`8 `#t,st `'
`7I.isPassed(i)`8 `#t,"passed"`'
`!`6=I.deferred(i)
`7`6`& `#t,"`J",`6 `'
`!q=I.blockedBy(i)
`7q`& `#t,"blocked",q `'
`7i<c `3I.aside(i)`8 `#t,"`/ped"`'
`7i>=`[ `(i<=last`&
f`3k=1,n do
`7c`A[k]==i`& `#t,"can"`'
`'
`'
`#t,"open"
`'
`" M.`Fs(from,to,`;)
f`3i=from,to do
`!k=(i-from)*3
`;[k+1],`;[k+2],`;[k+3]=M.`F(i)
`'
`#`;
`'
`!`" groups()
`!`;,by={},{}
`!G,c`4
`!`V=State.position()
`!back=`$`-.back`_{}
`!`" add(t,open,e)
`!k=L`](t)
`!`F=by[k]
`)`F`&
`F={key=k,`T=0,at=#`;+1}
by[k]=`F
`'
`0`T=`0`T+1
`7open `(`D`0task`&
`0task=t
`0`S=`Uk)`c`5"`(`*Name(k,e)`3L.`S(t)
`0guide=e `(e.title `3`B
`0ab`Aoned=`$ab`Aoned[k]==`9
`0back=back[k]==`9
`0yards=Geo.distance(`V,t[T.MAP],t[T.X],t[T.Y])
`;[#`;+1]=`F
`'
`'
f`3_,e`%I.left`X
`!t=e.task
`7P.status(t)=`C`A(`$`1[L`](t)]`30)==0`& add(t,L.leftOpen(t),e)`'
`'
`!`/ped=`$`/ped
f`3i,t`%G `(G`>`_{}`X
if(i<c `3`/ped[markOf(t)])`(G.st[i]=`C`(`DI.isPassed(i)`(`DI.deferred(i)
`(t~=P`=`8
add(t,L.isBehind(G,i,c))
`'
`'
f`3_,`F`%`;`X
`0minutes=`0yards `(math.ceil(`0yards/420+`0`T)`3`B
`'
`#`;
`'
`" M.`N(max)
`!all,`;=groups(),{}
f`3k=#all,math.max(1,#all-(max `33)+1),-1 do `;[#`;+1]=all[k]`'
`#`;,#all
`'
`" M.`-()
`!cu=`$`-
`)`Zon`& `#`B `'
`!`;={}
f`3_,`F`%groups()`X
`7`0key==`Zpick`&
`H`;,1,`F)
else`7not(`Z`/ `(`Z`/[`0key])`8
`;[#`;+1]=`F
`'
`'
`#`;
`'
`" M.`1()
`!`;={}
f`3q,`6 in pairs(`$`1`X
`7`6>0`&
`!`S=`*Name(q)
f`3_,e`%I.left`X
`7e.`*s[q]`8 `S=`*Name(q,e)`'
`'
`;[#`;+1]={`*=q,`S=`S,`6=`6}
`'
`'
`a.sort(`;,`"(a,b)`#a.`6<b.`6`_(a.`6==b.`6 `(a.`*<b.`*)`')
`#`;
`'
`" M.talk()
`!G`\`.`4
`!who=npc()
`)G `3`Dwho`& `#`B `'
`!`;={npc=who,`P={},turnin={},`J={},other={}}
`!here=(G.r`;e.npcs`_""):match("`Qwho .."([at][at%d]*) ")or""
f`3kind,id in here:gmatch("([at])(%d+)"`X
`!q=to`5(id)
`)`K(kind:upper(),q)`8
`!to="`J"
f`3i=`. do
f`3_,a`%G`>[i][`L]`X
`7a[1]==kind:upper()`(a[2]==q `(G.st[i]=`C`8 to=`Oa"`A"`P"or"turnin"`'
`'
`'
`!k=G.slot[q]
`7k `(G.info[k]%1048576>0`& `H`;[to],`*Name(q))`'
`'
`'
`!list=C_GossipInfo `(`?C_GossipInfo.GetAvailableQuests)
f`3_,o`%`Ulist)`c`a"`(list`_{}`X
`!q,title=o.`*ID,o.title
`)`^isSecret(q)`(`D`^isSecret(title)`(`Uq)`c`5"`(`DG.r`;e.`*s[q]`8
`H`;.other,`Utitle)`cstring"`(title`_("`*`Qq))
`'
`'
`#`;
`'
`!`" `Rk)
`!cu=`$`-
`2`-"},`"()
`G=`9,k
`7`Z`/ `(k`& `Z`/[k]=`B `'
`')
`'
`" M.go(x)
`!G,c,`@,`.`4
`)G`& `#`I `'
`7`Ux)`c`5"`8
`!q=x
if(`$`1[q]`30)>0`& `$`1[q]=0 `'
`M`9)
G,c,`@,`.`4
f`3i,t`%G`>`X
f`3_,a`%t[`L]`X
`!k,id,objective=`*Of(a)
`7k `(id==q `(`D`K(k,id,objective)`(G.st[i]=`C`(`DI.blockedBy(i)`8 `#M.go(t)`'
`'
`'
`Rq)
`#`9
`'
`7x`]`&
`Rx`])
`#`9
`'
`7P.status(x)~`C`8 `#`I `'
`!i=indexOf(x)
f`3_,a`%x[`L]`X
`!k,q=`*Of(a)
`7k `A(`$`1[q]`30)>0`& `$`1[q]=0 `'
`'
`)i `3L.isBehind(G,i,c)`3i<c`&
`RL`](x))
else`7`@ `(i>=`[ `(i<=last`&
`$`-.on=`B
`b`B,`"()
`$`/ped[markOf(x)]=`B
`M`9)
L.pick=i
`')
else
`!`Y=`$`:
`$`-.on=`B
`2go",`:=`Y},P.jump,i)
`'
`#`9
`'
`" M.`/()
`!G,_,`@`\_,_,at`4
`!t,held=L`=
`!cu,`Y=`$`-,`$`:
`)G `3held`&
`#`I
else`7`Zon `(t `(`Dat`&
`!k=L`](t)
`2`/`*",key=k},`"()
`Z`/=`Z`/`_{}
`Z`/[k],`Zpick=`9,`B
`')
else`7`$re`P`&
`b`B,P.`/)
else`7t `(`@`&
`!mark=markOf(t)
`2`/",mark=mark,`:=`Y},`"()
`$`/ped[mark]=`9
`M`9)
`')
else`)P.finished()`(`DP.isWaiting()`8
`2`/",`:=`Y},P.jump,#G`>+1)
else
`#`I
`'
`#`9
`'
`" M.stop()
`!cu=`$`-
`b`B,`"()`G,`Z`/=`B,`B,`B `')
`'
`" M.tick(t,done)
t=t`_(L`=)
`)t`& `#`I `'
`2tick",tasks={t},`:=`$`:},P.tick,t,done~=`I)
`#`9
`'
`" M.undo()
`!c=L.`E
`)c`& `#`I `'
L.`E=`B
`b`B,`"()
`!cu=`$`-
`7c.`O`-"`8
`G=`B,`B
else`7c.`O`/`*"`8
`Zon=`9
`Z`/[c`]]=`B
else`7c`>`&
f`3_,t`%c`>`X
`!o=`$ticks[t[STEP]]
P.undo(t,c.`:,c.`Oauto"`(not(`Uo)`c`a"`(o[t[IDX]]))
`'
else
`7c.mark`& `$`/ped[c.mark]=`B `'
P.back(c.`:)
`'
`')
`#`9
`'
`!`" far(`F)
return(`0yards `A(", %d yd`<`0yards)or"")..(`0minutes `A(", ab`; %d min`<`0minutes)or"")
`'
`!`" `@()`#`^UI `(`^UI.`@ `'
`!`" say(always)
`7`@()`(always~=`9`& `#`'
`!t,held,why=L`=
`)t`&
`7P.loading()`8 `#`+"loading the next guide.")`'
`#`+P.finished()`A"the r`;e here is finished."or"everything left here needs a `* you `/ped. /fg `/ goes on with the next guide.")
`'
`+(held `A"done: "`3why`c`-"`A"catching up: "or"").. t[TEXT])
`!_`\_`\n`4
`7why~="`-"`(n>1`& `+" `Qn .." stops of this step can be done now; this one is the nearest.")`'
`'
`!comm`As={}
`"`,next()say(`9)`'
`"`,`N`W
`!`Fs,all=M.`N(to`5`W`310)
`7all==0`& `+"nothing is `N you.")`'
f`3k,`F`%`Fs`X
`+("  %d. %s%s: %d %s%s%s`<k,`0`S,`0ab`Aoned `A" (ab`Aoned)"`3`0back `A" (fits you now)"or"",
`0`T,`0`T==1 `A"step"or"`T",far(`F),`0guide `A",`Q`0guide`_""))
`'
if#`Fs>0`& `+"/fg go <`5> catches up, starting there.")`'
f`3_,p`%M.`1()`X `+("  `J: %s, needs `6 %d`<p.`S,p.`6))`'
`'
`"`,go`W
`!`F=M.`N(10)[to`5`W`31]
`)`F`& `#`+"/fg `N shows what you `/ped, /fg go <`5> goes there.")`'
M.go(`F)
say()
`'
`"`,stop()
M.stop()
say()
`'
`"`,list()
`!G`\`.`4
f`3i=`[,G `(last `30 do
`!t,st,x=M.`F(i)
`+("  %s%s: %s`<({can="can be done now",na="`Dneeded",passed="no longer needed",blocked="needs a `* `[",open="to do"})[st]`3st,
st`c`J"`A" (`6`Qx ..")"or"",t[TEXT]:match("^[^\n]*")))
`'
`'
`"`,here()
`!talk=M.talk()
`)talk`& `#`+"talk to somebody `[.")`'
`!any=`I
f`3_,k`%{"turnin","`P","`J","other"}`X
if#talk[k]>0`&
any=`9
`+({turnin="turn in",`P="`P",`J="`J",other="`Don the r`;e"})[k]..":`Q`a.concat(talk[k],", "))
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
`" M.comm`A(`S,rest)comm`As[`S]`W`'
]==]
