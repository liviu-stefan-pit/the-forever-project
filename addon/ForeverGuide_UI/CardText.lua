-- Generated from Card.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.cardText = [==[
local 
function
 and 
return 
then
end
:match("^
 in ipairs(
[T.ACTIONS]
quests
:find("
name
nil,
head
and
or 
first
if 
[1]=="
sub(
=true
edit:SetScript("
items
"Train your abilities"
or"")..
text
plain(x[T.TEXT]
level
not 
arrival
more
place
 .."
rest
NS.Planner.
route
","page","steps
add(
card
".. 
small
"or"
 in this step
trip
row.
NS.Route.
goals
from
line
out[#out+1]=
","
[1]
plain
%d+%.?%d
[T.STEP]
q[3].."|
where
lead
sentences(
,style,word,arg,n
.group=
st=="
x[T.
return
)..
edit
"q-todo
steps
NS.
,sign
 ..
`
`!NS=ForeverGuideNS
`2`f`GText`#loadstring`#`=`fcompiling `% `$`&
`!UI,P,T,State=`fUI,`fProgress,`NT,`fState
`!`U,call=UI.`U,UI.call
`!M={}
`fUICard.UI=M
`!GOLD,GREEN,BLUE,BRONZE,RED,MUTED="|cffffd24a`S|cff5dff6a`S|cff7eb3e0`S|cffe0b85a`S|cfff2604f`S|cffc4b496"
`!HUES={grey="|cffa89d90",green="|cff74d86e",yellow="|cfff7d84e",orange="|cfff7a05c",red="|cfff2604f"}
`!`" greyAt(`<)
`2`<<=5 `% `$0 `&
`2`<<=39 `% `$`<-math.floor(`</10)-5 `&
`$`<-math.floor(`</5)-1
`&
`!`" hue(q)
`!`<,me=type(q)=="table"`/ q`T,State.`<()
`2type(`<)~="number"`0type(me)~="number"`% `$GOLD `&
`!d=`<-me
`$d>=5`#HUES.red `0d>=3`#HUES.orange `0d>= -2`#HUES.yellow `0`<>greyAt(me)`/ HUES.green `0HUES.grey
`&
`!VERBS={Kill`5,Slay`5,Loot`5,Fight`5,Avoid`5,Find`5,Collect`5,Gather`5,Hunt`5}
`!`" paint(s,`*,ids)
s=s:g`4"([%a'%- ]+) (%(%d+%-?%d*%))",`"(words,`<s)
`!pre,`,="",words
`!cut=words`'.*%f[%a]%l[%a'%-]*%s+()")
`2cut `% pre,`,=words:`41,cut-1),words:`4cut)`&
`!space,`B=`,`'(%s*)(.*)$")
pre,`,=pre`h space,`B
`!`1=`,`'(%a+) ")
`2`1`#VERBS[`1]`% pre,`,=pre`h `1`A ",`,:`4#`1+2)`&
`2`=`,`+^%u")`% `$nil `&
`$pre`h RED`h `,`A `H`<s`A|r"
`&)
`!`,s={}
f`0_,id`(ids or{})do
`!q=`*[id]
`2q`#q[3]`% `,s[#`,s+1]=q `&
`&
table.sort(`,s,`"(a,b)`a#a[3]>#b[3]`&)
`!used="|"
f`0_,q`(`,s)do
`2`=used`+|`H`X",1,true)`%
used=used`h `X"
`!`.,`B=s`'(|c.-|r)(.*)$")
s=(`. `9(`B `0s):g`4q[3]:g`4"%p`S%%%0"),hue(q`b"%0|r",1)
`&
`&
`a(s:g`4"%(%d[%d%.%-]*, ?%d[%d%.%-]*%)",BLUE`A%0|r"))
`&
`!`" idsOf(t)
`!out={}
f`0_,a`(t`))do
`!id=a`3I"`/ a[4]`0a`T`+[ATC]")`/ a[2]
`2id `% `Rid `&
`&
`$out
`&
`!`" coloured(t,`*,`>)
`!s=`U(t[T.TEXT])
`!`1=t`)`T
`2`> `%
s=("\n`Hs):g`4"\n(%u[%a ]+:)`S\n`HBRONZE`A%1|r"):`42)
else`2`1 `/(`1`3A"`0`1`3T")`%
s=s:g`4"^([^%(:\n]+)",GREEN`A%1|r",1)
`&
`$paint(s,`*,idsOf(t))
`&
`!`" `Z(`:)
`!`.,`B=`:`'([^:\n]+):%s+(.+)$")
`2`. `/#`.<=70`#`=`.`+[%.!?] ")`% `$`.,`B `&
`$`-`:
`&
`!`" `[s,most)
`!out,`P={},1
while#out<most-1 do
`!stop=s`+[%.!?] +%u",`P)
`2`=stop `% break `&
`Rs:`4`P,stop)
`P=s`+%u",stop+1)
`&
`Rs:`4`P)
`$out
`&
`!`" `@(`.ing)
`2`=`.ing`+^Town stop")`% `$`.ing `&
`$`.ing`'(.-%))[%.:]")`0`.ing`'(.-)[%.:]%s")`0`.ing
`&
`" M.link()
`!`c=CreateFrame("EditBox",`-UI.frame)
UI.`c=`c
call(`c,"SetAutoFocus",false)
UI.font(`c)
`!back=`c:CreateTexture(`-"BACKGROUND")
back:SetAllPoints();
(back.SetColorTexture `0back.SetTexture)(back,0.15,0.2,0.26,1)
`!all=`"(e)call(e,"HighlightText")`&
`6OnTextChanged",`"(e)
`2e:GetText()~=e.url `% e:SetText(e.url)`&
`&)
`6OnEscapePressed",`"(e)e:ClearFocus()`&)
`6OnEditFocusGained",all)
`6OnMouseUp",all)
`&
`" M.left(row)
`$`U(`M`,`b(`Mab`/oned `/" (ab`/oned)"`0`Mback `/" (fits you now)"`9 MUTED`A  `H`M`e
..(`M`e==1 `/" step`J `e"`b(`Myards `/("  %d yd"):format(`Myards)or"")
..(`Mminutes `/("  about %d min"):format(`Mminutes)`9(`Mguide `/"  in `H`Mguide `9"|r"
`&
`!`" label(q)
`$hue(q`b(type(q`T)=="number"`/"[`Hq`T.."] "`9 `Xr"
`&
`!`" beyond(`:)
`!who,at,`B=`:`'([^%(:\n]+) (%b()):%s*(.*)$")
`2`=who `0`=at`+`V*, ?`V*%)$")`% `$`: `&
at=at:`42,-2):g`4",?%s*`V*, ?`V*$`S")
`B=`B`'[^\n]-%.%s+(.+)$")`0`B`'[^\n]*\n(.+)$")or""
`2at~=""`% at=at:g`4"^%l",string.upper`b(at`+[%.!?]$")`/"`J.")`&
`$at`h(at~=""`/ `B~=""`/" "`9 `B,who
`&
`" M.body(`7,add,t,held,`L,`D,mark,stops)
`!`.=`D`#`D.`e[t`W]
`!`*=`D`#`D.`* or{}
`!`>=`Nflag(`.,"A")
`!many=`L `/#`L>1
`7.`P=`L`#`L.id `0t`W.."#`Ht[T.IDX]
`!`G=UI.`G
`2`=`G `0`G.id~=`7.`P `0`G.`D~=`D or(`=many`#`G.task~=t)`%
`G={id=`7.`P,`D=`D,task=t,`,=UI.`U(`C`,(t))}
UI.`G=`G
`&
`!`" say(v)
`2type(v)=="table"`% v=`N`:(v,`Ncharacter())`&
`$v`#`U(v)
`&
`!`" `I(v,cut,style)
v=`=`>`#say(v)
`2v`#cut `% v=`@(v)`&
`2v `% `Fv,style or"`I")`&
`&
`!learn=t`)`T`/ t`)`T`3L"
`!`.ing=`.`#`..`.ing
`!rows=`L or{{t=t,open`5}}
`!`O,seen={},{}
`7.`@s={}
`!`" `Y(x,`Z,inset)
`2not(`_MAP]`/ `_X])`% `$`&
`G[x]=`G[x]`0`fAr`M`@({`_MAP],`_X],`_Y]})
`!`@=`Z`h `G[x]..(`Z==BLUE `/"|r`J")
`F`@`A  00000 yd`S`Y",`-`-`-`-`-inset)
`7.`@s[#`7.`@s+1]={#`7,`@,`_MAP],`_X],`_Y]}
`&
`7`]"now"
`2held `0`> `%
`F(held `/"Done: "`9(learn `/`8`0`> `/"Go to `H`D.title `0`G.`,),"title")
`2held `% `F"Close the window `0walk on,`#the next task comes.`Shere")`&
`I(`.ing,true)
`Fcoloured(t,`*,`>),`-mark,`-`-mark`#`fMarks.tip)
`Y(t,BLUE)
else
`I(`.ing,true,"`Z")
`!`" `4`:`\,tip,g)`F`:`\,tip,g,"in")`&
`!said,counted={},{}
`!`" tipOf(x)
`!`:=`;)
`a(`:~=""`/ `:`A\n"`9"Shift-click: tick it by h`/."
`&
UI.`OOf(rows,`*,sub,`O,seen,`"(q,m)
counted[m.t]`5
`Flabel(`*[q]),"quest",m.open `/"entry"`0`-m.open`#m.t `0`-`-m.open`#tipOf(m.t)`0`-`-`d")
`&)
f`0_,m`(rows)do
`!x=m.t
`2m.open `%
`!`:=`;)
`!`?,who=beyond(`:)
`!tip,`P=tipOf(x),#`7
`!`" entry(`,`g)`F`,,"quest`Sentry",x,`-tip,`-sign)`&
f`0_,a`(x`))do
`!q=(a`3T"`0a`3A")`/ `*[a[2]]
`2q`#q[3]`%
entry(label(q),a`3T"`/"q-turnin`Jq-accept")
`2who `% `4(a`3T"`/"Turn in to `JAccept `P "`b who,"`Q")`&
`&
`&
`!talks=#`7>`P
`2`=talks`#`=counted[x]`%
`!`1=x`)`T
entry(learn`#x==t `/`8`0UI.`U(`C`,(x)),`1`#`1`T`+[IX]")`/`d`Jq-go")
`&
`2not(talks`#who)`% `?=`: `&
`2`?~=""`/ `=said[`?]`%
said[`?]`5
`!way,`B=`Z(`?)
`2way`#`=talks `% `4way,"`Z")else `B=`? `&
f`0_,`Q`(`[(`B:g`4"\n`S ")),3))do
`4paint(`Q,`*,idsOf(x)),talks `/"`I`J`:",mark,`-`-mark`#`fMarks.tip)
`&
`&
`2learn`#x==t `% `4"Open the training list`#buy what you want to use. Looking is enough: this ticks when you close it.`S`I")`&
`Y(x,many`#x==t`#GOLD`AArrow: |r`J`Sin")
`&
`&
`&
`7`]"tip"
`2`L`#`L.also`T`%
`F"Also here, f`0later`S`.")
UI.`OOf(`L.also,`*,add,`O,seen,true)
`&
`7.`O=`O`T`/ `O `0nil
`2`fdb.tips=`5 `% `I(`.`#`..notes,`-"`:")`&
`7`]"step"
`!G,shown,`1,last=`Cat()
`2G`#shown`#`=held`#`=`>`#G.tasks[shown]`W==t`W`%
`!on,`?={},0
f`0_,m`(rows)do on[m.t]`5 `&
f`0i=`1,last do
`!x,st=`Crow(i)
`2x`#`=on[x]`/(`^can"`0`^open"`0`^blocked"`0`^later")`/ x`)`T`%
`?=`?+1
`2`?==1 `% `F"Next`K`S`.")`&
`2`?<=5 `%
`!`Q`g=M.brief(x,`*,st)
`F`?`A. `H`Q,"row`Sgo",x,`-`;`b"\nClick: do this one now.",`-sign)
`&
`&
`&
`2`?>5 `% `F"+`H`?-5`A `?`Srow`E")`&
`&
`2many `%
`2`L.others>0 `%
`F`L.others`h(`L.others==1 `/" `? `@`J `? `@s"`b"`K can be done now.`S`I`E")
`&
else`2stops>1`#`=held `%
`F"Nea`B `1: `Hstops`A `@s`K are open now.`S`I`E")
`&
`7`]nil
`&
`!VERB={A="Take ",T="H`/ in ",C=""}
`" M.brief(x,`*,st)
`!acts=x`)
`!`:=`;)`'[^\n]*")
`!note=`^blocked"`/ MUTED`A  needs a quest `1|r"`0`^later"`/ MUTED`A  later|r`J"
`2acts`T`3L"`% `a`8.. note,"q-go"`&
`!`,s`g,verb,seen={},`-`-{}
f`0_,a`(acts)do
`!id=a`3I"`/ a[4]`0a`T`+[ATC]")`/ a[2]
`!q=id`#`*[id]
`2q`#q[3]`/ `=seen[id]`%
seen[id]`5
`,s[#`,s+1]=hue(q`b `Xr"
sign=sign or(a`3T"`/"q-turnin"`0a`3A"`/"q-accept`Jq-todo")
verb=verb `0VERB[a`T]or""
`&
`&
`!_,who=beyond(`:)
`!`Y=who `0`Z(`:)
`2`,s`T`%
`$verb`h table.concat(`,s,", "`b(`Y`#MUTED`A  `H`Y`A|r"`9 note`g
`&
`!_,body=`Z(`:)
`!`Q=`[body,2)`T
if#`Q>70 `% `Q=(`Q:`41,70)`'(.+) ")`0`Q:`41,70)`b"..."`&
`$paint(`Q,`*,idsOf(x)`b note,acts`T`T`+[IX]")`/`d`Jq-go"
`&
]==]
