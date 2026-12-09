-- Generated from Card.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.cardText = [==[
local 
function
 and 
return 
then
 in ipairs(
end
:match("^
[T.ACTIONS]
quests
:find("
level
nil,
name
or 
head
and
=true
[1]=="
sub(
edit:SetScript("
first
items
if 
"Train your abilities"
or"")..
text
plain(x[T.TEXT]
not 
arrival
 .."
more
rest
NS.Planner.
route
card
place
"or"
.. 
add(
row.
NS.Route.
goals
from
line
out[#out+1]=
[1]
","
plain
%d+%.?%d
[T.STEP]
q[3].."|
small
where
lead
sentences(
trip
,style,word,arg,n
.group=
st=="
x[T.
="number"
return
edit
"q-todo
NS.
,sign
)..
+1]=
 or
`
`!NS=ForeverGuideNS
`8`c`DText`#loadstring`#`=`ccompiling `% `$`'
`!UI,P,T,State=`cUI,`cProgress,`JT,`cState
`!`Q,call=UI.`Q,UI.call
`!M={}
`cUICard.UI=M
`!GOLD,GREEN,BLUE,BRONZE,RED,MUTED="|cffffd24a`P|cff5dff6a`P|cff7eb3e0`P|cffe0b85a`P|cfff2604f`P|cffc4b496"
`!HUES={grey="|cffa89d90",green="|cff74d86e",yellow="|cfff7d84e",orange="|cfff7a05c",red="|cfff2604f"}
`!`" greyAt(`,)
`8`,<=5 `% `$0 `'
`8`,<=39 `% `$`,-math.floor(`,/10)-5 `'
`$`,-math.floor(`,/5)-1
`'
`!`" hue(q)
`!`,,me=type(q)=="table"`1 q`O,State.`,()
`8type(`,)~`^`/type(me)~`^`% `$GOLD `'
`!d=`,-me
`$d>=5`#HUES.red `/d>=3`#HUES.orange `/d>= -2`#HUES.yellow `/`,>greyAt(me)`1 HUES.green `/HUES.grey
`'
`!VERBS={Kill`2,Slay`2,Loot`2,Fight`2,Avoid`2,Find`2,Collect`2,Gather`2,Hunt`2}
`!`" paint(s,`*,ids)
s=s:g`4"([%a'%- ]+) (%(%d+%-?%d*%))",`"(words,`,s)
`!pre,`.="",words
`!cut=words`(.*%f[%a]%l[%a'%-]*%s+()")
`8cut `% pre,`.=words:`41,cut-1),words:`4cut)`'
`!space,`A=`.`((%s*)(.*)$")
pre,`.=pre `Gspace,`A
`!`6=`.`((%a+) ")
`8`6`#VERBS[`6]`% pre,`.=pre `G`6`? ",`.:`4#`6+2)`'
`8`=`.`+^%u")`% `$nil `'
`$pre `GRED `G`.`? "`G`,s`?|r"
`')
`!`.s={}
f`/_,id`&ids`g{})do
`!q=`*[id]
`8q`#q[3]`% `.s[#`.s`fq `'
`'
table.sort(`.s,`"(a,b)`_#a[3]>#b[3]`')
`!used="|"
f`/_,q`&`.s)do
`8`=used`+|"`G`T",1,true)`%
used=used `G`T"
`!`0,`A=s`((|c.-|r)(.*)$")
s=(`0 `:(`A `/s):g`4q[3]:g`4"%p`P%%%0"),hue(q`e"%0|r",1)
`'
`'
`_(s:g`4"%(%d[%d%.%-]*, ?%d[%d%.%-]*%)",BLUE`?%0|r"))
`'
`!`" idsOf(t)
`!out={}
f`/_,a`&t`))do
`!id=a`3I"`1 a[4]`/a`O`+[ATC]")`1 a[2]
`8id `% `Nid `'
`'
`$out
`'
`!`" coloured(t,`*,`>)
`!s=`Q(t[T.TEXT])
`!`6=t`)`O
`8`> `%
s=("\n"`Gs):g`4"\n(%u[%a ]+:)`P\n"`GBRONZE`?%1|r"):`42)
else`8`6 `1(`6`3A"`/`6`3T")`%
s=s:g`4"^([^%(:\n]+)",GREEN`?%1|r",1)
`'
`$paint(s,`*,idsOf(t))
`'
`!`" `W(`;)
`!`0,`A=`;`(([^:\n]+):%s+(.+)$")
`8`0 `1#`0<=70`#`=`0`+[%.!?] ")`% `$`0,`A `'
`$`-`;
`'
`!`" `Xs,most)
`!out,`L={},1
while#out<most-1 do
`!stop=s`+[%.!?] +%u",`L)
`8`=stop `% break `'
`Ns:`4`L,stop)
`L=s`+%u",stop+1)
`'
`Ns:`4`L)
`$out
`'
`!`" `E(`0ing)
`8`=`0ing`+^Town stop")`% `$`0ing `'
`$`0ing`((.-%))[%.:]")`/`0ing`((.-)[%.:]%s")`/`0ing
`'
`" M.link()
`!`a=CreateFrame("EditBox",`-UI.frame)
UI.`a=`a
call(`a,"SetAutoFocus",false)
UI.font(`a)
`!back=`a:CreateTexture(`-"BACKGROUND")
back:SetAllPoints();
(back.SetColorTexture `/back.SetTexture)(back,0.15,0.2,0.26,1)
`!all=`"(e)call(e,"HighlightText")`'
`5OnTextChanged",`"(e)
`8e:GetText()~=e.url `% e:SetText(e.url)`'
`')
`5OnEscapePressed",`"(e)e:ClearFocus()`')
`5OnEditFocusGained",all)
`5OnMouseUp",all)
`'
`" M.left(row)
`$`Q(`I`.`e(`Iab`1oned `1" (ab`1oned)"`/`Iback `1" (fits you now)"`: MUTED`?  "`G`Isteps
..(`Isteps==1 `1" step`F steps"`e(`Iyards `1("  %d yd"):format(`Iyards)or"")
..(`Iminutes `1("  about %d min"):format(`Iminutes)`:(`Iguide `1"  in "`G`Iguide `:"|r"
`'
`!`" label(q)
`$hue(q`e(type(q`O)=`^`1"["`Gq`O.."] "`: `Tr"
`'
`!`" beyond(`;)
`!who,at,`A=`;`(([^%(:\n]+) (%b()):%s*(.*)$")
`8`=who `/`=at`+`R*, ?`R*%)$")`% `$`; `'
at=at:`42,-2):g`4",?%s*`R*, ?`R*$`P")
`A=`A`([^\n]-%.%s+(.+)$")`/`A`([^\n]*\n(.+)$")or""
`8at~=""`% at=at:g`4"^%l",string.upper`e(at`+[%.!?]$")`1"`F.")`'
`$at ..(at~=""`1 `A~=""`1" "`: `A,who
`'
`" M.body(`7,add,t,held,`Y,`C,mark,stops)
`!`0=`C`#`C.steps[t`S]
`!`*=`C`#`C.`*`g{}
`!`>=`Jflag(`0,"A")
`!many=`Y `1#`Y>1
`7.`L=`Y`#`Y.id `/t`S.."#"`Gt[T.IDX]
`!`D=UI.`D
`8`=`D `/`D.id~=`7.`L `/`D.`C~=`C`g(`=many`#`D.task~=t)`%
`D={id=`7.`L,`C=`C,task=t,`.=UI.`Q(`B`.(t))}
UI.`D=`D
`'
`!`" say(v)
`8type(v)=="table"`% v=`J`;(v,`Jcharacter())`'
`$v`#`Q(v)
`'
`!`" `U(v,cut,style)
v=`=`>`#say(v)
`8v`#cut `% v=`E(v)`'
`8v `% `Hv,style`g"`U")`'
`'
`!learn=t`)`O`1 t`)`O`3L"
`!`0ing=`0`#`0.`0ing
`!rows=`Y`g{{t=t,open`2}}
`!`K,seen={},{}
`7.`Es={}
`!`" `V(x,`W,inset)
`8not(`]MAP]`1 `]X])`% `$`'
`D[x]=`D[x]`/`cAr`I`E({`]MAP],`]X],`]Y]})
`!`E=`W `G`D[x]..(`W==BLUE `1"|r`F")
`H`E`?  00000 yd`P`V",`-`-`-`-`-inset)
`7.`Es[#`7.`Es`f{#`7,`E,`]MAP],`]X],`]Y]}
`'
`7`["now"
`8held `/`> `%
`H(held `1"Done: "`:(learn `1`9`/`> `1"Go to "`G`C.title `/`D.`.),"title")
`8held `% `H"Close the window `/walk on,`#the next task comes.`Phere")`'
`U(`0ing,true)
`Hcoloured(t,`*,`>),`-mark,`-`-mark`#`cMarks.tip)
`V(t,BLUE)
else
`U(`0ing,true,"`W")
`!`" `4`;`Z,tip,g)`H`;`Z,tip,g,"in")`'
`!said,counted={},{}
`!`" tipOf(x)
`!`;=`<)
`_(`;~=""`1 `;`?\n"`:"Shift-click: tick it by h`1."
`'
UI.`KOf(rows,`*,sub,`K,seen,`"(q,m)
counted[m.t]`2
`Hlabel(`*[q]or{`-`-tostring(q)}),"quest",m.open `1"entry"`/`-m.open`#m.t `/`-`-m.open`#tipOf(m.t)`/`-`-`b")
`')
f`/_,m`&rows)do
`!x=m.t
`8m.open `%
`!`;=`<)
`!`@,who=beyond(`;)
`!tip,`L=tipOf(x),#`7
`!`" entry(`.`d)`H`.,"quest`Pentry",x,`-tip,`-sign)`'
f`/_,a`&x`))do
`!q=(a`3T"`/a`3A")`1 `*[a[2]]
`8q`#q[3]`%
entry(label(q),a`3T"`1"q-turnin`Fq-accept")
`8who `% `4(a`3T"`1"Turn in to `FAccept `L ")`Gwho,"`M")`'
`'
`'
`!talks=#`7>`L
`8`=talks`#`=counted[x]`%
`!`6=x`)`O
entry(learn`#x==t `1`9`/UI.`Q(`B`.(x)),`6`#`6`O`+[IX]")`1`b`Fq-go")
`'
`8not(talks`#who)`% `@=`; `'
`8`@~=""`1 `=said[`@]`%
said[`@]`2
`!way,`A=`W(`@)
`8way`#`=talks `% `4way,"`W")else `A=`@ `'
f`/_,`M`&`X(`A:g`4"\n`P ")),3))do
`4paint(`M,`*,idsOf(x)),talks `1"`U`F`;",mark,`-`-mark`#`cMarks.tip)
`'
`'
`8learn`#x==t `% `4"Open the training list`#buy what you want to use. Looking is enough: this ticks when you close it.`P`U")`'
`V(x,many`#x==t`#GOLD`?Arrow: |r`F`Pin")
`'
`'
`'
`7`["tip"
`8`Y`#`Y.also`O`%
`H"Also here, f`/later`P`0")
UI.`KOf(`Y.also,`*,add,`K,seen,true)
`'
`7.`K=`K`O`1 `K `/nil
`8`cdb.tips=`2 `% `U(`0`#`0.notes,`-"`;")`'
`7`["step"
`!G,shown,`6,last,_,_,_,_,_,cur=`Bat()
`8G`#shown`#`=held`#`=`>`#G.tasks[shown]`S==t`S`%
`!on,`@,list={},0,{}
f`/_,m`&rows)do on[m.t]`2 `'
f`/_,p`&cur`#cur.seq`g{})do list[#list`fp`O`'
f`/i=`6,last do list[#list`fi `'
f`/_,i`&list)do
`!x,st,`,=`Brow(i)
`8x`#`=on[x]`1(`\can"`/`\open"`/`\blocked"`/`\later")`1 x`)`O`%
on[x]`2
`@=`@+1
`8`@==1 `% `Hcur `1"Then`FNext in this step`P`0")`'
`8`@<=5 `%
`!`M`d=M.brief(x,`*,st,`,)
`H`@+1`?. "`G`M,"row`Pgo",x,`-`<`e"\nClick: do this one now.",`-sign)
`'
`'
`'
`8`@>5 `% `H"+"`G`@-5`? `@`Prow`Ppage`Psteps")`'
`'
`7`[nil
`'
`!VERB={A="Take ",T="H`1 in ",C=""}
`" M.brief(x,`*,st,`,)
`!acts=x`)
`!`;=`<)`([^\n]*")
`!note=`\blocked"`1 MUTED`?  needs a quest `6|r"`/`\later"`1 MUTED`?  later, at `, "..(`,`g"?"`e"|r`F"
`8acts`O`3L"`% `_`9`Gnote,"q-go"`'
`!`.s`d,verb,seen={},`-`-{}
f`/_,a`&acts)do
`!id=a`3I"`1 a[4]`/a`O`+[ATC]")`1 a[2]
`!q=id`#`*[id]
`8q`#q[3]`1 `=seen[id]`%
seen[id]`2
`.s[#`.s`fhue(q)`G`Tr"
sign=sign`g(a`3T"`1"q-turnin"`/a`3A"`1"q-accept`Fq-todo")
verb=verb `/VERB[a`O]or""
`'
`'
`!_,who=beyond(`;)
`!`V=who `/`W(`;)
`8`.s`O`%
`$verb `Gtable.concat(`.s,", "`e(`V`#MUTED`?  "`G`V`?|r"`: note`d
`'
`!_,body=`W(`;)
`!`M=`Xbody,2)`O
if#`M>70 `% `M=(`M:`41,70)`((.+) ")`/`M:`41,70)`e"..."`'
`$paint(`M,`*,idsOf(x))`Gnote,acts`O`O`+[IX]")`1`b`Fq-go"
`'
]==]
