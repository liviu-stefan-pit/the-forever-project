-- Generated from Card.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.cardText = [==[
local 
 and 
then
:gsub("
arrival
function
heading
t[T.ACTIONS]
end
route
place
card
items
quests
trip
goals
name
NS.Route.
small
words
if 
 in ipairs(
title
or 
 .."
","
:match("^(
add(
head
not 
return
 can be done now
x[T.
 and
[1]=="
plain
.others
or"")..
first
and 
held
many
true
NS.
coloured(
t[T.STEP]
`
`!NS=ForeverGuideNS
`5`L`,Text`"loadstring`"`>`Lcompiling `# `? `)
`!UI,P,T=`LUI,`LProgress,`2T
`!`D=UI.`D
`!M={}
`LUICard.UI=M
`!GOLD,GREEN,BLUE,BRONZE="|cffffd24a`:|cff5dff6a`:|cff7eb3e0`:|cffe0b85a"
`!`& `Mt,`.,`%)
`!s,`1s=`D(t[T.TEXT]),{}
`!`G=`([1]
`5`% `#
s=("\n".. s)`$\n(%u[%a ]+:)`:\n".. BRONZE`9%1|r"):sub(2)
else`5`G`B(`G`CA"`8`G`CT")`#
s=s`$^([^%(:\n]+)",GREEN`9%1|r",1)
`)
f`8_,a`6`()do
`!m=`.[a`CI"`Ha[4]`8a[1]:find("[ATC]")`Ha[2]`80]
`5m`"m[3]`# `1s[#`1s+1]=m[3]`)
`)
table.sort(`1s,`&(a,b)`?#a>#b `))
`!used="|"
f`8_,`1`6`1s)do
`5`>used:find(`1,1,`K)`#
used=used .. `1`9|"
`!`=,rest=s`;|c.-|r)(.*)$")
s=(`= `F(rest `8s):gsub(`1`$%p`:%%%0"),GOLD`9%0|r")
`)
`)
`?(s`$%(%d+%.?%d*, ?%d+%.?%d*%)",BLUE`9%0|r"))
`)
`!`& short(`')
`!s=`'`$%s*%b()`:")`$[%s:%.]+$`:")
if#s>48 `#
`!cut=s:sub(1,49)
s=cut`;.+), ")`8cut`;.+) ")`8s
`)
`? s,#s<#(`'`$[%s:%.]+$`:"))
`)
`& M.body(`-,add,t,`I,`/,`*,mark,stops)
`!`==`*`"`*.steps[`N]
`!`.=`*`"`*.`. or{}
`!`%=`2flag(`=,"A")
`!`J=`/`B#`/>1
`-.from=`/`"`/.id `8`N.."#".. t[T.IDX]
`!`,=UI.`,
`5`>`, `8`,.id~=`-.from `8`,.`*~=`* or(`>`J`"`,.task~=t)`#
`,={id=`-.from,`*=`*,task=t,`1=UI.`D(`LPlanner.`1(t))}
UI.`,=`,
`)
`!`& say(v)
`5type(v)=="table"`# v=`2text(v,`2character())`)
`? v`"`D(v)
`)
`!`& `3(v)
v=`>`%`"say(v)
`5v `# `<v,"`3")`)
`)
`!learn=`([1]`H`([1]`CL"
`!`',`7,cut=`=`"`=.`',nil,`K
`5`J `#
`!`4=say(`')
`5`4`"`4~=""`# `7,cut=short(`4)else `7=#`/`9 things to do here"`)
else
`7=(`I`B"Done: "`F(learn`B"Train your abilities"`8`%`B"Go to ".. `*.`7 `8`,.`1)
`)
`<`7,"`7")
`5`I `# `<"Close the window `8walk on,`"the next task comes.`:here")`)
`!rows=`/ or{{t=t,open=`K}}
`!`0,seen={},{}
`5`>`I`"`>`% `# UI.`0Of(rows,`.,add,`0,seen)`)
`!counted=`0[1]
`5`/`"`/.also[1]`#
`<"Also here, f`8later`:`=")
UI.`0Of(`/.also,`.,add,`0,seen,`K)
`)
`-.`0=`0[1]`H`0 `8nil
`5cut `# `3(`')`)
`-.`+s={}
`!said={}
f`8_,m`6rows)do
`!x=m.t
`5m.open `#
`!`4=`Mx,`.,`%)
`5`>said[`4]`# `<`4,counted`B"`3"`8nil,mark,nil,nil,mark`"`LMarks.tip)`)
said[`4]=`K
`5learn `# `<"Open the training list`"buy what you want to use. Looking is enough: this ticks when you close it.")`)
`5`AMAP]`H`AX]`#
`,[x]=`,[x]`8`LArrow.`+({`AMAP],`AX],`AY]})
`!`+=(`J`"x==t`"GOLD`9Arrow: |r"`F BLUE .. `,[x].."|r"
`<`+`9  00000 yd`:`3")
`-.`+s[#`-.`+s+1]={#`-,`+,`AMAP],`AX],`AY]}
`)
`)
`)
`3(`=`"`=.notes)
`5`J `#
`5`/`E>0 `#
`<`/`E ..(`/`E==1`B" more `+"or" more `+s").."`@.`:`3`:page`:steps")
`)
else`5stops>1`"`>`I `#
`<stops`9 `+s`@, this is the nearest.`:`3`:page`:steps")
`)
`)
]==]
