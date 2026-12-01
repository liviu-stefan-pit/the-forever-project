-- Generated from Suggest.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.suggestText = [==[
local 
then return 
function 
State.
 and 
level
end
chain
 in ipairs(
route
return
NS.data.
if not 
start
then
string.format("
=true
before
dungeon
or 
list
guide
 NS.char.declined
indexOf
pack(
other
ownGuides
 in pairs(
lines
if 
".. 
total
withdraw
{kind="
not 
done
seen
",key="
and
+ev[id].
,rank=
Route
id)
text=why ..".
)do
quests
nil
)=="number"
ahead
found
NS.
 in 
[id]
`
`!NS=ForeverGuideNS
`>`SsuggestText`%loadstring`%`C`Scompiling `"`'
`!State,P,`J=`SState,`SProgress,`S`J
`!T=`J.T
`!M=`SSuggest
`!floor=math.floor
`!FEW=2
`!LOST=5
`!STRANGE=2
`!`#quest(q)
`!Q=C_QuestLog
`>type(Q)~="table"`"`O `'
`>`$read(Q.IsQuestFlaggedCompleted,q)=`1 `/ `+"`D"`'
`!i=`$read(Q.GetLogIndexForQuestID,q)
`+ type(i`P`G i>0 `G"log"`4`O
`'
`!WAIT={"GOSSIP_CLOSED","QUEST_FINISHED","MERCHANT_CLOSED","TRAINER_CLOSED","TAXIMAP_CLOSED",
"PLAYER_ALIVE","PLAYER_UNGHOST"}
`!`#busy()
`+ `$combat()`4`$read(UnitIsDeadOrGhost,"player")=`1
`4`$read(UnitExists,"npc")=`1 `4`$read(UnitExists,"questnpc")=`1
`'
`!`#watch(on)
`>`$watching==on `"`'
`$watching=on
f`4_,event`)WAIT`M(on`%`Son `4`Soff)(event,`$look)`'
`'
`!`#present()
`!s,wait=`$p`'ing,false
`>s`%`C`$`E `/
wait=busy()
`>wait`%`$combat()`/ `$want`1 `'
`-wait`%`CP.loading()`/
`$`E`1
`>s.who `/ M.fill(s)`'
`>`$`5ener `/ `Ssafe(`$`5ener,s)else M.say(s)`'
`'
`'
watch(wait)
`'
`!`#`A()
`!`E=`$`E
`-`$p`'ing `"`'
`$p`'ing,`$`E=`O,`O
watch(false)
`>`E`%`$`5ener `/ `Ssafe(`$`5ener,`O)`'
`'
`!`#offer(s)
`!now=`$p`'ing
if`7[s.key]or(now `G(now.rank<s.rank `4now.key==s.key))`"`'
`A()
`$p`'ing=s
present()
`'
M.offer,M.`A=offer,`A
`!`#`(s()`+ `,`(s `'
`!`#`9`K`+ `,packs`U`'
`!`#label(`K`+ `0%s %d-%d",`9`K[1],`9`K[2],`9`K[3])`'
`!`#`8(`(,`K
f`4i,x`)`( or{}`M
`>x==id `"i `'
`'
`'
`#M.evidence()
`!out,n={},0
f`4id`<`,packs`M
`!e={`D=0,log=0,`@=0}
f`4q in(`,markers`%`,markers`Uor""):gmatch("%d+"`M
`!is=quest(tonumber(q))
e.`@=e.`@+1
`>is `/ e[is],n=e[is]+1,n+1 `'
`'
out`U=e
`'
`+ out,n
`'
`!`#`;(`.)
`!out={}
f`4_,id`)`(s()[`.]`M
`!shared=false
f`4`:,`(`<`(s()`M
`>`:~=`.`%`8(`(,`K`/ shared`1 `'
`'
`-shared `/ out[#out+1]=id `'
`'
`+ out
`'
`!`#played(`.,ev)
`!`D,`@,any=0,0,0
f`4_,id`)`;(`.)`M
`D,`@,any=`D`H`D,`@`H`@,any`H`D`Hlog
`'
`+ `D,`@,any
`'
`#M.`6ForLevel(`(,`&)
`>`,top`%`&>=`,top`%`,h`Goff `"`,h`Goff `'
`!whole`1
f`4_,id`)`(`M
`-`9`K[8]`/ whole=false `'
`'
`-whole `/
f`4_,id`)`(`M
`>`&<`9`K[3]`"id `'
`'
`+ `([#`(]
`'
`!pick=`([1]
f`4i,id`)`(`M
`>floor(`9`K[8])>`& `/ break `'
`!joins,own=false,i>1`%`([i-1]`4`O
f`4_,`:`<`(s()`M
`!at=`8(`:,`K
`>at`%`:[at-1]~=own `/ joins`1 `'
`'
`>not(joins`%own`%`&<`9own)[3])`/ pick=id `'
`'
`+ pick
`'
`#M.`6(`.,`&,ev)
`!`(=`(s()[`.]
`!id=M.`6ForLevel(`(,`&)
`!at=`8(`(,`K
`-at `"id,"`&"`'
f`4i=#`(,at+1,-1 do
`>ev[`([i]].`D>=FEW `"`([i],"`N"`'
`'
`!e,`2=ev`U,`([at-1]
`>e.`@>0`%e.`D==e.`@`%`([at+1]`"`([at+1],"`N"`'
`!any=0
f`4_,x`)`(`M any=any+ev[x].`D+ev[x].log `'
`!b=`2`%ev[`2]
`>b`%any>0`%e.`D<FEW`%b.`D*2<b.`@`%`&<=`9`2)[3]`/
`+ `2,"open"
`'
`+ id,"`&"
`'
M.played,M.label,M.`8,M.`;=played,label,`8,`;
`!`#names(`5)
`!out={}
f`4i=1,math.min(#`5,LOST`M out[i]=`5[i]`'
`+ table.concat(out,", ")..(#`5>LOST `G"`%"..#`5-LOST .." more"or"")
`'
`!`#greyAt(`&)
`!range=`$read(UnitQuestTrivialLevelRange,"player")
`>type(range`P`"`&-range-1 `'
`>`&<=5 `"0 `'
`+ `&-5-floor(`&/10)
`'
`!`#rest(`*,`&)
`!`5,`E,grey,limit={},{},0,greyAt(`&)
`!c=`Schar.cursor
`!from=c`%`Cc.finished`%`J.locate(`*,c.step,c.idx)or#`*.tasks+1
f`4i=from,#`*.tasks do
`!t=`*.tasks[i]
f`4_,a`)t[T.ACTIONS]`M
`!q,meta=a[1]=="T"`G a[2],a[1]=="T"`G `*.`N[a[2]]
`>q`%`C`E[q]`G meta`%P.status(t)=="open"`G quest(q)~="`D"`/
`E[q]`1
`5[#`5+1]=meta[3]or("quest `?q)
`>meta[1]`G meta[1]<=limit `/ grey=grey+1 `'
`'
`'
`'
`+ `5,grey
`'
`!`#`Q(`*,`&,`.,ev)
`!`5,grey=rest(`*,`&)
`!far=`&>=`9`*.`K[3]+2
`-far`%not(#`5>=3`%grey*2>#`5)`"`O `'
`!`(=`(s()[`.]
`!id=M.`6ForLevel(`(,`&)
`!`==#`5>0 `G{"You would leave behind: `?names(`5).."."}`4`O
`!why=far`%`0you are %d, %s `'s at %d",`&,`*.title,`9`*.`K[3])
`4`0%d of the %d `N left`T%s are grey",grey,#`5,`*.title)
`>id==`,h`Goff `4`&>=`,top `/
`+`B`'`F`'"`I0,url=P.h`GoffURL(),`==`=,
`L The `* `'s at `?`,top ..". The website: `?P.h`GoffURL()}
`'
`!at,now=`8(`(,`K,`8(`(,`*.`K
`-at `4`Cnow `4at<now `"`O `'
`>at==now `/
`+`B`Q`F`Q:`?id ..":`?`&`I3,`6=id,`.=`.,`==`=,choose`1,
`L Go on at the steps f`4`& `?`& .."?",act={`6=id}}
`'
`+`B`Q`F`Q:`?`*.id ..">`?id`I3,`6=id,`.=`.,`==`=,choose`1,
`L Move on to `?label(`K.."?",act={`6=id}}
`'
`!`#below(`*,`&,`.)
`!need=`9`*.`K[2]
`!`(=`(s()[`.]
`!`2=`([(`8(`(,`*.`K`41)-1]
`>`&>=need `4`C`2 `"`O `'
`!`5,grind,`E={},`O,{}
f`4_,l`)P.left()`M
`>l.pack==`2 `/
f`4q,m`<l.`N`M
`-`E[q]`G quest(q)~="`D"`/
`E[q]`1
`5[#`5+1]=m[3]or("quest `?q)
`'
`'
f`4_,a`)l.task[T.ACTIONS]`M
`>a[1]=="X"`/ grind=grind `4l.task[T.TEXT]`'
`'
`'
`'
table.sort(`5)
`!`=={}
if#`5>0 `/ `=[1]="Open`T`?`9`2)[1]..": `?names(`5).."."`'
`=[#`=+1]=grind or("Or grind to `& `?need .." where you are.")
`+`Bbelow`Fbelow:`?`*.id`I3,`6=`2,`.=`.,`==`=,choose`1,
text=`0%s is f`4`& %d, you are %d. Finish %s first?",`*.title,need,`&,`9`2)[1]),
act={`6=`2,how="open"}}
`'
`!`#zone(`*,`&,`.,ev)
if#`;(`.)==0 `4`9`*.`K[2]>=12 `"`O `'
`-`8(`;(`.),`*.`K`"`O `'
f`4`:`<`(s()`M
`>`:~=`.`%not`7["zone:`?`:]`/
`!logged=0
f`4_,id`)`;(`:)`M logged=logged`Hlog `'
`!strange=`$`:s`%`$`:s[`:]`40
`>strange>=STRANGE `4logged>=STRANGE `/
`!id=M.`6(`:,`&,ev)
`>id==`,h`Goff `"`O `'
`+`Bzone`Fzone:`?`:`I2,`6=id,`.=`:,choose`1,
text=`0you take `N`T%s. Follow %s instead of %s?",`9`:)[1],label(`K,`*.title),
act={`6=id}}
`'
`'
`'
`'
`!`#`3Steps(`*,`&)
`!id,fits
`-`Schar.`3s `/
f`4_,head`<`*.steps`M
`!x=head.`3
`!d=x`%`,`3s[x]
`>d`%d[2]`G `J.flag(head,"D")`/
`!here=`&>=d[2]`G `&<=d[3]
`-id or(here`%`Cfits)or(here==fits`%x<`K`/ id,fits=x,here `'
`'
`'
`'
`!want=id~=`O
`>want~=(`$roster=`1)`/
`$roster=want;
(want`%`Son `4`Soff)("GROUP_ROSTER_UPDATE",`$group)
`'
`-id `"`O `'
`!n=`$read(GetNumGroupMembers)
`!party=type(n`P`G n>=3
`-party`%`Cfits `"`O `'
`!d=`,`3s`U
`+`B`3",key=(party `G"party:"or"`3:").. id`I4,`3=id,act={`3s`1},
text=(party `G"you are`Ta party. "or"").. `0%s (%d-%d) is`Tthis `6. Show the `3 steps?",d[1],d[2],d[3])}
`'
`!`#arrived(`*)
`!t=P.current()
`-`$`2 `4`J.next(`$`2)~=`*.id `4`Ct `4`C`J.flag(`*.steps[t[T.STEP]],"A")`"`O `'
`+`Bnext`Fnext:`?`*.id`I5,`6=`*.id,task=t,
text="next: `?label(`*.`K..".",`=={t[T.TEXT]}}
`'
`!OWN={zone`1,`Q`1,below`1,`3`1}
`#M.check(asked)
`>asked `/`7={}`'
`!`*,`&=P.`*(),`$`&()
`!now,`E=`$suggestion()
`-`* `4`C`& `4P.isWaiting()`4P.loading()`"now `'
`>now`%`E `G(now.kind=="first"`4now.kind=="guess")`G now.`6~=`*.id`%`Cnow.act.`6 `/
`A()
now=`O
`'
`!`.,ev=`J.`.(`J.character()),(M.evidence())
`!`R
f`4_,row`){zone,below,`Q,`3Steps,arrived}`M
`!s=`.`%row(`*,`&,`.,ev)
`>s`%`C`R`%not`7[s.key]`/ `R=s `'
`'
`$`2=`O
`>now`%OWN[now.kind]`G(`C`R `4`R.key~=now.key)`/ `A()`'
`>`R `/ offer(`R)`'
`+(`$suggestion())
`'
`#M.look()
M.check()
present()
`'
]==]
