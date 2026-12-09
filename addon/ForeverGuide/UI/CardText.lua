-- Generated from Card.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.cardText = [==[
local 
 in ipairs(
function
return 
 and 
then 
end
[T.ACTIONS]
for _,
quests
name
:gsub("
:find("
:match("^
if not 
items
route
true
and
line
heading
or"")..
 or 
if 
edit:SetScript("
card
level
text
then
[T.STEP]
arrival
first
 .."
[1]=="
%d+%.?%d
or{})do
NS.Route.
plain(
goals,seen,
notes
".. 
nil,
+1]=
rest
trip
row.
sub(
","")
tip
class
from
open
or 
x[T.
[1]
UI.goalsOf(
false
hints
list
math.floor(
table
,word
)do
 your hearthstone",
"or"
.group
[id]
add(
head
idsOf(
others
q[3]
%l",string.upper)
(.*)$")
not 
NS.
..(
","
edit
 or
return
=="
row
 ..
nil
`
`!NS=ForeverGuideNS
`8`m`:Text`%loadstring`%`l`mcompiling `&`$`'
`!UI,P,T,State=`mUI,`mProgress,`ET,`mState
`!plain,call=UI.plain,UI.call
`!M={}
`mUICard.UI=M
`!GOLD,GREEN,BLUE,BRONZE,RED,MUTED="|cffffd24a`o|cff5dff6a`o|cff7eb3e0`o|cffe0b85a`o|cfff2604f`o|cffc4b496"
`!HUES={grey="|cffa89d90",green="|cff74d86e",yellow="|cfff7d84e",orange="|cfff7a05c",red="|cfff2604f"}
`!`# greyAt(`;)
`8`;<=5 `&`$0 `'
`8`;<=39 `&`$`;-`\`;/10)-5 `'
`$`;-`\`;/5)-1
`'
`!`# hue(q)
`!`;,me=type(q)`s`]"`3 q`W,State.`;()
`8type(`;)~="number"`Utype(me)~="number"`&`$GOLD `'
`!d=`;-me
`$d>=5`%HUES.red`7d>=3`%HUES.orange`7d>= -2`%HUES.yellow`7`;>greyAt(me)`3 HUES.green`7HUES.grey
`'
`!VERBS={Kill=`2,Slay=`2,Loot=`2,Fight=`2,Avoid=`2,Find=`2,Collect=`2,Gather=`2,Hunt=`2}
`!`# paint(s,`*,ids)
s=s`,([%a'%- ]+) (%(%d+%-?%d*%))",`#(words,`;s)
`!pre,`+=""`^s
`!cut=words`..*%f[%a]%l[%a'%-]*%s+()")
`8cut `&pre,`+=words:`O1,cut-1)`^s:`Ocut)`'
`!space,`L=`+`.(%s*)`k
pre,`+=pre`u space,`L
`!`@=`+`.(%a+) ")
`8`@`%VERBS[`@]`&pre,`+=pre`u `@`A ",`+:`O#`@+2)`'
`/`+`-^%u")`&`$`v `'
`$pre`u RED`u `+`A `I`;s`A|r"
`')
`!`+s={}
`)id`"ids `D
`!q=`*`d
`8q`%`i`&`+s[#`+s`Kq `'
`'
`].sort(`+s,`#(a,b)`r#a[3]>#b[3]`')
`!used="|"
`)q`"`+s`_
`/used`-|`I`i.."|",1,`2)`=
used=used`u `i.."|"
`!`f,`L=s`.(|c.-|r)`k
s=(`f `6(`L`7s):g`O`i`,%p`o%%%0"),hue(q).."%0|r",1)
`'
`'
`r(s`,%(%d[%d%.%-]*, ?%d[%d%.%-]*%)",BLUE`A%0|r"))
`'
`!`# `gt)
`!out={}
`)a`"t`(`_
`!id=a`BI"`3 a[4]`Ua`W`-[ATC]")`3 a[2]
`8id `&out[#out`Kid `'
`'
`$out
`'
`!`# coloured(t,`*,`?)
`!s=`Ft[T.TEXT])
`!`@=t`(`W
`8`? `=
s=("\n`Is)`,\n(%u[%a ]+:)`o\n`IBRONZE`A%1|r"):`O2)
else`8`@ `3(`@`BA"`U`@`BT")`=
s=s`,^([^%(:\n]+)",GREEN`A%1|r",1)
`'
`$paint(s,`*,`gt))
`'
`!`# place(`5)
`/`5`-^Town stop")`&`$`5 `'
`$`5`.(.-%))[%.:]")`U`5`.(.-)[%.:]%s")`U`5
`'
`# M.link()
`!`p=CreateFrame("EditBox",`JUI.frame)
UI.`p=`p
call(`p,"SetAutoFocus",`Y)
UI.font(`p)
`!back=`p:CreateTexture(`J"BACKGROUND")
back:SetAllPoints();
(back.SetColorTexture`7back.SetTexture)(back,0.15,0.2,0.26,1)
`!all=`#(e)call(e,"HighlightText")`'
`9OnTextChanged",`#(e)
`8e:GetText()~=e.url `&e:SetText(e.url)`'
`')
`9OnEscapePressed",`#(e)e:ClearFocus()`')
`9OnEditFocusGained",all)
`9OnMouseUp",all)
`'
`# M.left(`t)
`$`F`N`+)`n`Nab`3oned `3" (ab`3oned)"`U`Nback `3" (fits you now)"`6 MUTED`A  `I`Nsteps
`n`Nsteps==1 `3" step`b steps")`n`Nyards `3("  %d yd"):format(`Nyards)or"")
`n`Nminutes `3("  about %d min"):format(`Nminutes)`6(`Nguide `3"  in `I`Nguide `6"|r"
`'
`!`# label(q)
`$hue(q)`ntype(q`W)`snumber"`3"[`Iq`W.."] "`6 `i.."|r"
`'
`!`# beyond(`<)
`!who,at,`L=`<`.([^%(:\n]+) (%b()):%s*`k
`/who`7`lat`-`C*, ?`C*%)$")`&`$`< `'
at=at:`O2,-2)`,,?%s*`C*, ?`C*$`P
`L=`L`.[^\n]-%.%s+(.+)$")`U`L`.[^\n]*\n(.+)$")or""
`8at~=""`&at=at`,^`j`nat`-[%.!?]$")`3"`b.")`'
`$at `nat~=""`3 `L~=""`3" "`6 `L,who
`'
`!`# `+s(`4,`+)
`!a,b=`4:find(`+,1,`2)
`$a`%`l`4:`Oa-1,a-1)`-%a")`3 `l`4:`Ob+1,b+1)`-%a")
`'
`!`# bare(s,own)
`!low=s:lower()
`8not(low`-accept",1,`2)`Ulow`-turn in",1,`2))`&`$`Y `'
`)`+`"own`_ s=s:g`O`+`,%p`o%%%0"),"")`'
`$s:lower()`,turn in`P`,%f[%a]accept%f[%A]`P`,%f[%a]`3%f[%A]`P`,%f[%a]`=%f[%A]`P
`,[%p%s]`P`s"
`'
`!`# more(x,`*)
`!`<=`F`VTEXT])
`!who,at,`L=`<`.([^%(:\n]+) (%b()):%s*`k
`8who`%at`-`C*, ?`C*%)$")`&`<=`L `'
`!ids,own,mine=`gx),{},{}
`)id`"ids`_
mine`d=`2
`8`*`d`3 `*`d[3]`&own[#own`K`*`d[3]`'
`'
`].sort(own,`#(a,b)`r#a>#b `')
`!out={ids=ids,`h={}}
f`U`4 in(`<`A\n"):gmatch("(.-)\n"`_
`!kept,`S={},1
while `S<=#`4 do
`!a,b=`4`-[%.!?]%s+",`S)
`!s=`4:`O`S,a`q#`4)
`/bare(s,own)`&kept[#kept`Ks `'
`S=(b`q#`4)+1
`'
`8kept`W`&out[#out`K`].concat(kept," ")`,^`j`'
`'
`!all=`].concat(out,"\n")
f`Uid,q in pairs(all~=""`3 `* `D
`/mine`d`3 type(`i)`sstring"`3#`i>3`%`+s(all,`i)`=
out.`h[#out.`h`Kid
ids[#ids`Kid
`'
`'
`].sort(out.`h)
`$out
`'
`!CHORES={L="Train spells",H="Set`aS="Use`aF="Get the flight path"}
`!`# told(`1)
`8`1.told==`v `=
`!build,out=`m`H[`1.id],`Y
`8build `=
out={}
f`Uid,n in pairs(build()`_
`8n.`Qs`7n.elite `&out`d={n.`Qs`q{},n.elite`q{}}`'
`'
`'
`1.told=out
`'
`$`1.told`7`v
`'
`!`# mine(`Q,`R)
`8`Q.roles`7`Q.dungeons`7`Q.kind`sprofession"`&`$`Y `'
`/`Q.`Res `&`$`2 `'
`)c`"`Q.`Res`_
`8c==`R `&`$`2 `'
`'
`$`Y
`'
`# M.body(`0,add,t,held,`M,`1,mark,stops)
`!`f=`1`%`1.steps[t`>]
`!`*=`1`%`1.`*`q{}
`!`?=`Eflag(`f,"A")
`!many=`M `3#`M>1
`0.`S=`M`%`M.id`7t`>.."#`It[T.IDX]
`!`:=UI.`:
`/`:`7`:.id~=`0.`S`7`:.`1~=`1`q(`lmany`%`:.task~=t)`=
`:={id=`0.`S,`1=`1,task=t,`+=UI.`F`mPlanner.`+(t))}
UI.`:=`:
`'
`!`# say(v)
`8type(v)`s`]"`&v=`E`<(v,`Echaracter())`'
`$v`%`Fv)
`'
`!`# small(v,cut,style)
v=`l`?`%say(v)
`8v`%cut `&v=place(v)`'
`8v `&`ev,style`q"small")`'
`'
`!learn=t`(`W`3 t`(`W`BL"
`!`5=`f`%`f.`5
`!`ts=`M`q{{t=t,`T=`2}}
`!`G`Z={},{},{}
`0.places={}
`!`# where(x,lead,inset`^)
`8not(`VMAP]`3 `VX])`&`$`'
`:[x]=`:[x]`U`mAr`Nplace({`VMAP],`VX],`VY]})
`!place=lead`u `:[x]`nlead==BLUE `3"|r`b")
`eplace`A  00000 yd`owhere"`^,`J`Jword`%`mMarks.`Q,`Jinset)
`0.places[#`0.places`K{#`0,place,`VMAP],`VX],`VY]}
`'
`0`c="now"
`8held`7`? `=
`e(held `3"Done: "`6(learn`%CHORES.L`7`? `3"Go to `I`1.title`7`:.`+),"title")
`8held `&`e"Close the window`7walk on,`%the next task comes.`ohere")`'
small(`5,`2)
`ecoloured(t,`*,`?),`Jmark,`J`Jmark`%`mMarks.`Q)
where(t,BLUE)
else
small(`5,`2,"lead")
`!`# `O`<,style`^,arg,n,`Q,g)`e`<,style`^,arg,n,`Q,g,"in")`'
`!`[,on,all=`:.`[,{},{}
`/`[`7`:.step~=t`>`=
`[={}
`)x`"`1`%`1.tasks `D
`8x`>==t`>`&`[[#`[`Kx `'
`'
`:.`[,`:.step=`[,t`>
`'
`)m`"`ts`_ on[m.t]=m `'
`)x`"`[`_
`!m=on[x]
`8m `=
on[x]=`v
else
`!st=P.status(x)
m=st~="na"`3{t=x,`T=st`s`T"}
`'
`8m `&all[#all`Km `'
`'
`)m`"`ts`_
`8on[m.t]`&all[#all`Km `'
`'
`!`+d,said={},{}
`:.more=`:.more`q{}
`)m`"all`_
`!x,`T=m.t,m.`T
`!`<=`F`VTEXT])
`!_,who=beyond(`<)
`!`Q=`T `3(`<~=""`3 `<`A\n`b")
`nx`(`W`3 x`(`W`BL"`3"Open the training `[: this ticks when you close it.\n"`6"Shift-click: tick it by h`3."`U`v
`!`S=#`0
`!`# `t(`+,sign)
`/`T `&`+=MUTED`u `+`,|c%x%x%x%x%x%x%x%x`P`,|r`P.."|r  `IGREEN`ADone|r"`'
`e`+,"quest",`T `3"entry"`U`J`T`%x`7`J`J`Q,`Jsign)
`'
`!chore
`)a`"x`(`_
`!q=(a`BT"`Ua`BA")`3 `*[a[2]]
`8q`%`i`=
`t(label(q)`nwho`%MUTED`A  `Iwho`A|r`b"),a`BT"`3"q-turnin`bq-accept")
`'
chore=chore`7CHORES[a`W]
`'
`8chore `&`t(chore `nwho`%`S==#`0`%MUTED`A  `Iwho`A|r`b"),"box")`'
`!at
`X{m},`*,sub,`G`#(q)
at=#`0+1
`t(label(`*[q]or{`J`Jtostring(q)}),"q-todo")
`8`+d[q]`&at= -at `'
`+d[q]=`2
`')
`8at`%at<0 `3#`0== -at `&`0[#`0]=`v `'
if#`0==`S `=
`!`@=x`(`W
`t(UI.`F`mPlanner.`+(x)),`@`%`@`W`-[IX]")`3"q-todo`bq-go")
`'
`8x==t `&where(x,"`oin",mark)`'
`)id`"`gx)`_ `+d`d=`2 `'
`8`T`%not(x`(`W`3 x`(`W`BL")`=
`!`4s=`:.more[x]`Umore(x,`*)
`:.more[x]=`4s
`)`4`"`4s`_
`/said[`4]`=
said[`4]=`2
`Opaint(`4,`*,`4s.ids),"`<")
`)q`"`4s.`h`_
`8`+s(`4,`*[q][3])`&`Z[#`Z`Kq `'
`'
`'
`'
`'
`'
`!later={}
`)m`"`M`%`M.also `D
`)id`"`gm.t)`_ `+d`d=`2 `'
`'
`)q`"`Z`_
`!c=P.inner.code(q)
`/`+d[q]`3#later<3`%c%4>=2`%c%8<4`%`\c/8)%32>0 `=
`+d[q]=`2
later[#later`K{t={`(={{"C",q}}},`T=`2}
`'
`'
`Z=later
`'
`0`c="`Q"
if(`M`%`M.also`W)`U`Z`W`=
`e"Also here, f`Ulater`o`f")
`8`M `&`X`M.also,`*,add,`G`2)`'
`X`Z,`*,add,`G`2)
`'
`0.goals=goals`W`3 goals`7`v
`8`mdb.`Qs~=`Y`%`l`?`%`1 `=
`!n=0
`!`# `Q(`<,c`^)
n=n+1
`8n<=4 `&`ec`u word`A|r`Ipaint(`F`<),`*),"`<")`'
`'
f`U`4 in((say(`f`%`f.`H)`6"\n"):gmatch("(.-)\n"`_
`8`4~=""`3 `l`4`-^Train your [%w ]+ spells%.?$")`&`Q(`4,BLUE,"Tip: ")`'
`'
`!`H=told(`1)
`H=`H`%`H[t`>]
`!`R=`Echaracter().`R
`)e`"`H`%`H`W`D
`8mine(e,`R)`&`Q(e.`<,e.kind`selite"`3 RED`7BLUE,e.kind`selite"`3"Elite: `bTip: ")`'
`'
`)e`"`H`%`H[2]`D
`!`+="Elite, "`ne.`+`q"a strong one")`ne`c `3" (group of `Ie`c`A)"`6": "
`!any=`Y
`)x`"e.`Qs `D
`8mine(x,`R)`=
any=`2
`Q(x.`<,RED,`+)
`'
`'
`/any `&`Q("bring help.",RED,`+)`'
`'
`'
`0`c=`v
`'
]==]
