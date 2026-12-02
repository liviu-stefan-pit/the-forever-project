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
nextLevel
refresh()
true
what
PickupSpell
level
cheap
.closed
 abilities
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
`!`U,T=`4`U,`4Route.T
`!read,safe=`U.read,`4safe
`!M=`4`.
`!`" `)v,`])
`'`4isSecret(v)`$`6v)==`] `# v `%
`%
`!`" api(space,`3)
`!fn=`6space`B`$space[`3]
`*`6fn)`_`""`$fn `0`e
`%
`!`" rankOf(text)`*to`d((`)text`Cor""):match("%d+"))`%
`!`" book()
`!B=C_SpellBook
`!lines,line,item=api(B,"GetNumSpellBookSkillLines"),api(B,"GetSpellBookSkillLineInfo"),api(B,"GetSpellBookItemInfo")
`1not(lines `$line `$item)`# `e `%
`!bank=Enum `$`V `$`V.Player `00
`!out,any={},`5
f`0k=1,`)`=lines)`(`00 do
`!l=`@line,k)
`!from=`6l`B`$`)l.itemIndexOffset`(
f`0i=from `$from+1 `01,from `$from+(`)l.numSpellBookItems`(`00)`00 do
`!s=`@item,i,bank)
`!id=`6s`Band(`)s.spellID`(`0`)s.actionID`()
`!`3=id `$`)s.`3`C
`1`3 `$`A`)s.isOffSpec,"boolean")`&
out[id]={`3,rankOf(s.subName)`0rankOf(`@`TGetSpellSubtext"),id)),`)s.isPassive,"boolean")}
any=`G
`%
`%
`%
`*any `$out `0`e
`%
`!`" highest(all)
`!out={}
f`0id,s in pairs(all)do
`!o=out[s`R]
`'o or(s[2]`00)>(o[2]`00)`& out[s`R]={id,s[2],s[3]}`%
`%
`*out
`%
`!`" `Q`7)
`!`],id=`=`?,`7)
`1`4isSecret(`])`0`4isSecret(id)`# `5 `%
`1`]=`Z `# `e `%
`*`]`_spell"`$`6id)`_`d"`$id `0`5
`%
`!`" `O
`*`6`?)`_`""`$`6PlaceAction)`_`""`$`6ClearCursor)`_`""
and(`T`I")`0`6`I)`_`"")`$`A`U.combat()
and(`6`:~="`""`0`=`:=`Z)
`%
`!`" put(`7,id)
`=`T`I")`0`I,id)
`1`6`:`_`""`$`=`:=`Z `# `5 `%
`=PlaceAction,`7)
`=ClearCursor)
`*`Q`7)==id
`%
`!BARS={{61,72},{49,60},{25,36},{37,48}}
`!`" emptySlot()
`!`" `Pfrom,to)
f`0`7=from,to do
`!`]=`=`?,`7)
`1`]=`Z `# `7 `%
`%
`%
`!page,bonus=`)`=GetActionBarPage)`(`01,`)`=GetBonusBarOffset)`(`00
`!`7=bonus==0 `$page==1 `$`P1,12)`0`e
`'`7 `$`6GetActionBarToggles)`_`""`&
`!shown={`=GetActionBarToggles)}
f`0k,bar`9BARS)do
`'`7`b(`)shown[k],"boolean")`0shown[k]==1)`& `7=`Pbar`R,bar[2])`%
`%
`%
`*`7
`%
`!`" `F
`1`4UI `$`4UI.shown `&
`4UI.`F
`%
`%
`" M.`Y(force)
`!N=NS`-
`'N `# `%
`1`U.combat()`&
`'`> `&
`>=`"()
`4off`S`>)
`>`Z
`20.2,`"()`1`4`..`Y `& `4`..`Y(force)`% `%)
`%
`4on`S`>)
`%
`*`F
`%
`1force `0`4db.`/~=`5 `&
`!left={}
f`0_,r`9N.`/)do
`!open=`5
f`0`7=1,180 do
`1`Q`7)==r[2]`&
`1`O`$put(`7,r`R)`&
`[[#`[+1]={`7,r[2],r`R}
N.`3s[r[3]]=`G
else
open=`G
`%
`%
`%
`1open `& left[#left+1]=r `%
`%
N.`/=left
`%
`F
`%
`!`" learned(`N)
`!now=book()
`'now `0`A`N `# `%
`!best,old=highest(now),`N.best
`!N=NS`- or{done={},`3s={},`/={},spells={}}
`!on={}
f`0`7=1,180 do
`!id=`6`?)`_`""`$`Q`7)
`1id `& on[id]=`G `%
`%
`!any=`5
f`0`3,s in pairs(best)do
`!o=old[`3]
`'s[3]`$`A`N.all[s`R]`&
`1o `$s[2]`$o[2]`$s[2]>o[2]`&
`!words=`3 .." (rank ".. s[2]..")"
`1on[o`R]`& N.`/[#N.`/+1],any={s`R,o`R,words},`G `%
else`'o `$`Aon[s`R]`&
`+[#`++1],any={s`R,`3},`G
`%
`%
`%
`'any `# `%
`a.sort(`+,`"(a,b)`*a[2]<b[2]`%)
`a.sort(N.`/,`"(a,b)`*a[3]<b[3]`%)
NS`-=N
M.`Y()
`%
`" M.undo()
`!N=NS`-
`'N `# `5 `%
`'`O`# `5 `%
`!ok=`G
f`0k=#`[,1,-1 do
`!d=`[[k]
`1`Qd`R)==d[3]`$`Aput(d`R,d[2])`& ok=`5 `%
`1ok `& `[[k]`Z `%
`%
`1ok `& N.`3s={}`%
`*ok
`%
`" M.place(spell)
`!N=NS`-
`'`O`#"`\: finish`8fight `$let go of `H is on`8cursor. Or drag it from`8spellbook."`%
`!`7=emptySlot()
`'`7 `#"There is no free place on`8`Y you see."`%
`'put(`7,spell`R)`#"The game does `Aallow it. Drag it from`8spellbook."`%
`*M.drop(spell)
`%
`" M.drop(spell)
`!N=NS`-
f`0k=N`b#`+ `00,1,-1 do
`1`+[k]==spell `& `a.remove(`+,k)`%
`%
`%
`!`" npc()
`!id=`)`@UnitGUID,"npc")`C
`*id `$to`d((id:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")))
`%
`!`" known(id)
`!`W=`4Progress.`W()
f`0_,t`9id `$`W `$`W.tasks or{})do
`!a=t`;
`1a `$a`R`_L"`$a[2]==id `# `G `%
`%
`*`5
`%
`!`" `Pv)
`'v `# `%
`!count,`]=`)`@GetNum`.Services)`(`00,`)`@api(C_`.,"Get`.Type"))`(
if(`] `$`]~=0)`0`@IsTradeskill`.)==`G `&
`^=`5
return
`%
`1known(v.npc)`& `^=`G `%
`!`J,`E,`K=`U.`J()`00,`e,`e
f`0i=1,count do
`!`3,`H,_,need,sub=`=Get`.ServiceInfo,i)
`1`)`3`C`$`)`H`C`$`H~="header"`&
`1rankOf(sub)`$`^=`Z `& `^=`G `%
need=`)need`(
`1need `$need>`J`b(`A`E `0need<`E)`& `E=need `%
`!cost=`H`_available"`$`)`=Get`.ServiceCost,i)`(
`1cost `$cost>0`b(`A`K `0cost<`K)`& `K=cost `%
`%
`%
`1count>0 `& v.next,v.`K=`E,`K `%
`1`@Get`.ServiceTypeFilter,"unavailable")==`5 `& v.next`Z `%
`%
`" M.show()
`!all=book()
`!v={npc=npc(),`N=all`b{all=all,best=highest(all)}`0`e,money=`)`@GetMoney)`(}
`4`X=v
`Pv)
v`L=`"()
`4off("TRAINER_CLOSED",v`L)
`1`4`X==v `$`4`.`L()`&
`4Progress.markEnv()
`20.2,`4Progress.recompute)
`%
`%
`'`4on("TRAINER_CLOSED",v`L)`&
`!`" there()
`1`4`X~=v `# `%
`1`@UnitExists,"npc")==`G `# `21,there)`%
v`L()
`%
`21,there)
`%
`20.3,`"()`1`4`X==v `& `4`..`P)`% `%)
`%
`" M.`P)`P`4`X)`%
`" M`L()
`!v=`4`X
`4`X`Z
`'v `# `5 `%
`Pv)
`'`^ `# `5 `%
`!money=`)`@GetMoney)`(
`1v.`K `$money `$money==v.money `$money<v.`K `&
`4short=v.`K
`1`4UI `& `4UI.`F`%
`*`5
`%
`4short`Z
`!P,char=`4Progress,`4char
`!old=`6`D`B`$`D or{}
`!stop=old.stop
`!now=`4Planner `$`A`4Planner.asleep `$`4Planner.current()`0P.current()
`!`W=P.`W()
f`0_,t`9now `$`W `$`W.tasks or{})do
`!a=t`;
`1a `$a`R`_L"`$t[T.STEP]==now[T.STEP]`& stop=math.max(stop `00,math.floor(t[T.SIM]`00))`%
`%
`D={`J=`U.`J(),stop=stop,next=v.next,n=(old.n `00)+1}
`1v.`N `& `20.4,`"()`1`4`.`- `& `4`.`-(v.`N)`% `%)`%
`*`G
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
`<You can pay f`0new`M now: back to your trainer.`chere")
else
`<Your trainer has new`M, but`8`Kest costs ".. coins(`4short).." `$you have ".. coins(have)
..". Sell `H you do `Aneed at a merchant, `& come back.`ccard")
`%
`%
`1N `&
`!`3s={}
f`0`3 in pairs(N.`3s)do `3s[#`3s+1]=`3 `%
`a.sort(`3s)
`1`3s`R`&
`<On your action `Y now: ".. `a.concat(`3s,", "),"here")
`<Put`8old `/ back`,`c`/back",2)
`<OK`,`c`/ok",2)
`%
f`0_,r`9N.`/)do
add(r[3]..(`>`b" goes on your `Y after`8fight."or" is new. Your `Y still have`8old one."),"card")
`%
`1N.`/`R`$`A`> `&
`<Update my `Y`,`c`/up",2)
`<`\`,`c`/no",2)
`%
f`0k=1,math.min(3,#`+)do
`<New: ".. `+[k][2],"title")
`<Put on bar`,",{`+[k],`G},2,"On`8first free place of`8`Y you see.")
`<`\`,",{`+[k]},2)
`%
if#`+>3 `& `<+"..#`+-3 .." more new`M`csmall")`%
`%
`!v,`J=`4`D,`U.`J()
`1v `$v.next `$`J `$`J>=v.next `$v.hid~=`J `$t `$not(t`;`$t`;`R`_L")`&
`<Your trainer has`M that are new since your last `X.`csmall")
`<`\`cbutton`cnotrain")
`%
`%
`" M.does(`H)
`!N,say=NS`-,`e
`'N `# `%
`1`6`H`B`&
`1`H[2]`& say=M.place(`H`R)else M.drop(`H`R)`%
else`1`H`_`/back"`&
`'M.undo()`& say="`\: finish`8fight `$let go of `H is on`8cursor."`%
else`1`H`_`/ok"`&
N.`3s,`[={},{}
else`1`H`_`/up"`&
M.`Y(`G)
`1N.`/`R`$`A`> `& say="The game does `Aallow it now. You can drag them from`8spellbook."`%
else
N.`/={}
`%
`1say `& `4UI.toast(say)`%
`'N.`/`R`$`A`+`R`$`Anext(N.`3s)`& NS`-`Z `%
`%
]==]
