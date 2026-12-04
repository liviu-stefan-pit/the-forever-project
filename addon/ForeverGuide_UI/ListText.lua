-- Generated from List.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.listText = [==[
local 
:SetPoint("
function 
 and 
return
:CreateTexture(nil,"
 the
","page","
",nil,"
TOPLEFT",
UI.offset
 in ipairs(
end
,"command","
ForeverGuide
SetText
 or 
,0.
level
TOPRIGHT",
call(
guide
steps
:SetSize(
colour(
=UI.button(f,
pages
shown
","
.title
:SetWidth(
:ClearAllPoints()
skipped
out
name
plates
and
:SetHeight(
later
UISpecialFrames
word
NS.
options
scrolls
".. 
.",db.
="menu",
back
behind
r.text
|cffc4b496
 markers over people need
UI.
for 
true
then 
false
planner()
right
arrow
 window
"},
,r.arg,r.tip
f.count
r.rail
r.rule
r.value
 task
)or{})do
BOTTOMLEFT"
if type(
under
nil,
"Choose a 
,"The mouse wheel 
ROWS
 button
:gsub("
COLOURS
Planner
WIDTH
blocked
minimap
 you
1]or{"Nothing is
={0.
ARTWORK")
if 
 in 
or 
The 
`
`!NS=`/NS
`y`JlistText`$loadstring`$not `Jcompiling`'n `% `-
`!UI,P,State,T=`JUI,`JProgress,`JState,`JR`Be.T
`!call,num=`Ucall,`Unum
`!M={}
`JUIList.UI=M
`!`m,`r,TALL=14,340,30
`!TITLES={`7="`|`6",menu="Menu",`6s=`k`6",zones="Your starting zone",`3s="Start at a `3",
`Q="Behind`u",`G="Put off until `G",help="Chat comm`Es",`K="Options",more="More"}
`!`#`Z
`ynot `J`q`'n `JLoader.part("`q")`-
`% `J`q
`-
`!`#short(s,n)
s=`Uplain(s)`o\n`= ")
`!`<=s`o|c%x%x%x%x%x%x%x%x`=")`o|r`=")
if#`<<=n`'n `% s `-
s=`<:sub(1,n-3)
s=s:match("^(.+)%s%S*$")`{s
`% s`o[\128-\255]+$`=").."..."
`-
`!`#percent(v,default)`% math.floor(num(v,0,2,default)*100+0.5).."%"`-
`!`;={}
`#`;.menu()
`%{
{"What should I play now?`=suggest`^
{`k`6`(`6s`^
{"Behind`u`(`Q`=What`u `A.`^
{"Put off until `G`(`G`=What was too hard,`$when it comes `P.`^
{"Undo`' last change`=undo`^
{"More`(more`=Where to start, help with this`e, chat comm`Es.`^
{"Options`(`K`=Arrow, markers`$the`]. They are in`' game's Options too, `i AddOns.`^
{"Hide`' `6`=hide`)/fg or`' `t`n brings it `P.`^
}
`-
`#`;.`K()
`!db=`Jdb
`!`D=`JMarks`$`JMarks.`D()
`%{
{"Arrow`=`\`)`|`\ that points to`'`e`N`\`$`W`1`Y},
{"Mark NPCs`=marks`)A small marker over`' people`$monsters of`' step. Where`' game draws a `Cplate, not`zdungeons`Nmarks~=`Y},
`D~=nil `E{"Fri`-ly `C`D`=`D",not `D,"`|game's setting. The`T it.",`D`$`W`1`Y}
or{"Fri`-ly `C`D: see`' game's `K",`j`j"The`T`'m.`^
{"Lock`'`]`=lock`)Locked, it cannot be moved`1resized`Nlock==`W},
{"Fade`za fight`=fade`)`|`6 is faint while`u fight`Nfade==`W},
{"Minimap`n`=`t`)/fg shows`$hides`'`] too`N`t.hide~=`W},
{"Dungeon `7`=dungeons`)Dungeon quests in`' `6.",`Jchar.dungeons==`W},
{"R`Be tips`=tips`)Notes of`' r`Be `i`'`e, such as what to keep `Va `G quest`Ntips==`W},
{"Put new ranks on my action bars`=ranks`)At a trainer, a higher rank takes`' place of`' old one`Nranks~=`Y},
{"Measure speed`=measure`)F`{/fg perf: what`' `6 costs.",`JPerf`$`JPerf.on`$`W`1`Y},
{"Window size`=scale`)A click makes it bigger, after 140% it starts at 80% again.",percent(db.scale,1)},
{"Background`=opacity`)0%: no`] `Q`' `Is.",percent(db.opacity,0)},
{"Put everything `P`zits place`=reset`)Place`$size of`'`],`' `\`$the `t`n.`^
}
`-
`#`;.more()
`%{
{`kstarting zone`(zones`^
{"Start at a `3`(`3s`^
{`U`\Free `E"Drag`' `\,`'n click here"or"Move`' `\`=move`\`^
{"What to do at this person?`=here`)Talk to somebody first.`^
{"Show`' nearest`e`=next`)Of all that can be done now`zthis step.`^
{"Why this`e? (chat)"`.why`^
{"Say`' current`e`zchat"`.status`^
{"Say memory`$speed`zchat"`.perf`^
{"Chat comm`Es`(help`^
}
`-
`#`;.`6s()
`!`B={}
`Vk,o`,State.ask("`K"`f
`B[k]={o`> .."  `Mo.`3s[1].."-`Mo.`3s[2]..(o.current `E"  (you are here)"`{o.best `E"  (fits`u)"or""),
"`6",o.`6}
`-
`% `B
`-
`#`;.zones()
`!`B={{"Let `/ find `B"`.start auto"}}
`V_,id`,`Jdata.order)do
`y`Jdata.chains[id]`X`B[#`B+1]={`Jdata.packs[id][1]`.start `Mid:match("^%a+")}`-
`-
`% `B
`-
`#`;.`3s()
`!`B={}
`V`3=1,(`Jdata.top`140)-1 do `B[`3]={"Level `M`3`.`3 `M`3}`-
`% `B
`-
`#`;.`Q()
`!L,`B=`Z,{}
`Vk,row`,L`$L.`Q(40`f
`B[k]={`Uleft(row),"go",row,"Go `P `Vit,`'n for`' rest`u `A."}
`-
`B[1]=`B[`v `Q`u."}
`% `B
`-
`#`;.`G()
`!L,`B=`Z,{}
`Vk,p`,L`$L.postponed(`f
`B[k]={"Level `Mp.`3 ..": `Mp.`C,"go",p.quest,"It comes `P by itself. Click to do it now anyway."}
`-
`B[1]=`B[`v put off."}
`% `B
`-
`#`;.help()
`!`B={}
`Vk,c`,`JComm`Es.list`$`JComm`Es.list(`f
`B[k]={c[1].."  `S`Mc[2].."|r",`j`jc[1].."\n`Mc[2]}
`-
`% `B
`-
`!STATES={now="now",can="can be done now",done="done",na="not needed",passed="no longer needed",`A="`A",
`s="needs a quest first",open=""}
`!`p={now={1`291`264},can`w95`292`284},open`w95`292`284},done`w55`262`25},
`A`w62`257`248},`s`w62`257`248},`G`w62`257`248},na`w5`246`24},passed`w5`246`24}}
`!WORDS={now="|cfff2604f",can="|cffe0b85a",done="|cff5dbf73",`A="|cffe0943a",`s="|cffe0943a",`G="|cff7eb3e0"}
`!PARENT={`K`Omore`O`6s`O`Q`O`G`Ozones="more",`3s="more",help="more"}
`!HEAD,FOOT,VALUE=34,34,74
`!`#`9t,r,g,b,a)(t.SetColorTexture`1t.`0ure)(t,r,g,b,a)`-
`!`#`<(o,on)(on`$o.Show`1o.Hide)(o)`-
`!`#corner(f,text,`I,tip)
`!b`:text,`I,tip)
b`820,20)
`% b
`-
`!`#make()
`!f=`Uwindow("`/List")
`5f,"SetFrameStrata`=HIGH")
`5f,"EnableMouse",`W)
`5f,"EnableMouseWheel",`W)
f`8`r,HEAD+`m*TALL+FOOT)
f:SetScale(`Jdb.scale)
f:SetScript("OnMouseWheel",function(_,delta)`Jsafe(`Uact,"scroll",-3*delta)`-)
f:SetScript("OnHide",function()`Uopen=nil `-)
`!b`E=f`&BORDER")
b`E`"`*1,-1)
b`E`"`4-1,-1)
b`E`FHEAD-2)
`9b`E`211`208`206,1)
`!rail=f`&`x
rail`"`*1,-1)
rail`83,HEAD-2)
`9rail`277`224`22,1)
`!`i=f`&`x
`i`"`*1,1-HEAD)
`i`"`4-1,1-HEAD)
`i`F1)
`9`i`242`233`218,1)
f.`P=corner(f,"<`(Back")
f.`P`"`*9,-7)
f.close=corner(f,"x`=close`=Close (Esc)")
f.close`"`4-8,-7)
f`>=`U`Is(f)
`5f`>,"SetWordWrap",`Y)
`5f`>,"`0Color",1`282,0)
`a=`U`Is(f,"RIGHT")
`a`"`4-34,-11)
`a`?84)
`5`a,"`0Color"`277`271`259)
f.rows={}
`Vk=1,`m do
`!y= -HEAD-2-(k-1)*TALL
`!r,`P`:"")
r`"`*4,y)
r`8`r-8,TALL-1)
r.`P=`P
`5`R,"SetJustifyH`=LEFT")
`d=`U`Is(r,"RIGHT")
`d`"RIGHT",-8,0)
`d`?VALUE)
`5`d,"SetWordWrap",`Y)
`b=r`&`x
`b`"TOPLEFT")
`b`"`g)
`b`?3)
`9`b`277`224`22,1)
`c=r`&BORDER")
`c`"`g,8,-1)
`c`"BOTTOMRIGHT",-8,-1)
`c`F1)
`9`c`218`214`209,1)
`!c,box`:`j"tick")
c`"`*14,y-7)
c`816,16)
`5c,"SetFrameLevel",(`5r,"GetFrameLevel")`{1)+2)
`9box`205`204`203,1)
`Urim(c,`W)
`!mark=c`&OVERLAY")
mark`"`*-2,2)
mark`"BOTTOMRIGHT",2,-2)
mark:`0ure("Interface\\AddOns\\`/\\media\\here")
r.check,r.mark,f.rows[k]=c,mark,r
`-
f.foot={}
`!x=10
`V_,b`,{{"Up`=scroll",-`m,52`l`L too.`^{"Down`=scroll",`m,60`l`L too.`^
{"Where I am`(`7",96,"Back to`'`e`u are on."}})do
`!e`:b[1],b[2],b[5],b[3])
e`8b[4],22)
e`"`g,x,7)
x=x+b[4]+6
f.foot[#f.foot+1]=e
`-
`h`H)=="table"`X`H[#`H+1]="`/List"`-
`Ulist=f
`% f
`-
`!`#anchor(f)
f`@
`!`[,wide=`5`Uframe,"GetRight"),`5UIParent,"GetWidth")
`h`[)=="number"`E type(wide)=="number"`E wide/`Jdb.scale-`[<`r+10`'n
f`"`4`Uframe,"`*-6,0)
else
f`"`*`Uframe,"`46,0)
`-
`-
`!`#value(it)
`!v=it[5]
`yv==`W`'n `%"|cff5dbf73On|r"`-
`yv==`Y`'n `%"`SOff|r"`-
`hv)=="string"`X`%"|cffe0b85a`Mv .."|r"`-
`yit[2]=="page"`X`%"`S>|r"`-
`%""
`-
`#M.page(`C)
`!f,L=`Ulist`1make(),`Z
`!`7=(`C`1`Uopen)=="`7"
`y`C`'n
`Uopen,`+=`C,0
`y`7`$L`'n
`!_,at=L.at()
`+=(L.listPlace(at)`{1)-4
`-
anchor(f)
f:Show()
`5f,"Raise")
`-
`C=`Uopen
`!list=not `7`$`;[`C]()`{nil
`!n=list `E#list`1L`$L.listCount()`{0
`+=math.max(0,math.min(`+,n-`m))
`!to=math.min(`m,n-`+)
`!got=`7`$to>0`$L.listRows(`++1,`++to,{})
`ygot`$not got[to*3-2]`Xto=0 `-
`!up=PARENT[`C]
f.`P.arg=up
`<(f.`P,up~=nil)
f`>`@
f`>`"`*up`$36`114,-11)
f`>`?`r-(up`$36`114)-122)
f`>:`0(`7`$P.r`Be()`E P.r`Be()`>`1TITLES[`C])
`!`L=n>`m
`a:`0(`L `E("%d-%d of %d"):format(`++1,`++to,n)or"")
`Vk=1,`m do
`!r,tint=f.rows[k],`p.can
`!c,st,`[=r.check,`j""
r.`I`_,c.arg=`j`j`jnil
`<(r,k<=to)
`<(c,k<=to`$`7)
`yk<=to`$`7`'n
`!t,x
t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`!`I=st=="`G"`E"`3 `Mx`1STATES[st]
`!m=st=="`s"`E P.inner.meta(x)
`ym`$m[3]`X`I="needs `Mm[3]`-
`R:`0(short(t[T.TEXT],72-#`I)..(`I~=""`E"  "..(WORDS[st]or"`S").. `I .."|r"or""))
r.`I`_="go",t,t
c.arg=t
`<(r.mark,st=="done")
tint=`p[st]`{tint
else`yk<=to`'n
`!it=list[`++k]
`[=value(it)
`R:`0(short(it[1],`[~=""`E 60`176))
r.`I`_=it[2],it[3],it[4]
`ynot(it[2]`{it[4])`Xtint=`p.`A `-
`-
`d:`0(`[)
`!left=`7`$38`114
`R`@
`R`"LEFT",left,0)
`R`?`r-8-left-(`[~=""`E VALUE+12`110))
`5`R,"`0Color",tint[1],tint[2],tint[3])
`9r.`P`23`208`207,st=="now"`E 0.6`10)
`<(`b,st=="now")
`<(`c,k<to)
`-
`Vk,b`,f.foot)do `<(b,`L `E(k<3`1`7))`-
f`FHEAD+2+math.max(1,to)*TALL+(`L`$FOOT`16))
`-
`#M.lines(`C)`% `;[`C]()`-
`#M.hint(t)
`ht)=="table"`X`% `Uplain(t[T.TEXT]).."\nClick: go`'re. `|box: tick`1untick it by h`E."`-
`!L=`J`q
`!t=L`$`U`<`$L.current()
`%"`/"..(t `E"\n`M`Uplain(L.`C(t))or"").."\nLeft click: show`1hide`' `6\nRight click: menu\nDrag: move this`n"
`-
]==]
