-- Generated from Card.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.cardText = [==[
local 
 and 
then
heading
[T.ACTIONS]
 in ipairs(
end
:match("^
function
quests
name
arrival
place
:gsub("
if 
or 
route
","page","steps
not 
card
add(
items
return
trip
goals
and"Train your abilities"
NS.Route.
small
words
 .."
NS.Planner.
[T.STEP]
head
more
title
","
x[T.
[1]=="
first
plain
and
 can be done now
true
 this 
:find(
[1]
")..
.others
held
st=="
".. 
,add
`
`!NS=ForeverGuideNS
`/NS.`4Text`"loadstring`"`3NS.compiling `# `7 `'
`!UI,P,T=NS.UI,NS.Progress,`;T
`!`H=UI.`H
`!M={}
NS.UICard.UI=M
`!GOLD,GREEN,BLUE,BRONZE="|cffffd24a`D|cff5dff6a`D|cff7eb3e0`D|cffe0b85a"
`!`) coloured(t,`*,`,)
`!s,`+s=`H(t[T.TEXT]),{}
`!`G=t`%`N
`/`, `#
s=("\n`Ss)`.\n(%u[%a ]+:)`D\n`SBRONZE`>%1|r"):sub(2)
else`/`G `I(`G`FA"`0`G`FT")`#
s=s`.^([^%(:\n]+)",GREEN`>%1|r",1)
`'
f`0_,a`&t`%)do
`!m=`*[a`FI"`I a[4]`0a`N`M"[ATC]")`I a[2]`00]
`/m`"m[3]`# `+s[#`+s+1]=m[3]`'
`'
table.sort(`+s,`)(a,b)`7#a>#b `')
`!used="|"
f`0_,`+`&`+s)do
`/`3used`M`+,1,`K)`#
used=used .. `+`>|"
`!`A,rest=s`((|c.-|r)(.*)$")
s=(`A or"`O(rest `0s):gsub(`+`.%p`D%%%0"),GOLD`>%0|r")
`'
`'
`7(s`.%(%d+%.?%d*, ?%d+%.?%d*%)",BLUE`>%0|r"))
`'
`!`) short(`$)
`!s=`$`.%s*%b()`D")`.[%s:%.]+$`D")
if#s>48 `#
`!cut=s:sub(1,49)
s=cut`((.+), ")`0cut`((.+) ")`0s
`'
`7 s,#s<#(`$`.[%s:%.]+$`D"))
`'
`!`) `-(`$)
`/`3`$`M"^Town stop")`# `7 `$ `'
`7 `$`((.-%))[%.:]")`0`$`((.-)[%.:]%s")`0`$
`'
`!`) un`+d(t,`*`T)
`!text=t[T.TEXT]:lower()
f`0_,verb`&{"T`DA"})do
`!`+s={}
f`0_,a`&t`%)do
`!m=a`N==verb`"`*[a[2]]
`/m`"m[3]`I `3text`Mm[3]:lower(),1,`K)`# `+s[#`+s+1]=GOLD .. m[3].."|r"`'
`'
`/`+s`N`# `5(verb=="T"`I"Turn in: "or"Accept: `O table.concat(`+s,", "))`'
`'
`'
`) M.body(`6`T,t,`Q,`8,`1,mark,stops)
`!`A=`1`"`1.steps[t`@]
`!`*=`1`"`1.`* or{}
`!`,=`;flag(`A,"A")
`!many=`8 `I#`8>1
`6.from=`8`"`8.id `0t`@.."#`St[T.IDX]
`!`4=UI.`4
`/`3`4 `0`4.id~=`6.from `0`4.`1~=`1 or(`3many`"`4.task~=t)`#
`4={id=`6.from,`1=`1,task=t,`+=UI.`H(`?`+(t))}
UI.`4=`4
`'
`!`) say(v)
`/type(v)=="table"`# v=`;text(v,`;character())`'
`7 v`"`H(v)
`'
`!`) `<(v,cut)
v=`3`,`"say(v)
`/v`"cut `# v=`-(v)`'
`/v `# `5v,"`<")`'
`'
`!learn=t`%`N`I t`%`N`FL"
`!`$,`C,cut=`A`"`A.`$,nil,`K
`/many `#
`!`==say(`$)
`/`=`"`=~=""`# `C,cut=short(`=)else `C=#`8`> things to do here"`'
else
`C=(`Q `I"Done: "or"`O(learn `:`0`, `I"Go to `S`1.`C `0`4.`+)
`'
`5`C,"`C")
`/`Q `# `5"Close the window `0walk on,`"the next task comes.`Dhere")`'
`!rows=`8 or{{t=t,open=`K}}
`!`9,seen={},{}
`/`3`Q`"`3`, `# UI.`9Of(rows,`*`T,`9,seen)`'
`!counted=`9`N
`/`8`"`8.also`N`#
`5"Also here, f`0later`D`A")
UI.`9Of(`8.also,`*`T,`9,seen,`K)
`'
`6.`9=`9`N`I `9 `0nil
`/cut `# `<(`$,`K)`'
`6.`-s={}
`!said={}
f`0_,m`&rows)do
`!x=m.t
`/m.open `#
`!`==coloured(x,`*,`,)
`/`3said[`=]`#
`5`=,counted `I"`<"`0nil,mark,nil,nil,mark`"NS.Marks.tip)
un`+d(x,`*`T)
`'
said[`=]=`K
`/learn `# `5"Open the training list`"buy what you want to use. Looking is enough:`Lticks when you close it.")`'
`/`EMAP]`I `EX]`#
`4[x]=`4[x]`0NS.Arrow.`-({`EMAP],`EX],`EY]})
`!`-=(many`"x==t`"GOLD`>Arrow: |r"or"`O BLUE .. `4[x].."|r"
`5`-`>  00000 yd`D`<")
`6.`-s[#`6.`-s+1]={#`6,`-,`EMAP],`EX],`EY]}
`'
`'
`'
`<(`A`"`A.notes)
`!G,shown,`G,last=`?at()
`/G`"shown`"`3`Q`"`3`,`"G.tasks[shown]`@==t`@`#
`!on,`B={},0
f`0_,m`&rows)do on[m.t]=`K `'
f`0i=`G,last do
`!x,st=`?row(i)
`/x`"`3on[x]`I(`Rcan"`0`Ropen"`0`Rblocked"`0`Rlater")`I x`%`N`#
`B=`B+1
`/`B==1 `# `5"Then, in`Lstep`D`A")`'
`/`B<=5 `#
`!line=x`%`N`FL"`:`0`H(`ETEXT])`([^\n]*")
if#line>96 `# line=line:sub(1,96)`((.+) `O" ..."`'
`5line,"row`Dgo",x,nil,"Do`Lone now.")
`'
`'
`'
`/`B>5 `# `5"+`S`B-5`> `B`Drow`2")`'
`'
`/many `#
`/`8`P>0 `#
`5`8`P ..(`8`P==1 `I" `B `-"or" `B `-s`O"`J.`D`<`2")
`'
else`/stops>1`"`3`Q `#
`5stops`> `-s`J,`Lis the nearest.`D`<`2")
`'
`'
]==]
