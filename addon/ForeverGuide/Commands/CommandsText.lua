-- Generated from Commands.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.commandsText = [==[
local 
function
then return 
NS.msg(
showCurrent
 the
end
command
name
start
: install ForeverGuide again
if not 
NS.State.
 and 
NS.char.
route
NS.data
return
rest
 ".. 
add("
part is missing (ForeverGuide
word
elseif 
 level
:lower()
State.lastDone
planned(
window
guide
NS.
 current task
 or 
reconfigure()
P.ready
if 
 in ipairs(
Commands
dungeons
help
the
 /fg
 in pairs(
.title .."
behind
.")
order
for 
last
.chains or{})do
 skipped
. The website:
P.handoffURL()
finished
showHelp
true
not 
 is 
.."
and
task
`
`!NS=ForeverGuideNS
`D`?`(sText`.loadstring`.`Y`?compiling `#`'
`!P,State=`?Progress,`?State
`!T=`?Route.T
`!`(s,`O={},{}
`!`" add(`),fn,`H)
`,`(s[`)]`In `O[#`O+1]=`) `'
`(s[`)]={fn=fn,`H=`H}
`'
`!`" `W()
`$"version`4`?addonVersion()`[. `F:")
`P_,`)`E`O)do
`!c=`(s[`)]
`Dc.`H`&n `$" `J`4`) `[ -`4c.`H)`'
`'
`'
`5`H",`W,"this list")
`" `?`F.list()
`!out={{"/fg","shows`.hides`& `="}}
`P_,`)`E`O)do
`!c=`(s[`)]
`Dc.`H`&n out[#out+1]={"/fg`4`),c.`H}`'
`'
`2 out
`'
`!`" `=(`7)
`!`Ire=`?UI`.`?UI.began
`?openUI(`X)
`,`?UI `#`$"`I `=`Zmissing`+`N`'
if`&re`A`Y`?UI.shown`A`7~="toggle"`In `?UI.act(`7)`'
`'
`" `?`F.run(input)
`!text=type(input)=="string"`\ input or""
`!`),`3=text:match("^%s*(%S*)%s*(.-)%s*$")
`)=(`) or"")`:
`!c=`(s[`)]
`D`)==""`#`=("toggle")`'
`,c`&n
`$"unknown `( '".. `) `['`N
`2 `W()
`'
c.fn(`3 or"")
`'
`!`" `%(always)
`D`?UI`.`?UI.shown`.always~=`X `#`'
`!`0,t=P.`0(),P.current()
`!id=P.loading()
`!s=`-suggestion()
`D`-off`.s`&n
`$s.text)
`2
`8`-off`&n
`$`-off=="none"`\"`Ire`Zno `0 for`& Alliance yet."
or"`I `0 `'s at`9`4`1.top `[`T`4`U`[.`J `> to choose one of`& `>s here`N
`2
else`,`C`&n
`$"waiting for`& quest log`N
`8id`&n
State.showTask=`X
`$"opening`4`1.packs[id][1]`[`N
`2
`8P.isWaiting()`In
`$`0`L`Z`V, but`& next `>`Z`Yloaded. Type /reload`N
else`,`0`&n
`$"no `0 `Pthis character (Horde only). Choose a `*ing zone with`J `* <zone>`N
`8t`&n
`$`0`L:`4t[T.TEXT])
`8P.`V()`In
`!`Q=`1.packs[`0.id]
`$"`I `0 to`9 "..(`Q`.`Q[3]or"?")`[`Z`V`T`4`U)
else
`$"everything left in`4`0`L needs a quest you`S`N
`'
`!n=`0 `\#P.`M()or 0
`Dn>0`&n `$n `[`S `M you`N`'
`Ds`&n `$"`Ire`Za suggestion:`J suggest`N`'
`'
`?`F.status=`%
`!`" `<`),`3)
`!L=`?Planner
`,L`A`YL.`*ed`A`Y`C or(`)=="undo"`\ `YL.change)`#false `'
L.`((`),`3)
`2 `X
`'
`5menu",`"()`=("menu")`',"`>s`.options")
`5reset",`"()`=("reset")`',"`=, arrow`.minimap button back in`&ir places")
`5status",`"()`%(`X)`',"`I`@")
`5done",`"()
`D`<"done")`#`'
`!t=P.current()
`Dt`&n
`;={`]=t,cursor=`/cursor}
P.tick(t,`X)
`'
`%()
`',"tick`&`@ by h`\")
`5undo",`"()
`D`<"undo")`#`'
`!`Q=`;
`,`Q `#`$"nothing to undo`N`'
P.undo(`Q.`],`Q.cursor)
`;=nil
`%()
`',"take back`& `Q`J done")
`5skip",`"()
`D`<"skip")`#`'
P.skip()
`%()
`',"leave`&`@ `M")
`P_,c`E{{"next","`I nea`3 `] that can be done now, `\`& arrow to it"},{"list","`I stops of this step"},{"why","why`& `> shows this `]: every `] of`& step, its `O`.distance"},
{"`M","what you`S`Aput off"},{"go","<number of`J `M>: catch up, `*ing`&re"},
{"stop","`'`& catch-up"},{"here","what to do at whoever you talk to"}})do
add(c[1],`"(`3)
`,`C `#`%()`'
`D`?Planner`&n `?Planner.`*()`'
`,`<c[1],`3)`In `$"a `6 planner)`+,`Atick it in`& AddOns list`N`'
`',c[2])
`'
`!`" `B
`D`C`&n
P.configure()
`-`>,`-before,`-o`Irs=nil,nil,nil
P.recompute(`X)
`'
`'
`!`" `*Named(`7)
`Pid`K`1`.`1`R
`D`7~=""`\ id:sub(1,#`7)==`7 `#id `'
`'
`2 nil
`'
`5`*",`"(`3)
`!`7=`3`:
`!id=`*Named(`7)
`D`7=="auto"`In
`/`*,`/detected,`/sure=nil,nil,nil
`!S=`?Suggest
`D`C`.`1.markers`.S.`*`&n `/detected=(S.`*((S.evidence())))`'
`8id`&n
`/`*=id
else
`!`)s={}
`P`*`K`1`.`1`R `)s[#`)s+1]=`*:match("^%a+")`'
table.sort(`)s)
`2 `$"/fg `*`4table.concat(`)s,"|")`[|auto. To `* at a`9:`J`9 8`N
`'
`B
`%()
`',"your `*ing zone: durotar, mulgore, tirisfal, zephras`Aauto")
`5level",`"(`3)
`!wanted=tonumber(`3)
`,wanted `#`$"/fg`9 <level>, `Pexample`J`9 8`N`'
P.`*(wanted)
`%()
`',"`* at a`9")
`5`G",`"(`3)
`!`7=`3`:
`D`7~="on"`\ `7~="off"`In
`2 `$"dungeon steps are "..(`/`G `\"on"or"off")`[.`J `G on|off`N
`'
`/`G=`7=="on"
`B
`%()
`',"on`Aoff: dungeon quests in`& `0")
`P`),`H`K{suggest="what to play next; yes`Ano answers",`>="choose a `> by `)`Anumber"})do
add(`),`"(`3)
`,`?Suggest.`( `#`$"a `6 suggestions)`+,`Atick it in`& AddOns list`N`'
`D`-ask("`(",`),`3`:)`In `%()`'
`',`H)
`'
`5perf",`"(`3)
`D`?Perf`&n `?Perf.`((`3`:)`'
`',"memory`.loaded `>s; on`Aoff: also times")
]==]
