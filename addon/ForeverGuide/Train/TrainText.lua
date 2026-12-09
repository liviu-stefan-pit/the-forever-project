-- Generated from Train.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.trainText = [==[
local 
function
then return
and 
end
then
if not 
,"number")
plain(
return 
N.spells
","button","bars
.learned
Trainer
ranks
or 
if 
State.after(
name
NS.
false
type(
slot
 the 
 in ipairs(
GetCursorInfo)
[T.ACTIONS][1]
add("
safe(
N.waits
GetActionInfo
read(
not 
)=="table"
,"string")
char.trained
level
nextLevel
refresh()
true
what
PickupSpell
cheap
.closed
 abilities
Progress
before
canPlace()
look(
spellIn(
[1]
("PLAYER_REGEN_ENABLED",
api(C_Spell,"
State
Enum.SpellBookSpellBank
route
visit
bars
=nil
N.done
Not now
kind
v.class
=="
table
 and
","
number
nil
`
`!NS=ForeverGuideNS
`1`4trainText `$loadstring `$`A`4compiling `# `%
`!`V,T=`4`V,`4Route.T
`!read,safe=`V.read,`4safe
`!M=`4`.
`!`" `)v,`^)
`'`4isSecret(v)`$`6v)==`^ `# v `%
`%
`!`" api(space,`3)
`!fn=`6space`B`$space[`3]
`*`6fn)`a`""`$fn `0`f
`%
`!`" rankOf(text)`*to`e((`)text`Cor""):match("%d+"))`%
`!`" book()
`!B=C_SpellBook
`!lines,line,item=api(B,"GetNumSpellBookSkillLines"),api(B,"GetSpellBookSkillLineInfo"),api(B,"GetSpellBookItemInfo")
`1not(lines `$line `$item)`# `f `%
`!bank=Enum `$`W `$`W.Player `00
`!out,any={},`5
f`0k=1,`)`=lines)`(`00 do
`!l=`@line,k)
`!from=`6l`B`$`)l.itemIndexOffset`(
f`0i=from `$from+1 `01,from `$from+(`)l.numSpellBookItems`(`00)`00 do
`!s=`@item,i,bank)
`!id=`6s`Band(`)s.spellID`(`0`)s.actionID`()
`!`3=id `$`)s.`3`C
`1`3 `$`A`)s.isOffSpec,"boolean")`&
out[id]={`3,rankOf(s.subName)`0rankOf(`@`UGetSpellSubtext"),id)),`)s.isPassive,"boolean")}
any=`H
`%
`%
`%
`*any `$out `0`f
`%
`!`" highest(all)
`!out={}
f`0id,s in pairs(all)do
`!o=out[s`S]
`'o or(s[2]`00)>(o[2]`00)`& out[s`S]={id,s[2],s[3]}`%
`%
`*out
`%
`!`" `R`7)
`!`^,id=`=`?,`7)
`1`4isSecret(`^)`0`4isSecret(id)`# `5 `%
`1`^=`[ `# `f `%
`*`^`aspell"`$`6id)`a`e"`$id `0`5
`%
`!`" `P
`*`6`?)`a`""`$`6PlaceAction)`a`""`$`6ClearCursor)`a`""
and(`U`J")`0`6`J)`a`"")`$`A`V.combat()
and(`6`:~="`""`0`=`:=`[)
`%
`!`" put(`7,id)
`=`U`J")`0`J,id)
`1`6`:`a`""`$`=`:=`[ `# `5 `%
`=PlaceAction,`7)
`=ClearCursor)
`*`R`7)==id
`%
`!BARS={{61,72},{49,60},{25,36},{37,48}}
`!`" emptySlot()
`!`" `Qfrom,to)
f`0`7=from,to do
`!`^=`=`?,`7)
`1`^=`[ `# `7 `%
`%
`%
`!page,bonus=`)`=GetActionBarPage)`(`01,`)`=GetBonusBarOffset)`(`00
`!`7=bonus==0 `$page==1 `$`Q1,12)`0`f
`'`7 `$`6GetActionBarToggles)`a`""`&
`!shown={`=GetActionBarToggles)}
f`0k,bar`9BARS)do
`'`7`c(`)shown[k],"boolean")`0shown[k]==1)`& `7=`Qbar`S,bar[2])`%
`%
`%
`*`7
`%
`!`" `G
`1`4UI `$`4UI.shown `&
`4UI.`G
`%
`%
`" M.`Z(force)
`!N=NS`-
`'N `# `%
`1`V.combat()`&
`'`> `&
`>=`"()
`4off`T`>)
`>`[
`20.2,`"()`1`4`..`Z `& `4`..`Z(force)`% `%)
`%
`4on`T`>)
`%
`*`G
`%
`1force `0`4db.`/~=`5 `&
`!left={}
f`0_,r`9N.`/)do
`!open=`5
f`0`7=1,180 do
`1`R`7)==r[2]`&
`1`P`$put(`7,r`S)`&
`\[#`\+1]={`7,r[2],r`S}
N.`3s[r[3]]=`H
else
open=`H
`%
`%
`%
`1open `& left[#left+1]=r `%
`%
N.`/=left
`%
`G
`%
`!`" learned(`O)
`!now=book()
`'now `0`A`O `# `%
`!best,old=highest(now),`O.best
`!N=NS`- or{done={},`3s={},`/={},spells={}}
`!on={}
f`0`7=1,180 do
`!id=`6`?)`a`""`$`R`7)
`1id `& on[id]=`H `%
`%
`!any=`5
f`0`3,s in pairs(best)do
`!o=old[`3]
`'s[3]`$`A`O.all[s`S]`&
`1o `$s[2]`$o[2]`$s[2]>o[2]`&
`!words=`3 .." (rank ".. s[2]..")"
`1on[o`S]`& N.`/[#N.`/+1],any={s`S,o`S,words},`H `%
else`'o `$`Aon[s`S]`&
`+[#`++1],any={s`S,`3},`H
`%
`%
`%
`'any `# `%
`b.sort(`+,`"(a,b)`*a[2]<b[2]`%)
`b.sort(N.`/,`"(a,b)`*a[3]<b[3]`%)
NS`-=N
M.`Z()
`%
`" M.undo()
`!N=NS`-
`'N `# `5 `%
`'`P`# `5 `%
`!ok=`H
f`0k=#`\,1,-1 do
`!d=`\[k]
`1`Rd`S)==d[3]`$`Aput(d`S,d[2])`& ok=`5 `%
`1ok `& `\[k]`[ `%
`%
`1ok `& N.`3s={}`%
`*ok
`%
`" M.place(spell)
`!N=NS`-
`'`P`#"`]: finish`8fight `$let go of `I is on`8cursor. Or drag it from`8spellbook."`%
`!`7=emptySlot()
`'`7 `#"There is no free place on`8`Z you see."`%
`'put(`7,spell`S)`#"The game does `Aallow it. Drag it from`8spellbook."`%
`*M.drop(spell)
`%
`" M.drop(spell)
`!N=NS`-
f`0k=N`c#`+ `00,1,-1 do
`1`+[k]==spell `& `b.remove(`+,k)`%
`%
`%
`!`" npc()
`!id=`)`@UnitGUID,"npc")`C
`*id `$to`e((id:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")))
`%
`!`" known(id)
`!`X=`4`N.`X()
f`0_,t`9id `$`X `$`X.tasks or{})do
`!a=t`;
`1a `$a`S`aL"`$a[2]==id `# `H `%
`%
`*`5
`%
`!`" `Qv)
`'v `# `%
`!count,`^=`)`@GetNum`.Services)`(`00,`)`@api(C_`.,"Get`.Type"))`(
if(`^ `$`^~=0)`0`@IsTradeskill`.)==`H `&
`_=`5
return
`%
`1known(v.npc)`& `_=`H `%
`!`E,`F,`K=`V.`E()`00,`f,`f
f`0i=1,count do
`!`3,`I,_,need,sub=`=Get`.ServiceInfo,i)
`1`)`3`C`$`)`I`C`$`I~="header"`&
`1rankOf(sub)`$`_=`[ `& `_=`H `%
need=`)need`(
`1need `$need>`E`c(`A`F `0need<`F)`& `F=need `%
`!cost=`I`aavailable"`$`)`=Get`.ServiceCost,i)`(
`1cost `$cost>0`c(`A`K `0cost<`K)`& `K=cost `%
`%
`%
`1count>0 `& v.next,v.`K=`F,`K `%
`1`@Get`.ServiceTypeFilter,"unavailable")==`5 `& v.next`[ `%
`%
`" M.show()
`!all=book()
`!v={npc=npc(),`O=all`c{all=all,best=highest(all)}`0`f,money=`)`@GetMoney)`(}
`4`Y=v
`Qv)
v`L=`"()
`4off("TRAINER_CLOSED",v`L)
`1`4`Y==v `$`4`.`L()`&
`4`N.markEnv()
`20.2,`4`N.recompute)
`%
`%
`'`4on("TRAINER_CLOSED",v`L)`&
`!`" there()
`1`4`Y~=v `# `%
`1`@UnitExists,"npc")==`H `# `21,there)`%
v`L()
`%
`21,there)
`%
`20.3,`"()`1`4`Y==v `& `4`..`Q)`% `%)
`%
`" M.`Q)`Q`4`Y)`%
`" M`L()
`!v=`4`Y
`4`Y`[
`'v `# `5 `%
`Qv)
`'`_ `# `5 `%
`!money=`)`@GetMoney)`(
`1v.`K `$money `$money==v.money `$money<v.`K `&
`4short=v.`K
`1`4UI `& `4UI.`G`%
`*`5
`%
`4short`[
`!P,char=`4`N,`4char
`!old=`6`D`B`$`D or{}
`!stop=old.stop
`!now=`4Planner `$`A`4Planner.asleep `$`4Planner.current()`0P.current()
`!`X=P.`X()
f`0_,t`9now `$`X `$`X.tasks or{})do
`!a=t`;
`1a `$a`S`aL"`$t[T.STEP]==now[T.STEP]`& stop=math.max(stop `00,math.floor(t[T.SIM]`00))`%
`%
`D={`E=`V.`E(),stop=stop,next=v.next,n=(old.n `00)+1}
`1v.`O `& `20.4,`"()`1`4`.`- `& `4`.`-(v.`O)`% `%)`%
`*`H
`%
M`-=learned
`!`" coins(c)
`!g,s=math.floor(c/10000),math.floor(c/100)%100
return(g>0 `$g .."g "or"")..((g>0 `0s>0)`$s .."s "or"").. c%100 .."c"
`%
`" M.card(add,t)
`!N=NS`-
`1`4short `&
`!have=`)`@GetMoney)`(`00
`1have>=`4short `&
`<You can pay f`0new`M now: back to your trainer.`dhere")
else
`<Your trainer has new`M, but`8`Kest costs ".. coins(`4short).." `$you have ".. coins(have)
..". Sell `I you do `Aneed at a merchant, `& come back.`dcard")
`%
`%
`1N `&
`!`3s={}
f`0`3 in pairs(N.`3s)do `3s[#`3s+1]=`3 `%
`b.sort(`3s)
`1`3s`S`&
`<On your action `Z now: ".. `b.concat(`3s,", "),"here")
`<Put`8old `/ back`,`d`/back",2)
`<OK`,`d`/ok",2)
`%
f`0_,r`9N.`/)do
add(r[3]..(`>`c" goes on your `Z after`8fight."or" is new. Your `Z still have`8old one."),"card")
`%
`1N.`/`S`$`A`> `&
`<Update my `Z`,`d`/up",2)
`<`]`,`d`/no",2)
`%
f`0k=1,math.min(3,#`+)do
`<New: ".. `+[k][2],"title")
`<Put on bar`,",{`+[k],`H},2,"On`8first free place of`8`Z you see.")
`<`]`,",{`+[k]},2)
`%
if#`+>3 `& `<+"..#`+-3 .." more new`M`dsmall")`%
`%
`!v,`E=`4`D,`V.`E()
`!due=`4`N.inner.trainingDue
`1v `$v.next `$`E `$`E>=v.next `$due(`E)`$v.hid~=`E `$t `$not(t`;`$t`;`S`aL")`&
`<Your trainer has`M that are new since your last `Y.`dsmall")
`<`]`dbutton`dnotrain")
`%
`%
`" M.does(`I)
`!N,say=NS`-,`f
`'N `# `%
`1`6`I`B`&
`1`I[2]`& say=M.place(`I`S)else M.drop(`I`S)`%
else`1`I`a`/back"`&
`'M.undo()`& say="`]: finish`8fight `$let go of `I is on`8cursor."`%
else`1`I`a`/ok"`&
N.`3s,`\={},{}
else`1`I`a`/up"`&
M.`Z(`H)
`1N.`/`S`$`A`> `& say="The game does `Aallow it now. You can drag them from`8spellbook."`%
else
N.`/={}
`%
`1say `& `4UI.toast(say)`%
`'N.`/`S`$`A`+`S`$`Anext(N.`3s)`& NS`-`[ `%
`%
]==]
