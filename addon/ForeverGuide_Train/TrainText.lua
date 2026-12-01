-- Generated from Train.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.trainText = [==[
local 
function
then return
and 
end
if not 
then
return 
,"number")
N.spells
plain(
","button","bars
.learned
Trainer
ranks
State.after(
name
or 
if 
type(
false
slot
NS.
 from the spellbook."
 in ipairs(
GetCursorInfo)
[T.ACTIONS][1]
N.waits
GetActionInfo
safe(
)=="table"
,"string")
add("
char.trained
not 
nextLevel
true
 the 
PickupSpell
level
.closed
before
canPlace()
look(
read(
spellIn(
what
[1]
("PLAYER_REGEN_ENABLED",
api(C_Spell,"
State
Enum.SpellBookSpellBank
refresh()
route
visit
bars
N.done
Not now
kind
v.class
,"boolean")
=nil
GetActionBarToggles)
Progress
=="
table
from
 and
number
","
`
`!NS=ForeverGuideNS
`3`7trainText `$loadstring `$`C`7compiling `# `%
`!`S,T=`7`S,`7Route.T
`!read,safe=`S.read,`7safe
`!M=`7`.
`!`" `+v,`[)
`&`7isSecret(v)`$`4v)==`[ `# v `%
`%
`!`" api(space,`1)
`!fn=`4space`?`$space[`1]
`(`4fn)`b`""`$fn `2nil
`%
`!`" rankOf(text)`(to`f((`+text`@or""):match("%d+"))`%
`!`" book()
`!B=C_SpellBook
`!lines,line,item=api(B,"GetNumSpellBookSkillLines"),api(B,"GetSpellBookSkillLineInfo"),api(B,"GetSpellBookItemInfo")
`3not(lines `$line `$item)`# nil `%
`!bank=Enum `$`T `$`T.Player `20
`!out,any={},`5
f`2k=1,`+`>lines)`)`20 do
`!l=`Mline,k)
`!`d=`4l`?`$`+l.itemIndexOffset`)
f`2i=`d `$`d+1 `21,`d `$`d+(`+l.numSpellBookItems`)`20)`20 do
`!s=`Mitem,i,bank)
`!id=`4s`?and(`+s.spellID`)`2`+s.actionID`))
`!`1=id `$`+s.`1`@
`3`1 `$`C`+s.isOffSpec`]`'
out[id]={`1,rankOf(s.subName)`2rankOf(`M`RGetSpellSubtext"),id)),`+s.isPassive`]}
any=`E
`%
`%
`%
`(any `$out `2nil
`%
`!`" highest(all)
`!out={}
f`2id,s in pairs(all)do
`!o=out[s`P]
`&o or(s[2]`20)>(o[2]`20)`' out[s`P]={id,s[2],s[3]}`%
`%
`(out
`%
`!`" `N`6)
`!`[,id=`>`=,`6)
`3`7isSecret(`[)`2`7isSecret(id)`# `5 `%
`3`[=`^ `# nil `%
`(`[`bspell"`$`4id)`b`f"`$id `2`5
`%
`!`" `K
`(`4`=)`b`""`$`4PlaceAction)`b`""`$`4ClearCursor)`b`""
and(`R`G")`2`4`G)`b`"")`$`C`S.combat()
and(`4`:~="`""`2`>`:=`^)
`%
`!`" put(`6,id)
`>`R`G")`2`G,id)
`3`4`:`b`""`$`>`:=`^ `# `5 `%
`>PlaceAction,`6)
`>ClearCursor)
`(`N`6)==id
`%
`!BARS={{61,72},{49,60},{25,36},{37,48}}
`!`" emptySlot()
`!`" `L`d,to)
f`2`6=`d,to do
`!`[=`>`=,`6)
`3`[=`^ `# `6 `%
`%
`%
`!page,bonus=`+`>GetActionBarPage)`)`21,`+`>GetBonusBarOffset)`)`20
`!`6=bonus==0 `$page==1 `$`L1,12)`2nil
`&`6 `$`4`_`b`""`'
`!shown={`>`_}
f`2k,bar`9BARS)do
`&`6`e(`+shown[k]`]`2shown[k]==1)`' `6=`Lbar`P,bar[2])`%
`%
`%
`(`6
`%
`!`" `U
`3`7UI `$`7UI.shown `'
`7UI.`U
`%
`%
`" M.`X(force)
`!N=NS`-
`&N `# `%
`3`S.combat()`'
`&`< `'
`<=`"()
`7off`Q`<)
`<`^
`00.2,`"()`3`7`..`X `' `7`..`X(force)`% `%)
`%
`7on`Q`<)
`%
`(`U
`%
`3force `2`7db.`/~=`5 `'
`!left={}
f`2_,r`9N.`/)do
`!open=`5
f`2`6=1,180 do
`3`N`6)==r[2]`'
`3`K`$put(`6,r`P)`'
`Y[#`Y+1]={`6,r[2],r`P}
N.`1s[r[3]]=`E
else
open=`E
`%
`%
`%
`3open `' left[#left+1]=r `%
`%
N.`/=left
`%
`U
`%
`!`" learned(`J)
`!now=book()
`&now `2`C`J `# `%
`!best,old=highest(now),`J.best
`!N=NS`- or{done={},`1s={},`/={},spells={}}
`!on={}
f`2`6=1,180 do
`!id=`4`=)`b`""`$`N`6)
`3id `' on[id]=`E `%
`%
`!any=`5
f`2`1,s in pairs(best)do
`!o=old[`1]
`&s[3]`$`C`J.all[s`P]`'
`3o `$s[2]`$o[2]`$s[2]>o[2]`'
`!words=`1 .." (rank ".. s[2]..")"
`3on[o`P]`' N.`/[#N.`/+1],any={s`P,o`P,words},`E `%
else`&o `$`Con[s`P]`'
`*[#`*+1],any={s`P,`1},`E
`%
`%
`%
`&any `# `%
`c.sort(`*,`"(a,b)`(a[2]<b[2]`%)
`c.sort(N.`/,`"(a,b)`(a[3]<b[3]`%)
NS`-=N
M.`X()
`%
`" M.undo()
`!N=NS`-
`&N `# `5 `%
`&`K`# `5 `%
`!ok=`E
f`2k=#`Y,1,-1 do
`!d=`Y[k]
`3`Nd`P)==d[3]`$`Cput(d`P,d[2])`' ok=`5 `%
`3ok `' `Y[k]`^ `%
`%
`3ok `' N.`1s={}`%
`(ok
`%
`" M.place(spell)
`!N=NS`-
`&`K`#"`Z: finish`Ffight `$let go of `O is on`Fcursor. Or drag it`8`%
`!`6=emptySlot()
`&`6 `#"There is no free place on`F`X you see."`%
`&put(`6,spell`P)`#"The game does `Callow it. Drag it`8`%
`(M.drop(spell)
`%
`" M.drop(spell)
`!N=NS`-
f`2k=N`e#`* `20,1,-1 do
`3`*[k]==spell `' `c.remove(`*,k)`%
`%
`%
`!`" npc()
`!id=`+`MUnitGUID,"npc")`@
`(id `$to`f((id:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")))
`%
`!`" known(id)
`!`V=`7`a.`V()
f`2_,t`9id `$`V `$`V.tasks or{})do
`!a=t`;
`3a `$a`P`bL"`$a[2]==id `# `E `%
`%
`(`5
`%
`!`" `Lv)
`&v `# `%
`!count,`[=`+`MGetNum`.Services)`)`20,`+`Mapi(C_`.,"Get`.Type"))`)
if(`[ `$`[~=0)`2`MIsTradeskill`.)==`E `'
`\=`5
return
`%
`3known(v.npc)`' `\=`E `%
`!`H,`D=`S.`H()`20,nil
f`2i=1,count do
`!`1,`O,_,need,sub=`>Get`.ServiceInfo,i)
`3`+`1`@`$`+`O`@`$`O~="header"`'
`3rankOf(sub)`$`\=`^ `' `\=`E `%
need=`+need`)
`3need `$need>`H`e(`C`D `2need<`D)`' `D=need `%
`%
`%
`3count>0 `' v.next=`D `%
`3`MGet`.ServiceTypeFilter,"unavailable")==`5 `' v.next`^ `%
`%
`" M.show()
`!all=book()
`!v={npc=npc(),`J=all`e{all=all,best=highest(all)}`2nil}
`7`W=v
`Lv)
v`I=`"()
`7off("TRAINER_CLOSED",v`I)
`3`7`W==v `$`7`.`I()`'
`7`a.markEnv()
`00.2,`7`a.recompute)
`%
`%
`&`7on("TRAINER_CLOSED",v`I)`'
`!`" there()
`3`7`W~=v `# `%
`3`MUnitExists,"npc")==`E `# `01,there)`%
v`I()
`%
`01,there)
`%
`00.3,`"()`3`7`W==v `' `7`..`L)`% `%)
`%
`" M.`L)`L`7`W)`%
`" M`I()
`!v=`7`W
`7`W`^
`&v `# `5 `%
`Lv)
`&`\ `# `5 `%
`!P,char=`7`a,`7char
`!old=`4`B`?`$`B or{}
`!stop=old.stop
`!now=`7Planner `$`C`7Planner.asleep `$`7Planner.current()`2P.current()
`!`V=P.`V()
f`2_,t`9now `$`V `$`V.tasks or{})do
`!a=t`;
`3a `$a`P`bL"`$t[T.STEP]==now[T.STEP]`' stop=math.max(stop `20,math.floor(t[T.SIM]`20))`%
`%
`B={`H=`S.`H(),stop=stop,next=v.next,n=(old.n `20)+1}
`3v.`J `' `00.4,`"()`3`7`.`- `' `7`.`-(v.`J)`% `%)`%
`(`E
`%
M`-=learned
`" M.card(add,t)
`!N=NS`-
`3N `'
`!`1s={}
f`2`1 in pairs(N.`1s)do `1s[#`1s+1]=`1 `%
`c.sort(`1s)
`3`1s`P`'
`AOn your action `X now: ".. `c.concat(`1s,", "),"here")
`APut`Fold `/ back`,`g`/back",2)
`AOK`,`g`/ok",2)
`%
f`2_,r`9N.`/)do
add(r[3]..(`<`e" goes on your `X after`Ffight."or" is new. Your `X still have`Fold one."),"card")
`%
`3N.`/`P`$`C`< `'
`AUpdate my `X`,`g`/up",2)
`A`Z`,`g`/no",2)
`%
f`2k=1,math.min(3,#`*)do
`ANew: ".. `*[k][2],"title")
`APut on bar`,",{`*[k],`E},2,"On`Ffirst free place of`F`X you see.")
`A`Z`,",{`*[k]},2)
`%
if#`*>3 `' `A+"..#`*-3 .." more new abilities`gsmall")`%
`%
`!v,`H=`7`B,`S.`H()
`3v `$v.next `$`H `$`H>=v.next `$v.hid~=`H `$t `$not(t`;`$t`;`P`bL")`'
`AYour trainer has abilities that are new since your last `W.`gsmall")
`A`Z`gbutton`gnotrain")
`%
`%
`" M.does(`O)
`!N,say=NS`-,nil
`&N `# `%
`3`4`O`?`'
`3`O[2]`' say=M.place(`O`P)else M.drop(`O`P)`%
else`3`O`b`/back"`'
`&M.undo()`' say="`Z: finish`Ffight `$let go of `O is on`Fcursor."`%
else`3`O`b`/ok"`'
N.`1s,`Y={},{}
else`3`O`b`/up"`'
M.`X(`E)
`3N.`/`P`$`C`< `' say="The game does `Callow it now. You can drag them`8`%
else
N.`/={}
`%
`3say `' `7UI.toast(say)`%
`&N.`/`P`$`C`*`P`$`Cnext(N.`1s)`' NS`-`^ `%
`%
]==]
