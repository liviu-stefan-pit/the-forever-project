-- Generated from Commands.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.commandsText = [==[
local 
function
then return 
NS.msg(
showCurrent
 the
end
ForeverGuide
if not 
command
name
start
NS.
State.
 and 
route
return
rest
 ".. 
add("
 again, or tick 
window
 AddOns list.")
word
elseif 
 level
:lower()
planned(
 current task
reconfigure()
char.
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
 /fg
 in pairs(
.title .."
: install 
behind
data.
for 
.")
 skipped
. The website:
and
not 
 is 
`
`!NS=`(NS
`C`-`*sText`/loadstring`/`V`-compiling `#`'
`!P,State=`-Progress,`-State
`!T=`-Route.T
`!`*s,order={},{}
`!`" add(`+,fn,`I)
`)`*s[`+]`Jn order[#order+1]=`+ `'
`*s[`+]={fn=fn,`I=`I}
`'
`!`" showHelp()
`$"version`3`-addonVersion()..". `G:")
`Q_,`+`Eorder)do
`!c=`*s[`+]
`Cc.`I`&n `$" `K`3`+ .." -`3c.`I)`'
`'
`'
`4`I",showHelp,"this list")
`" `-`G.list()
`!out={{"/fg","shows`/hides`& `6"}}
`Q_,`+`Eorder)do
`!c=`*s[`+]
`Cc.`I`&n out[#out+1]={"/fg`3`+,c.`I}`'
`'
`1 out
`'
`!`" `6(`8)
`!`Jre=`-UI`/`-UI.began
`-openUI(true)
`)`-UI `#`$"`J `6`F`N`(`5`( `6 in`&`7`'
if`&re`D`V`-UI.shown`D`8~="toggle"`Jn `-UI.act(`8)`'
`'
`" `-`G.run(input)
`!text=type(input)=="string"`U input or""
`!`+,`2=text:match("^%s*(%S*)%s*(.-)%s*$")
`+=(`+ or"")`;
`!c=`*s[`+]
`C`+==""`#`6("toggle")`'
`)c`&n
`$"unknown `* '".. `+ .."'`R
`1 showHelp()
`'
c.fn(`2 or"")
`'
`!`" `%(always)
`C`-UI`/`-UI.shown`/always~=true `#`'
`!`0,t=P.`0(),P.current()
`!id,why=P.loading()
`!s=`-`.suggestion()
`C`-`.off`/s`&n
`$s.text)
`1
`9`-`.off`&n
`$`-`.off=="none"`U"`Jre`Wno `0 for`& Alliance yet."
or"`J `0 `'s at`:`3`-`Ptop .."`T`3P.h`UoffURL()..".`K guide to choose one of`& guides here`R
`1
else`)`@`&n
`$"waiting for`& quest log`R
`9id`&n
`.showTask=true
`$"loading`3`-`Ppacks[id][1]..(why `U" when`& fight`Wover."or"`R)
`1
`9P.isWaiting()`Jn
`$`0`M`Wfinished, but`& next guide`W`Vloaded. Type /reload`R
else`)`0`&n
`$"no `0 `Qthis character (Horde only). Choose a `,ing zone with`K `, <zone>`R
`9t`&n
`$`0`M:`3t[T.TEXT])
`9P.finished()`Jn
`!`B=`-`Ppacks[`0.id]
`$"`J `0 to`: "..(`B`/`B[3]or"?").."`Wfinished`T`3P.h`UoffURL())
else
`$"everything left in`3`0`M needs a quest you`S`R
`'
`!n=`0 `U#P.`O()or 0
`Cn>0`&n `$n .."`S `O you`R`'
`Cs`&n `$"`Jre`Wa suggestion:`K suggest`R`'
`'
`-`G.status=`%
`!`" `<`+,`2)
`!L=`-`A
`)L`D`VL.`,ed`D`V`@ or(`+=="undo"`U `VL.change)`#false `'
L.`*(`+,`2)
`1 true
`'
`4menu",`"()`6("menu")`',"guides`/options")
`4reset",`"()`6("reset")`',"`6, arrow`/minimap button back in`&ir places")
`4status",`"()`%(true)`',"`J`=")
`4done",`"()
`C`<"done")`#`'
`!t=P.current()
`Ct`&n
`.`BDone={task=t,cursor=`-`?cursor}
P.tick(t,true)
`'
`%()
`',"tick`&`= by h`U")
`4undo",`"()
`C`<"undo")`#`'
`!`B=`.`BDone
`)`B `#`$"nothing to undo`R`'
P.undo(`B.task,`B.cursor)
`.`BDone=nil
`%()
`',"take back`& `B`K done")
`4skip",`"()
`C`<"skip")`#`'
P.skip()
`%()
`',"leave`&`= `O")
`Q_,c`E{{"next","`J nea`2 task that can be done now, `U`& arrow to it"},{"list","`J stops of this step"},
{"`O","what you`S`Dput off"},{"go","<number of`K `O>: catch up, `,ing`&re"},
{"stop","`'`& catch-up"},{"here","what to do at whoever you talk to"}})do
add(c[1],`"(`2)
`)`@ `#`%()`'
`)`-`A`&n `-Loader.part("`A")`'
`C`-`A`&n `-`A.`,()`'
`)`<c[1],`2)`Jn `$"a part`F (`( planner)`N`(`5it in`&`7`'
`',c[2])
`'
`!`" `>
`C`@`&n
P.configure()
`-`.guide,`-`.before,`-`.o`Jrs=nil,nil,nil
P.recompute(true)
`'
`'
`!`" `,Named(`8)
`Qid`L`-data`/`-`Pchains or{})do
`C`8~=""`U id:sub(1,#`8)==`8 `#id `'
`'
`1 nil
`'
`4`,",`"(`2)
`!`8=`2`;
`!id=`,Named(`8)
`C`8=="auto"`Jn
`-`?`,,`-`?detected,`-`?sure=nil,nil,nil
`!S=`-Suggest
`C`@`/`-`Pmarkers`/S.`,`&n `-`?detected=(S.`,((S.evidence())))`'
`9id`&n
`-`?`,=id
else
`!`+s={}
`Q`,`L`-data`/`-`Pchains or{})do `+s[#`+s+1]=`,:match("^%a+")`'
table.sort(`+s)
`1 `$"/fg `,`3table.concat(`+s,"|").."|auto. To `, at a`::`K`: 8`R
`'
`>
`%()
`',"your `,ing zone: durotar, mulgore, tirisfal, zephras`Dauto")
`4level",`"(`2)
`!wanted=tonumber(`2)
`)wanted `#`$"/fg`: <level>, `Qexample`K`: 8`R`'
P.`,(wanted)
`%()
`',"`, at a`:")
`4`H",`"(`2)
`!`8=`2`;
`C`8~="on"`U `8~="off"`Jn
`1 `$"dungeon steps are "..(`-`?`H `U"on"or"off")..".`K `H on|off`R
`'
`-`?`H=`8=="on"
`>
`%()
`',"on`Doff: dungeon quests in`& `0")
`Q`+,`I`L{suggest="what to play next; yes`Dno answers",guide="choose a guide by `+`Dnumber"})do
add(`+,`"(`2)
`)`-Suggest.`* `#`$"a part`F (`( suggestions)`N`(`5it in`&`7`'
`C`-`.ask("`*",`+,`2`;)`Jn `%()`'
`',`I)
`'
`4perf",`"(`2)
`)`-Perf`&n `-Loader.part("Perf")`'
`C`-Perf`&n `-Perf.`*(`2`;)`'
`',"memory`/loaded guides; on`Doff: also times")
]==]
