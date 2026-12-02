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
 and 
State.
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
guide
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
order
for 
.")
 skipped
. The website:
and
not 
 is 
task
`
`!NS=`(NS
`D`-`*sText`.loadstring`.`X`-compiling `#`'
`!P,State=`-Progress,`-State
`!T=`-Route.T
`!`*s,`R={},{}
`!`" add(`+,fn,`J)
`)`*s[`+]`Kn `R[#`R+1]=`+ `'
`*s[`+]={fn=fn,`J=`J}
`'
`!`" showHelp()
`$"version`3`-addonVersion()..". `H:")
`S_,`+`F`R)do
`!c=`*s[`+]
`Dc.`J`&n `$" `L`3`+ .." -`3c.`J)`'
`'
`'
`4`J",showHelp,"this list")
`" `-`H.list()
`!out={{"/fg","shows`.hides`& `6"}}
`S_,`+`F`R)do
`!c=`*s[`+]
`Dc.`J`&n out[#out+1]={"/fg`3`+,c.`J}`'
`'
`1 out
`'
`!`" `6(`8)
`!`Kre=`-UI`.`-UI.began
`-openUI(true)
`)`-UI `#`$"`K `6`G`O`(`5`( `6 in`&`7`'
if`&re`E`X`-UI.shown`E`8~="toggle"`Kn `-UI.act(`8)`'
`'
`" `-`H.run(input)
`!text=type(input)=="string"`W input or""
`!`+,`2=text:match("^%s*(%S*)%s*(.-)%s*$")
`+=(`+ or"")`;
`!c=`*s[`+]
`D`+==""`#`6("toggle")`'
`)c`&n
`$"unknown `* '".. `+ .."'`T
`1 showHelp()
`'
c.fn(`2 or"")
`'
`!`" `%(always)
`D`-UI`.`-UI.shown`.always~=true `#`'
`!`0,t=P.`0(),P.current()
`!id,why=P.loading()
`!s=`-`/suggestion()
`D`-`/off`.s`&n
`$s.text)
`1
`9`-`/off`&n
`$`-`/off=="none"`W"`Kre`Yno `0 for`& Alliance yet."
or"`K `0 `'s at`:`3`-`Qtop .."`V`3P.h`WoffURL()..".`L `= to choose one of`& `=s here`T
`1
else`)`A`&n
`$"waiting for`& quest log`T
`9id`&n
`/showTask=true
`$"loading`3`-`Qpacks[id][1]..(why `W" when`& fight`Yover."or"`T)
`1
`9P.isWaiting()`Kn
`$`0`N`Yfinished, but`& next `=`Y`Xloaded. Type /reload`T
else`)`0`&n
`$"no `0 `Sthis character (Horde only). Choose a `,ing zone with`L `, <zone>`T
`9t`&n
`$`0`N:`3t[T.TEXT])
`9P.finished()`Kn
`!`C=`-`Qpacks[`0.id]
`$"`K `0 to`: "..(`C`.`C[3]or"?").."`Yfinished`V`3P.h`WoffURL())
else
`$"everything left in`3`0`N needs a quest you`U`T
`'
`!n=`0 `W#P.`P()or 0
`Dn>0`&n `$n .."`U `P you`T`'
`Ds`&n `$"`Kre`Ya suggestion:`L suggest`T`'
`'
`-`H.status=`%
`!`" `<`+,`2)
`!L=`-`B
`)L`E`XL.`,ed`E`X`A or(`+=="undo"`W `XL.change)`#false `'
L.`*(`+,`2)
`1 true
`'
`4menu",`"()`6("menu")`',"`=s`.options")
`4reset",`"()`6("reset")`',"`6, arrow`.minimap button back in`&ir places")
`4status",`"()`%(true)`',"`K`>")
`4done",`"()
`D`<"done")`#`'
`!t=P.current()
`Dt`&n
`/`CDone={`Z=t,cursor=`-`@cursor}
P.tick(t,true)
`'
`%()
`',"tick`&`> by h`W")
`4undo",`"()
`D`<"undo")`#`'
`!`C=`/`CDone
`)`C `#`$"nothing to undo`T`'
P.undo(`C.`Z,`C.cursor)
`/`CDone=nil
`%()
`',"take back`& `C`L done")
`4skip",`"()
`D`<"skip")`#`'
P.skip()
`%()
`',"leave`&`> `P")
`S_,c`F{{"next","`K nea`2 `Z that can be done now, `W`& arrow to it"},{"list","`K stops of this step"},{"why","why`& `= shows this `Z: every `Z of`& step, its `R`.distance"},
{"`P","what you`U`Eput off"},{"go","<number of`L `P>: catch up, `,ing`&re"},
{"stop","`'`& catch-up"},{"here","what to do at whoever you talk to"}})do
add(c[1],`"(`2)
`)`A `#`%()`'
`)`-`B`&n `-Loader.part("`B")`'
`D`-`B`&n `-`B.`,()`'
`)`<c[1],`2)`Kn `$"a part`G (`( planner)`O`(`5it in`&`7`'
`',c[2])
`'
`!`" `?
`D`A`&n
P.configure()
`-`/`=,`-`/before,`-`/o`Krs=nil,nil,nil
P.recompute(true)
`'
`'
`!`" `,Named(`8)
`Sid`M`-data`.`-`Qchains or{})do
`D`8~=""`W id:sub(1,#`8)==`8 `#id `'
`'
`1 nil
`'
`4`,",`"(`2)
`!`8=`2`;
`!id=`,Named(`8)
`D`8=="auto"`Kn
`-`@`,,`-`@detected,`-`@sure=nil,nil,nil
`!S=`-Suggest
`D`A`.`-`Qmarkers`.S.`,`&n `-`@detected=(S.`,((S.evidence())))`'
`9id`&n
`-`@`,=id
else
`!`+s={}
`S`,`M`-data`.`-`Qchains or{})do `+s[#`+s+1]=`,:match("^%a+")`'
table.sort(`+s)
`1 `$"/fg `,`3table.concat(`+s,"|").."|auto. To `, at a`::`L`: 8`T
`'
`?
`%()
`',"your `,ing zone: durotar, mulgore, tirisfal, zephras`Eauto")
`4level",`"(`2)
`!wanted=tonumber(`2)
`)wanted `#`$"/fg`: <level>, `Sexample`L`: 8`T`'
P.`,(wanted)
`%()
`',"`, at a`:")
`4`I",`"(`2)
`!`8=`2`;
`D`8~="on"`W `8~="off"`Kn
`1 `$"dungeon steps are "..(`-`@`I `W"on"or"off")..".`L `I on|off`T
`'
`-`@`I=`8=="on"
`?
`%()
`',"on`Eoff: dungeon quests in`& `0")
`S`+,`J`M{suggest="what to play next; yes`Eno answers",`=="choose a `= by `+`Enumber"})do
add(`+,`"(`2)
`)`-Suggest.`* `#`$"a part`G (`( suggestions)`O`(`5it in`&`7`'
`D`-`/ask("`*",`+,`2`;)`Kn `%()`'
`',`J)
`'
`4perf",`"(`2)
`)`-Perf`&n `-Loader.part("Perf")`'
`D`-Perf`&n `-Perf.`*(`2`;)`'
`',"memory`.loaded `=s; on`Eoff: also times")
]==]
