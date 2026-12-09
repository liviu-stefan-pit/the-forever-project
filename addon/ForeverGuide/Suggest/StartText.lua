-- Generated from Start.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.startText = [==[
local 
return 
function 
start
then
State.
end
 in ipairs(
Route.character()
if not 
and 
NS.data.
level
NS.char
guide
if 
true
or 
false
route
NS.msg(
found
Route.
="table"
chains()
quests
S.offer(firstCard(
saveCursor
suggestion
,how,id,ev,n
S.withdraw()
place
not 
and
how=="
nextId
type(
step
best
.tasks
activate
after
before
g,why=need(id,
word
=S.evidence()
 ".. 
packs[id]
char
cursor
NS.isSecret(
zone
=nil
M.options()
,how
=="
return
NS.
`
`!NS=ForeverGuideNS
`0`Z`$Text `+loadstring `+`A`Zcompiling `% `"`'
`!State,P,Route=`ZState,`ZProgress,`ZRoute
`!T=`7T
`!S=`ZSuggest
`!M=`ZSuggestStart
`!floor=math.floor
`!STRANGE=2
`!RECHECK={3,10,30}
`!`#`9`"`,chains `'
`!`#pack(id)`"`,`P`'
`!`#st`Bing()
`!maps=`,maps
`*maps `2`EC_Map)~`8`% `"nil `'
`!map=`&read(C_Map.GetBestMapForUnit,"player")
f`2_=1,8 do
`0`Emap)~="number"`% `"nil `'
f`2`$,id in pairs(maps)do
`0id==map `% `"`$ `'
`'
`!info=`&read(C_Map.GetMapInfo,map)
map=`Einfo)=`8`+`A`Sinfo.parentMapID)`+info.parentMapID `2nil
`'
`'
M.st`Bing=st`Bing
`#M.say(s)
`5s.text)
f`2_,line`(s.lines or{})do `5" `Oline)`'
`0s.act `% `5"/fg suggest yes `2/fg suggest no."..(s.choose `B" /fg `/ to choose another."or""))`'
`'
`#M.`$(ev)
`!c,`Q=`.,`)
`0c.`$ `+`9[c.`$]`% `"c.`$,"choice"`'
`!`G,most,tie`U,0,`3
f`2`$ in pairs(`9)do
`!_,_,any=S.played(`$,ev)
`0any>most `%
`G,most,tie=`$,any,`3
else`0any==most `+any>0 `%
tie=`1
`'
`'
`0`G `+`Atie `% `"`G,"`:"`'
`!home=`Q.race `+`,`$s[`Q.race]`2nil
`!`-,`T=`&`-()`21,st`Bing()
`0`-<=5 `+`T `+`9[`T]`+home `+`T~=home `% `"`T,"`@"`'
`"home,"race"
`'
`#M.fill(s)
`*s.who `% `"`'
`!`4,t=P.`4(),P.current()
`!`F
`*s.act.`/ `+`4 `+t `%
`!head=`4.`Fs[t[T.STEP]]
`F=head `+`7text(head.heading,`))`2t[T.TEXT]
`F=`F:match("^[^\n]*"):gsub(":$","")
s.task,s.`/=t,`4.id
`'
s.text=s.who .." ->`OS.label(s.`/)..(`F `B",`O`F or"").."."
`'
`#M.flights()
`0`EC_TaxiMap)~`8`% `"`3 `'
`!map=`&read(GetTaxiMapID)
`!nodes=map `+`&read(C_TaxiMap.GetAllTaxiNodes,map)
`0`Enodes)~`8`% `"`3 `'
`!unreachable,any=Enum `+Enum.FlightPathState `+Enum.FlightPath`&Unreachable `22,`3
f`2_,node`(nodes)do
`!name,st=node.name,node.state
`*`Sname)`+`A`Sst)`+`Ename)`Xstring"
`+`Est)`Xnumber"`+st~=unreachable `%
`..flights[name],any=`1,`1
`'
`'
`"any
`'
`!`#who(`$`W,ev)
`!`Q,parts=`),{}
parts[1]=(`Q.race or"?").." "..(`Q.class or"?").." "..(`&`-()or"?")
`!done,total=S.played(`$,ev)
`!`T=pack(`$)[1]
`0`Cchoice"`%
parts[2]="your choice:`O`T
else`0`C`:"`%
parts[2]=done>0 `+string.format("%d of %d key %s `: done",done,total,`T)
or"`: of`O`T .." in your log"
else`0`C`@"`%
parts[2]="you are in`O`T
`'
`"table.concat(parts,", ")
`'
`!`#go(`$,id`W,when,chosen)
`!c=`.
`0`$~=`7`$(`))`%
c[chosen `B"`$"or"detected"]=`$
`*chosen `% c.`$`U `'
`'
`0`&off `%
`&off`U
c.`@={id`W or"`-",when}
`ZbeginRoute()
`"`1
`'
P.configure()
`&`/,`&`K`U,nil
`"P.`@(id`W,when)
`'
`#M.accept()
`!s=`&`=()
`*s `% `"`3 `'
`?
`!act=s.act
`*act `% `"`1 `'
`0act.dungeons `%
`..dungeons=`1
P.configure()
`&`/,`&`K`U,nil
`"P.recompute(`1)`2`1
`'
`0act.`/ `%
`0s.kind`X`T"`% `..`$`U `'
`0s.who `% `..sure=`1 `'
`"go(s.`$,act.`/,act.how)
`'
`"`1
`'
`#M.decline()
`!s=`&`=()
`*s `% `"`3 `'
`..declined[s.key]=`1
`0s.who `% `..sure=`1 `'
`?
`&look()
`"`1
`'
`#`V
`!out,seen={},{}
`!ev`N
`!`$=`7`$(`))`2M.`$(ev)
`!`G=`$ `+S.`/(`$,`&`-()`21,ev)
`!`4=P.`4()
`!`#add(from)
f`2_,id`(`9[from]or{})do
`*seen[id]`%
seen[id]=`1
`!p=pack(id)
out[#out+1]={`/=id,`$=from,title=p[1],`-s={p[2],p[3]},mine=from==`$,
current=`4~`U `+`4.id==id,`G=id==`G}
`'
`'
`'
`0`$ `% add(`$)`'
f`2_,id`(`,order)do add(id)`'
`"out
`'
`#M.choose(id)
`0`&off`Xnone"`% `"`3 `'
f`2_,o`(`V)do
`0o.`/==id `%
`?
`"go(o.`$,id,"`-","asked",`Ao.mine)
`'
`'
`"`3
`'
`#M.strange()
`!at=st`Bing()
`*at `2at==`7`$(`))`% `"`'
`&others=`&others or{}
`&others[at]=(`&others[at]`20)+1
`0`&others[at]>=STRANGE `% `&look()`'
`'
`!comm`Bs={}
`#comm`Bs.suggest(`M)
`!now=`&`=()
`0`M`Xyes"`2`M`Xno"`%
`*now `% `"`5"there is no `=.")`'
`0`M`Xyes"`% M.accept()else M.decline()`'
`"`1
`'
`*`&off `% now=S.check(`1)`'
`0now `%
`&seen=`1
M.fill(now)
`"M.say(now)
`'
`5"nothing to suggest: you are where you should be.")
`"`1
`'
`#comm`Bs.`/(`M)
`!all,`6=`V,{}
`0all[tonumber(`M)]`%
`6[1]=all[tonumber(`M)]
else`0`M~=""`%
f`2_,o`(all)do
`0o.title:lower():find(`M,1,`1)`2o.`/==`M `% `6[#`6+1]=o `'
`'
`'
if#`6==1 `%
`0M.choose(`6[1].`/)`% `"`1 `'
`"`5"that `/ can`Abe followed by this `Qacter.")
`'
`0`M~=""`% `5#`6==0 `B"no `/ is called that."or"more than one `/ is called that:")`'
f`2i,o`(all)do
`!hit=#`6==0
f`2_,f`(`6)do hit=hit `2f==o `'
`0hit `%
`5string.format("  %d. %s %d-%d%s%s",i,o.title,o.`-s[1],o.`-s[2],o.current `B" (here)"or"",
o.`G `B" (fits you)"or""))
`'
`'
`5"/fg `/ <name `2number>")
`'
`#M.comm`B(name,`M)`"comm`Bs[name](`M)`'
`!I=P.inner
`!STEP,ACTIONS,SIM=T.STEP,T.ACTIONS,T.SIM
`!need,`I,`<,questOf,excluded,satisfied=I.need,I.`I,I.`<,I.questOf,I.excluded,I.satisfied
`!`#tally(t)
`!done,open=0,0
f`2_,a`(t[ACTIONS])do
`!k,q,n=questOf(a)
`0k `+`Aexcluded(q)`%
`0satisfied(k,q,n)`% done=done+1 else open=open+1 `'
`'
`'
`"done,open
`'
`!`#frontier(G)
`!`J,`K=0,0
f`2_,t`(G`H)do `J=`J+tally(t)`'
`!`G,`GCost=1,`J
f`2i,t`(G`H)do
`!done,open=tally(t)
`J,`K=`J-done,`K+open
`0`K+`J<`GCost `% `G,`GCost=i+1,`K+`J `'
`'
`"`G
`'
`#M.position()
`!_,`Q,passedOver=I.at()
`!id=`Q.`$
while id do
`!`D=`7next(id)
`0not(`D `B(passedOver[id]`2I.`-()>`,`P[3]))`%
`!`L"need")
`*g `% `"`3,why,id `'
`I(g)
`!i=frontier(g)
`*`D `2i<=#g`H `%
`<(i)
`"`1
`'
passedOver[id]=`1
`'
id=`D
`'
`"`3
`'
`!`#spot(how)
`!G=I.at()
`0`Copen"`%
`!c,i=I.scan(1)
`"i `2c
`'
`!lvl,fresh,low,first=I.`-(),`1,nil,G`H[1]
f`2k=1,#G.`: do
`0G.info[k]%1048576>0 `+I.isTaken(G.code[k])`% fresh=`3 `'
`'
f`2i,t`(G`H)do
`0t[SIM]`+floor(t[SIM])>=lvl-1 `%
low=i
break
`'
`'
`0fresh `+first `+`7flag(G.`4.`Fs[first[STEP]],"A")`B(low==1
`2lvl<=floor(`,packs[G.id][7]`2first[SIM]`20)+1)`% `"1 `'
`"math.max(frontier(G),low `21)
`'
`!`#seekPlace()
`!to=`..`@
`!id=`Eto)=`8`+to[1]
`*id `2`A`,`P`% `"`3 `'
`!`Lto[3]or"need")
`*g `% `"`3,why,id `'
`0I.at()~=g `% `I(g)`'
`<(spot(to[2]))
`"`1
`'
`#M.seek()
`0`..`@ `% `"seekPlace()`'
`!G,`Q=I.at()
`!wanted,id=`..`$Level,`Q.`$
while id do
`!`D,top=`7next(id),`,`P[6]
`*`D `2`Atop `2top>=wanted `%
`!`L"asked")
`*g `% `"`3,why,id `'
`!`6=`A`D `B#g`H+1 `2nil
f`2i,t`(g`H)do
`0t[SIM]`+t[SIM]>=wanted `%
`6=i
break
`'
`'
`0`6 `%
`0G~=g `% `I(g)`'
`<(`6)
`"`1
`'
`'
id=`D
`'
`"`3
`'
`!`#firstCard(`$`>,moves)
`!guess=(`&`-()`21)>=20 `+n==0
`Y{kind=guess `B"guess"or"first",key="first:".. `$ ..":".. id,rank=1,`/=id,`$=`$,
choose=`1,act=moves `B{`/=id}or{},who=who(`$`W,ev),text="",
lines=guess `B{"This is a guess from your `-: none of your finished `: could be `6."}`2nil}
`'
`!`#later(`F)
`!ask=`&ask
`0RECHECK[`F]`% `&`J(RECHECK[`F],function()ask("recheck",`F+1)`')`'
`'
`#M.recheck(`F)
`!ev,n`N
`!`-=`&`-()
`0n==0 `2`A`- `%
later(`F)
`Y
`'
`0`..`$ `% `"`'
`!`$`W=M.`$(ev)
`0how~="`:"`% `"`'
`!`4=P.`4()
`!id=S.`/(`$,`-,ev)
`!now=`&`=()
`0now `+now.kind`Xguess"`2now `+now.kind`Xfirst"`% `?`'
`0id~=`,h`Boff `B(`$~=`7`$(`))or(`4 `+`4.id~=id))`%
`;`$`>,`1))
else
`..sure=`1
`'
`'
`#M.login()
`!c,`-=`.,`&`-()`21
`!`@d=`Ec.`R)=`8`2c.`@~`U `2c.`$Level~`U
`0`&read(UnitFactionGroup,"player")`XAlliance"`%
`&off="none"
S.offer({kind="none",key="none",rank=0,text="there is no `4 f`2the Alliance yet."})
`"`3
else`0`->=`,top `+`A`@d `%
`&off="`'"
S.offer({kind="`'",key="`'",rank=0,url=P.h`BoffURL(),
text="you are `-`O`,top ..", the `4 `'s here. The website:`OP.h`BoffURL()})
`"`3
`'
`!ev,n`N
`!`$`W=M.`$(ev)
`*`$ `% `"`'
`!id,by=S.`/(`$,`-,ev)
`0`C`:"`2`Cchoice"`% c.sure=`1 `'
`0n==0 `+`->1 `% later(1)`'
`0`@d `%
`!`R=`Ec.`R)=`8`+c.`R.pack
`0`C`:"`+`$~=`7`$(`))`+id~=`,h`Boff
`+not(curs`2`+S.indexOf(`9[`$],`R))`%
c.sure`U
`;`$`>,`1))
else`0`C`:"`+`Ac.`$ `B(`Acurs`2`2S.indexOf(`9[`$],`R))`%
c.detected=`$
`'
`Y
`'
`0how~="choice"`% c.detected=`$ `'
`0`-==1 `% `"`'
`0id==`,h`Boff `2`Apack(id)`% `"`'
`*pack(id)[7]`% `"`'
c.`@={id,"`-","need"}
`;`$`>,`3))
`'
]==]
