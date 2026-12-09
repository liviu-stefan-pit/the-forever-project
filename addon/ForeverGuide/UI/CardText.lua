-- Generated from Card.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.cardText = [==[
local 
function
return 
 in ipairs(
 and 
then 
end
[T.ACTIONS]
name
:match("^
items
route
or 
if 
heading
or"")..
quests
edit:SetScript("
:gsub("
level
and
[T.STEP]
:find("
arrival
true
card
first
 .."
NS.Route.
[1]=="
not 
text
notes
then
".. 
nil,
plain
place
row.
tip
class
goals
or{})do
%d+%.?%d
list
rest
,word
 your hearthstone",
"or"
x[T.
.group
add(
head
open
trip
false
[1]
 .. 
="number"
","
,e.kind=="elite
NS.
..(
,style
:sub(
HUES.
MUTED
chore
edit
)do
row
nil
`
`!NS=ForeverGuideNS
`.`^`:Text`%loadstring`%`?`^compiling `&`#`'
`!UI,P,T,State=`^UI,`^Progress,`=T,`^State
`!`E,call=UI.`E,UI.call
`!M={}
`^UICard.UI=M
`!GOLD,GREEN,BLUE,BRONZE,RED,`d="|cffffd24a`\|cff5dff6a`\|cff7eb3e0`\|cffe0b85a`\|cfff2604f`\|cffc4b496"
`!HUES={grey="|cffa89d90",green="|cff74d86e",yellow="|cfff7d84e",orange="|cfff7a05c",red="|cfff2604f"}
`!`" greyAt(`4)
`.`4<=5 `&`#0 `'
`.`4<=39 `&`#`4-math.floor(`4/10)-5 `'
`#`4-math.floor(`4/5)-1
`'
`!`" hue(q)
`!`4,me=type(q)=="table"`5 q`Y,State.`4()
`.type(`4)~`[`-type(me)~`[`&`#GOLD `'
`!d=`4-me
`#d>=5`%`cred `-d>=3`%`corange `-d>= -2`%`cyellow `-`4>greyAt(me)`5 `cgreen `-`cgrey
`'
`!VERBS={Kill=`9,Slay=`9,Loot=`9,Fight=`9,Avoid=`9,Find=`9,Collect=`9,Gather=`9,Hunt=`9}
`!`" paint(s,`1,ids)
s=s`3([%a'%- ]+) (%(%d+%-?%d*%))",`"(words,`4s)
`!pre,`)=""`Os
`!cut=words`*.*%f[%a]%l[%a'%-]*%s+()")
`.cut `&pre,`)=words`b1,cut-1)`Os`bcut)`'
`!space,`N=`)`*(%s*)(.*)$")
pre,`)=pre`Zspace,`N
`!`;=`)`*(%a+) ")
`.`;`%VERBS[`;]`&pre,`)=pre`Z`;`< ",`)`b#`;+2)`'
`.`?`)`7^%u")`&`#`i `'
`#pre`ZRED`Z`)`< `C`4s`<|r"
`')
`!`)s={}
f`-_,id`$ids `K
`!q=`1[id]
`.q`%q[3]`&`)s[#`)s+1]=q `'
`'
table.sort(`)s,`"(a,b)return#a[3]>#b[3]`')
`!used="|"
f`-_,q`$`)s`g
`.`?used`7|`Cq[3].."|",1,`9)`B
used=used`Zq[3].."|"
`!`U,`N=s`*(|c.-|r)(.*)$")
s=(`U `0(`N `-s):gsub(q[3]`3%p`\%%%0"),hue(q).."%0|r",1)
`'
`'
return(s`3%(%d[%d%.%-]*, ?%d[%d%.%-]*%)",BLUE`<%0|r"))
`'
`!`" idsOf(t)
`!out={}
f`-_,a`$t`(`g
`!id=a`>I"`5 a[4]`-a`Y`7[ATC]")`5 a[2]
`.id `&out[#out+1]=id `'
`'
`#out
`'
`!`" coloured(t,`1,`8)
`!s=`E(t[T.TEXT])
`!`;=t`(`Y
`.`8 `B
s=("\n`Cs)`3\n(%u[%a ]+:)`\\n`CBRONZE`<%1|r")`b2)
else`.`; `5(`;`>A"`-`;`>T")`B
s=s`3^([^%(:\n]+)",GREEN`<%1|r",1)
`'
`#paint(s,`1,idsOf(t))
`'
`!`" `F(`/)
`.`?`/`7^Town stop")`&`#`/ `'
`#`/`*(.-%))[%.:]")`-`/`*(.-)[%.:]%s")`-`/
`'
`" M.link()
`!`f=CreateFrame("EditBox",`DUI.frame)
UI.`f=`f
call(`f,"SetAutoFocus",`X)
UI.font(`f)
`!back=`f:CreateTexture(`D"BACKGROUND")
back:SetAllPoints();
(back.SetColorTexture `-back.SetTexture)(back,0.15,0.2,0.26,1)
`!all=`"(e)call(e,"HighlightText")`'
`2OnTextChanged",`"(e)
`.e:GetText()~=e.url `&e:SetText(e.url)`'
`')
`2OnEscapePressed",`"(e)e:ClearFocus()`')
`2OnEditFocusGained",all)
`2OnMouseUp",all)
`'
`" M.left(`h)
`#`E(`G`))`_`Gab`5oned `5" (ab`5oned)"`-`Gback `5" (fits you now)"`0 `d`<  `C`Gsteps
`_`Gsteps==1 `5" step`Q steps")`_`Gyards `5("  %d yd"):format(`Gyards)or"")
`_`Gminutes `5("  about %d min"):format(`Gminutes)`0(`Gguide `5"  in `C`Gguide `0"|r"
`'
`!`" label(q)
`#hue(q)`_type(q`Y)=`[`5"[`Cq`Y.."] "`0 q[3].."|r"
`'
`!`" beyond(`@)
`!who,at,`N=`@`*([^%(:\n]+) (%b()):%s*(.*)$")
`.`?who `-`?at`7`L*, ?`L*%)$")`&`#`@ `'
at=at`b2,-2)`3,?%s*`L*, ?`L*$`\")
`N=`N`*[^\n]-%.%s+(.+)$")`-`N`*[^\n]*\n(.+)$")or""
`.at~=""`&at=at`3^%l",string.upper)`_at`7[%.!?]$")`5"`Q.")`'
`#at `_at~=""`5 `N~=""`5" "`0 `N,who
`'
`!CHORES={L="Train spells",H="Set`PS="Use`PF="Get the flight path"}
`!`" told(`,)
`.`,.told==`i `B
`!build,out=`^`A[`,.id],`X
`.build `B
out={}
f`-id,n in pairs(build()`g
`.n.`Hs `-n.elite `&out[id]={n.`Hs or{},n.elite or{}}`'
`'
`'
`,.told=out
`'
`#`,.told `-`i
`'
`!`" mine(`H,`I)
`.`H.roles `-`H.dungeons `-`H.kind=="profession"`&`#`X `'
`.`?`H.`Ies `&`#`9 `'
f`-_,c`$`H.`Ies`g
`.c==`I `&`#`9 `'
`'
`#`X
`'
`" M.body(`+,add,t,held,`W,`,,mark,stops)
`!`U=`,`%`,.steps[t`6]
`!`1=`,`%`,.`1 or{}
`!`8=`=flag(`U,"A")
`!many=`W `5#`W>1
`+.from=`W`%`W.id `-t`6.."#`Ct[T.IDX]
`!`:=UI.`:
`.`?`: `-`:.id~=`+.from `-`:.`,~=`, or(`?many`%`:.task~=t)`B
`:={id=`+.from,`,=`,,task=t,`)=UI.`E(`^Planner.`)(t))}
UI.`:=`:
`'
`!`" say(v)
`.type(v)=="table"`&v=`=`@(v,`=character())`'
`#v`%`E(v)
`'
`!`" small(v,cut`a)
v=`?`8`%say(v)
`.v`%cut `&v=`F(v)`'
`.v `&`Tv`a or"small")`'
`'
`!learn=t`(`Y`5 t`(`Y`>L"
`!`/=`U`%`U.`/
`!`hs=`W or{{t=t,`V=`9}}
`!`J,seen={},{}
`+.`Fs={}
`!`" where(x,lead,inset`O)
`.not(`RMAP]`5 `RX])`&`#`'
`:[x]=`:[x]`-`^Ar`G`F({`RMAP],`RX],`RY]})
`!`F=lead`Z`:[x]`_lead==BLUE `5"|r`Q")
`T`F`<  00000 yd`\where"`O,`D`Dword`%`^Marks.`H,`Dinset)
`+.`Fs[#`+.`Fs+1]={#`+,`F,`RMAP],`RX],`RY]}
`'
`+`S="now"
`.held `-`8 `B
`T(held `5"Done: "`0(learn`%CHORES.L `-`8 `5"Go to `C`,.title `-`:.`)),"title")
`.held `&`T"Close the window `-walk on,`%the next task comes.`\here")`'
small(`/,`9)
`Tcoloured(t,`1,`8),`Dmark,`D`Dmark`%`^Marks.`H)
where(t,BLUE)
else
small(`/,`9,"lead")
`!`" sub(`@`a`O,arg,n,`H,g)`T`@`a`O,arg,n,`H,g,"in")`'
`!`M,on,all=`:.`M,{},{}
`.`?`M `-`:.step~=t`6`B
`M={}
f`-_,x`$`,`%`,.tasks `K
`.x`6==t`6`&`M[#`M+1]=x `'
`'
`:.`M,`:.step=`M,t`6
`'
f`-_,m`$`hs`g on[m.t]=m `'
f`-_,x`$`M`g
`!m=on[x]
`.m `B
on[x]=`i
else
`!st=P.status(x)
m=st~="na"`5{t=x,`V=st=="`V"}
`'
`.m `&all[#all+1]=m `'
`'
f`-_,m`$`hs`g
`.on[m.t]`&all[#all+1]=m `'
`'
`!`)d={}
f`-_,m`$all`g
`!x,`V=m.t,m.`V
`!`@=`E(`RTEXT])
`!_,who=beyond(`@)
`!`H=`V `5(`@~=""`5 `@`<\n`Q")
`_x`(`Y`5 x`(`Y`>L"`5"Open the training `M: this ticks when you close it.\n"`0"Shift-click: tick it by h`5."`-`i
`!from=#`+
`!`" `h(`),sign)
`.`?`V `&`)=`d`Z`)`3|c%x%x%x%x%x%x%x%x`\")`3|r`\").."|r  `CGREEN`<Done|r"`'
`T`),"quest",`V `5"entry"`-`D`V`%x `-`D`D`H,`Dsign)
`'
`!`e
f`-_,a`$x`(`g
`!q=(a`>T"`-a`>A")`5 `1[a[2]]
`.q`%q[3]`B
`h(label(q)`_who`%`d`<  `Cwho`<|r`Q"),a`>T"`5"q-turnin`Qq-accept")
`'
`e=`e `-CHORES[a`Y]
`'
`.`e `&`h(`e `_who`%from==#`+`%`d`<  `Cwho`<|r`Q"),"box")`'
`!at
UI.`JOf({m},`1,sub,`J,seen,`"(q)
at=#`++1
`h(label(`1[q]or{`D`Dtostring(q)}),"q-todo")
`.`)d[q]`&at= -at `'
`)d[q]=`9
`')
`.at`%at<0 `5#`+== -at `&`+[#`+]=`i `'
if#`+==from `B
`!`;=x`(`Y
`h(UI.`E(`^Planner.`)(x)),`;`%`;`Y`7[IX]")`5"q-todo`Qq-go")
`'
`.x==t `&where(x,"`\in",mark)`'
`'
`'
`+`S="`H"
`.`W`%`W.also`Y`B
`T"Also here, f`-later`\`U")
UI.`JOf(`W.also,`1,add,`J,seen,`9)
`'
`+.`J=`J`Y`5 `J `-`i
`.`^db.`Hs~=`X`%`?`8`%`, `B
`!n=0
`!`" `H(`@,c`O)
n=n+1
`.n<=4 `&`Tc`Zword`<|r`Cpaint(`E(`@),`1),"`@")`'
`'
f`-line in((say(`U`%`U.`A)`0"\n"):gmatch("(.-)\n"`g
`.line~=""`5 `?line`7^Train your [%w ]+ spells%.?$")`&`H(line,BLUE,"Tip: ")`'
`'
`!`A=told(`,)
`A=`A`%`A[t`6]
`!`I=`=character().`I
f`-_,e`$`A`%`A`Y`K
`.mine(e,`I)`&`H(e.`@`]"`5 RED `-BLUE`]"`5"Elite: `QTip: ")`'
`'
f`-_,e`$`A`%`A[2]`K
`!`)="Elite, "`_e.`) or"a strong one")`_e`S `5" (group of `Ce`S`<)"`0": "
`!any=`X
f`-_,x`$e.`Hs `K
`.mine(x,`I)`B
any=`9
`H(x.`@,RED,`))
`'
`'
`.`?any `&`H("bring help.",RED,`))`'
`'
`'
`+`S=`i
`'
]==]
