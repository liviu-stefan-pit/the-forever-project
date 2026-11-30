-- Generated from Commands.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.commandsText = [==[
local 
function
then return 
NS.msg(
showCurrent
 the
ForeverGuide
if not 
end
command
name
start
NS.
State.
 and 
route
return
rest
add("
 again, or tick 
window
 ".. 
 AddOns list.")
word
elseif 
:lower()
planned(
 current task
reconfigure()
 /fg 
char.
level
P.ready
Planner
last
if 
 or 
 in ipairs(
 is missing
Commands
dungeons
help
the
 in pairs(
.title .."
: install 
behind
data.chains or{})
for 
.")
 skipped
P.handoffURL()
not 
 is 
and
data
`
`!NS=`'NS
`D`-`*sText`/loadstring`/`U`-compiling `#`)
`!P,State=`-Progress,`-State
`!T=`-Route.T
`!`*s,order={},{}
`!`" add(`+,fn,`J)
`(`*s[`+]`Kn order[#order+1]=`+ `)
`*s[`+]={fn=fn,`J=`J}
`)
`!`" showHelp()
`$"version`6`-addonVersion()..". `H:")
`Q_,`+`Forder)do
`!c=`*s[`+]
`Dc.`J`&n `$"  /fg`6`+ .." -`6c.`J)`)
`)
`)
`3`J",showHelp,"this list")
`" `-`H.list()
`!out={{"/fg","shows`/hides`& `5"}}
`Q_,`+`Forder)do
`!c=`*s[`+]
`Dc.`J`&n out[#out+1]={"/fg`6`+,c.`J}`)
`)
`1 out
`)
`!`" `5(`8)
`!`Kre=`-UI`/`-UI.began
`-openUI(true)
`(`-UI `#`$"`K `5`G`N`'`4`' `5 in`&`7`)
if`&re`E`U`-UI.shown`E`8~="toggle"`Kn `-UI.act(`8)`)
`)
`" `-`H.run(input)
`!text=type(input)=="string"`W input or""
`!`+,`2=text:match("^%s*(%S*)%s*(.-)%s*$")
`+=(`+ or"")`:
`!c=`*s[`+]
`D`+==""`#`5("toggle")`)
`(c`&n
`$"unknown `* '".. `+ .."'`R
`1 showHelp()
`)
c.fn(`2 or"")
`)
`!`" `%(always)
`D`-UI`/`-UI.shown`/always~=true `#`)
`!`0,t=P.`0(),P.current()
`!id,why=P.loading()
`!s=`-`.suggestion()
`D`-`.off`/s`&n
`$s.text)
`1
`9`-`.off`&n
`$`-`.off=="none"`W"`Kre`Vno `0 for`& Alliance yet."
or"`K `0 goes on at`6`T..".`>guide to choose one of`& guides here`R
`1
else`(`A`&n
`$"waiting for`& quest log`R
`9id`&n
`.showTask=true
`$"loading`6`-`X.packs[id][1]..(why `W" when`& fight`Vover."or"`R)
`1
`9P.isWaiting()`Kn
`$`0`M`Vfinished, but`& next guide`V`Uloaded. Type /reload`R
else`(`0`&n
`$"no `0 `Qthis character (Horde only). Choose a `,ing zone with`>`, <zone>`R
`9t`&n
`$`0`M:`6t[T.TEXT])
`9P.finished()`Kn
`!`C=`-`X.packs[`0.id]
`$"`K `0 to `@ "..(`C`/`C[3]or"?").."`Vfinished. It goes on at`6`T)
else
`$"everything left in`6`0`M needs a quest you`S`R
`)
`!n=`0 `W#P.`O()or 0
`Dn>0`&n `$n .."`S `O you`R`)
`Ds`&n `$"`Kre`Va suggestion:`>suggest`R`)
`)
`-`H.status=`%
`!`" `;`+,`2)
`!L=`-`B
`(L`E`UL.`,ed`E`U`A or(`+=="undo"`W `UL.change)`#false `)
L.`*(`+,`2)
`1 true
`)
`3menu",`"()`5("menu")`),"guides`/options")
`3reset",`"()`5("reset")`),"`5, arrow`/minimap button back in`&ir places")
`3status",`"()`%(true)`),"`K`<")
`3done",`"()
`D`;"done")`#`)
`!t=P.current()
`Dt`&n
`.`CDone={task=t,cursor=`-`?cursor}
P.tick(t,true)
`)
`%()
`),"tick`&`< by h`W")
`3undo",`"()
`D`;"undo")`#`)
`!`C=`.`CDone
`(`C `#`$"nothing to undo`R`)
P.undo(`C.task,`C.cursor)
`.`CDone=nil
`%()
`),"take back`& `C`>done")
`3skip",`"()
`D`;"skip")`#`)
P.skip()
`%()
`),"leave`&`< `O")
`Q_,c`F{{"next","`K nea`2 task that can be done now, `W`& arrow to it"},{"list","`K stops of this step"},
{"`O","what you`S`Eput off"},{"go","<number of`>`O>: catch up, `,ing`&re"},
{"stop","`)`& catch-up"},{"here","what to do at whoever you talk to"}})do
add(c[1],`"(`2)
`(`A `#`%()`)
`(`-`B`&n `-Loader.part("`B")`)
`D`-`B`&n `-`B.`,()`)
`(`;c[1],`2)`Kn `$"a part`G (`' planner)`N`'`4it in`&`7`)
`),c[2])
`)
`!`" `=
`D`A`&n
P.configure()
`-`.guide,`-`.before,`-`.o`Krs=nil,nil,nil
P.recompute(true)
`)
`)
`!`" `,Named(`8)
`Qid`L`-`X`/`-`Pdo
`D`8~=""`W id:sub(1,#`8)==`8 `#id `)
`)
`1 nil
`)
`3`,",`"(`2)
`!`8=`2`:
`!id=`,Named(`8)
`D`8=="auto"`Kn
`-`?`,,`-`?detected,`-`?sure=nil,nil,nil
`!S=`-Suggest
`D`A`/`-`X.markers`/S.`,`&n `-`?detected=(S.`,((S.evidence())))`)
`9id`&n
`-`?`,=id
else
`!`+s={}
`Q`,`L`-`X`/`-`Pdo `+s[#`+s+1]=`,:match("^%a+")`)
table.sort(`+s)
`1 `$"/fg `,`6table.concat(`+s,"|").."|auto. To `, at a `@:`>`@ 8`R
`)
`=
`%()
`),"your `,ing zone: durotar, mulgore, tirisfal, zephras`Eauto")
`3`@",`"(`2)
`!wanted=tonumber(`2)
`(wanted `#`$"/fg `@ <`@>, `Qexample`>`@ 8`R`)
P.`,(wanted)
`%()
`),"`, at a `@")
`3`I",`"(`2)
`!`8=`2`:
`D`8~="on"`W `8~="off"`Kn
`1 `$"dungeon steps are "..(`-`?`I `W"on"or"off")..".`>`I on|off`R
`)
`-`?`I=`8=="on"
`=
`%()
`),"on`Eoff: dungeon quests in`& `0")
`Q`+,`J`L{suggest="what to play next; yes`Eno answers",guide="choose a guide by `+`Enumber"})do
add(`+,`"(`2)
`(`-Suggest.`* `#`$"a part`G (`' suggestions)`N`'`4it in`&`7`)
`D`-`.ask("`*",`+,`2`:)`Kn `%()`)
`),`J)
`)
`3perf",`"(`2)
`(`-Perf`&n `-Loader.part("Perf")`)
`D`-Perf`&n `-Perf.`*(`2`:)`)
`),"memory`/loaded guides; on`Eoff: also times")
]==]
