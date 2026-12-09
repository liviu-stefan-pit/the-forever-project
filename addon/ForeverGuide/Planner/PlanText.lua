-- Generated from Plan.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.planText = [==[
local 
 in ipairs(
then return 
and 
function 
end
or 
tasks[
return 
[ACTIONS]
then
,q,objective
postponed
if 
first
places
NS.char.
:find("
skipped
=questOf(a
not 
match("
[STEP]
satisfied
actions
or{})do
G.route.
level
north,west
yards(i,
nil
t[T.
false
kind=="C"
NS.Geo.
last
name
[i]
flags
isBehind
leftOpen
stop
text
true
)do
 do
M.ordered(
[TEXT]
a[1]==
join
need
quests
tasks,
vector
code(q)
nextOne
other
party
="number"
=I.cursorIndex()
{},{},{}
kind
 and
objective
NS.
`
`!NS=ForeverGuideNS
`.`bplanText `$loadstring `$`5`bcompiling `#`&
`!L,P,T=`bPlanner,`bProgress,`bRoute.T
`!I=P.inner
`!STEP,IDX,ACTIONS,TEXT=T.STEP,T.IDX,T.ACTIONS,T.TEXT
`!questOf,`8,code=I.questOf,I.`8,I.code
`!M={}
`bPlannerPlan.Planner=M
`%M.`E(t)
`!line=t`P:`6^[^\n]*")or""
`!`E=line:`6^(.-) %(")`'line
`E=`E:`6^(.-):")`'`E
if#`E>40 `+ `E=`E:`6^(.+) ")`$`E:sub(1,40):`6^(.+) ")`'`E:sub(1,40)`&
`)`E
`&
`!FREE="ATCIHFRVL"
`!WORDS={"[Aa]fter","[Tt]hen","[Bb]efore","[Ll]ast","`/","[Oo]nce","[Uu]ntil"}
`%`O`K)
f`'k=1,#WORDS`N
`.`K`2%f[%a]".. WORDS[k].."%f[%A]")`#`L `&
`&
`)`A
`&
`!`%placeOf(G,i,`/)
`!t=G.`(i]
`!`K,`9,head=t`P,t`*,`;steps[t`7]
`.`5`@X]`'`5`9[1]or(head `$head.`G `$head.`G`2[AS]"))`#1 `&
f`'k=1,#`9`N
`.`5FREE:find(`9[k][1],1,`L)`#1 `&
`&
`.`O`K)`#1 `&
`.i>`/ `$G.`(i-1]`P==`K `#2 `&
`)0
`&
`%M.prepare(G,shown,was,`/,`D,order)
`!`Uid,`3=G.`UG.`(shown]`7,`1`3
`.next(`3)~=`? `+
`!c`\
f`'i=`/,was==G `$`D `'0`N
`.i<c `+ `3[`(i]`7.."#".. `(i][IDX]]=`? `&
`&
`.was `$was~=G `+ `1`3={}`&
`&
`!people=`A
`/,`D=shown,shown
while `(`/-1]`$`(`/-1]`7==id`N `/=`/-1 `&
while `(`D+1]`$`(`D+1]`7==id`N `D=`D+1 `&
f`'i=`/,`D`N
order[i-`/+1]=placeOf(G,i,`/)
f`'_,a`"`(i]`*`M people=people `'`Q"A"`'`Q"T"`&
`&
`)`/,`D,people
`&
`%M.hard(G,t)
`!`9=t`*
f`'k=1,#`9`N
`!`^`,`4ctions[k])
`.`B`$`5`8(`^`,)`$`1`-[q]~=0 `+
`!m,`<=`;`T[q],G.`<
`!base=m `$m[1]`'`?
`!how=`W%4>=2 `$C_PlayerInfo `$`bState.read(C_PlayerInfo.GetContentDifficultyQuestForPlayer,q)`'`?
`.type(how)~`[`+
how=base`_(base-`<>=5 `$4 `'base-`<>=3 `$3)`'0
`&
`!head,sim=`;steps[t`7],`@SIM]`$math.floor(`@SIM])-1
`!`G=head `$head.`G or""
`!`Z=`bState.read(GetNumGroupMembers)
`Z=type(`Z)=`[`$`Z>=2
`.how>=3 `$not(sim `$`<>=sim)`$`5`G`2D")`$not((how==3 `'`Z)`$`G`2E"))
`$not(how==3 `$`Z)`+
`!`S=base `$base-(`G`2E")`$4 `'2)`'`<+1
`.sim `$sim<`S `+ `S=sim `&
`)`S>`< `$`S `'`<+1,q,m `$m[3]
`&
`&
`&
`&
`!NEAR,ROOM,MOST,EXACT=75,250,5,7
`!`%loose(t)
`!`K,any=t`P:lower(),`?
`.`@KIND]~=2 `'`Ot`P)`'`K`2escort")`#`? `&
f`'_,a`"t`*`M
`!`^,q`4)
`.`B`$`W%4>=2 `+ any=`L else`.a[1]~="M"`$a[1]~="U"`#`? `&
`&
`)any`_((`K`2inside")`'`K`2%f[%a]caves?%f[%A]")`'`K`2tunnel"))`$2 `'1)
`&
`!`%reach(G,t,`=)
`!far,rect,areas=NEAR,`Crect(`@MAP]),`;areas
f`'_,a`"areas `$rect `$t`*`:
`!`^`,`4)
f`'o,list in(`B`$areas or""):g`6 ".. tostring(q).."%.(%d+):([%d,;]+)"`M
f`'x,y,r in list:g`6(%d+),(%d+),(%d+)"`M
`!n,w=`Cworld(`@MAP],x/10,y/10)
`.n`_(`5`a `'tonumber(o)==`a `'o=="0")`+
far=math.max(far,`C`V(`=,n,w)+rect[3]*r/1000)
`&
`&
`&
`&
`)math.min(far,ROOM)
`&
`%M.solve(G,`/,`D,cand,n,wait,nw,order)
`!`Uworld,`V,huge=G.`U`Cworld,`C`V,math.huge
`!on,set,`T,N,W,here=`],{},{},`?
f`'k=1,n`N on[cand[k]]=1 `&
f`'k=1,nw`N on[wait[k]]=2 `&
f`'i=`/,`D`N
`!t=`(i]
`.on`F`+
`!`=,instance=world(`@MAP],`@X],`@Y])
`.`5north or(here `$instance~=here)`#`? `&
set[#set+1],N`F,W`F,here=i,`=,instance
f`'_,a`"t`*`M
`!`^,q`4)
`.`B`+ `T[q]=`L `&
`&
`&
`&
`!`%`>j)return(`V(N`F,W`F,N[j],W[j]))`&
`!`%has(t,`^,q)
f`'_,a`"t`*`M
`.`Q`^`_(`5q `'a[2]==q)`#`L `&
`&
`&
`!before={}
f`'_,i`"set`M
`!t,pre=`(i],{}
f`'_,j`"set`M
`!u=`(j]
`!by=j==i-1 `$order[i-`/+1]==2
`'j~=i `$has(u,"T")`$has(t,"A")`$`5has(t,"T")`$`>j)<5
f`'_,d`"j<i `$`@DEPS]`: by=by `'u[IDX]==d `&
f`'_,a`"j~=i `$u`*`:
`!m=`Q"T"`$`;`T[a[2]]
by=by `'m `$m[7]`$has(t,"A",m[7])
`&
`.by `+ pre[#pre+1]=j `&
`&
before`F=pre
`.on`F==2 `$`5pre[1]`+ on`F=`? `&
`&
`!`0,of,R=`]
f`'_,i`"set`M
`!side,`R=on`F==1 `$loose(`(i]),`?
`.side `+
R`F=reach(G,`(i],N`F,W`F)
f`'_,p`"`0`M
`!ok,near=p.side==side`_#p<MOST,`A
f`'_,j`"ok `$p `:
ok,near=ok `$`>j)<=ROOM,near `'`>j)<=R`F+R[j]
`&
`R=`R `'ok `$near `$p
`&
`&
`.on`F`$`5`R `+
`R={side=side}
`0[#`0+1]=`R
`&
`.on`F`+ `R[#`R+1],of`F=i,`R `&
`&
`!m,`J,`X,top=#`0,`?,`?,set[#set]`'0
`.m>EXACT `#`? `&
f`'k=top+1,math.min(#`Utop+80`M
`!t=`(k]
f`'_,a`"`@X]`$t`*`:
`.`Q"T"`$`T[a[2]]`+ `J=`J `'k `&
`&
`.`J `+ break `&
`.`@X]`$G.st[k]=="open"`+ `X=`X `'k `&
`&
`J=`(`J `'`X `'0]
`!sN,sW,sI
`.`J `+ sN,sW,sI=world(`J[T.MAP],`J[T.X],`J[T.Y])`&
`!bit,pre,f,nx=`],{}
f`'a=1,m`N bit[a],pre[a],`0[a].k=2^(a-1),{},a `&
f`'a=1,m`N
f`'_,i`"`0[a]`M
f`'_,j`"before`F`M
`.of[j]`$of[j]~=`0[a]`+ pre[a][#pre[a]+1]=of[j].k `&
`&
`&
`&
`!`%holds(S,a)`)S%(2*bit[a])>=bit[a]`&
f`'S=1,2^m-1`N
f`'a=1,m`N
`!ok,rest,best,by,i=holds(S,a),S-bit[a],huge,`?,`0[a][1]
f`'_,b`"ok `$pre[a]`: ok=ok `$`5holds(S,b)`&
`.ok `$rest==0 `+ best=sN `$sI==here `$`V(N`F,W`F,sN,sW)`'0 `&
f`'b=1,ok `$rest>0 `$m `'0`N
`!v=holds(rest,b)`$f[rest*m+b]
v=v `$v+`>`0[b][1])
`.v `$v<best `+ best,by=v,b `&
`&
`.best<huge `+ f[S*m+a],nx[S*m+a]=best,by `&
`&
`&
`!full,any=2^m-1,`A
f`'a,p`"`0`M
`!S,x=full,a
p.rest,p.free,p.seq,p.side,p.k=f[full*m+a]`'huge,f[full*m+a]`$on[p[1]]==1,{},`?,`?
any=any `'p.free
while p.free `$nx[S*m+x]do
S,x=S-bit[x],nx[S*m+x]
p.seq[#p.seq+1]=`0[x]
`&
`&
`)any `$`0 `'`?
`&
`!`%key(t)
f`'_,a`"t`*`M
`!k`,`4)
`.k `$`5`8(k`,)`#q `&
`&
`)t`7
`&
M.key=key
`!`%`H(G,i,c)
`.G.st`F~="open"`'I.isPassed(i)`'I.blockedBy(i)`'I.isTravel(G,i)`#`A `&
`.i<c `#`L `&
`!t,`3=G.`(i],`1`3
`)next(`3)~=`? `$`3[t`7.."#".. t[IDX]]==`L
`&
M.`H=`H
`!`%`I(t)
`.P.status(t)~="open"`#`A `&
f`'_,a`"t`*`M
`!k`,`4)
`.k `$`5`8(k`,)and((k~="A"`$`W%4<2)or(`1`-[q]`'0)>0)`+
`)`A
`&
`&
`)`L
`&
M.`I=`I
`%M.nextBehind(pick)
`!G=L.at()
`!skip=`1catchup.skip or{}
`!c,`Y,at`\,`?,`?
f`'_,e`"I.left`M
`.`5e.travel `$`I(e.task)`+
`!k=key(e.task)
`.k==pick `#e.task `&
`.`5skip[k]`+ `Y=`Y `'e.task `&
`&
`&
f`'i=1,#G.tasks`N
`.`H(G,i,c)`+
`!k=key(G.`(i])
`.k==pick `#G.`(i],i `&
`.`5`Y `$`5skip[k]`+ `Y,at=G.`(i],i `&
`&
`&
`)`Y,at
`&
`%M.returns(G)
`!`-,again=`1`-,`A
f`'q,`S in next,`-`N
`.type(`S)~`[`+
`-[q]=`?
else`.`S>0 `+
`!c,m=`W,I.meta(q)
`.c%2==1 `'c%8>=4 `+
`-[q]=`?
else`.G.`<>=`S `+
`-[q],again=`?,`L
`!cu=`1catchup
cu.back=cu.back or{}
cu.back[q]=`L
L.tell("back",m `$m[3]`'q)
`&
`&
`&
`)again
`&
]==]
