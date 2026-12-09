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
,nil,"
TOPLEFT",
UI.offset
 in ipairs(
,"command","
end
ForeverGuide
 or 
The markers over 
SetText
plates
,0.
level
TOPRIGHT",
call(
guide
steps
:SetSize(
colour(
","
pages
shown
.title
:SetWidth(
name
:ClearAllPoints()
=UI.button(f
options
skipped
and
out
:SetHeight(
false
later
UISpecialFrames
word
NS.
scrolls
 game's 
".. 
.",db.
="menu",
back
behind
r.text
|cffc4b496
UI.
for 
."},
true
then 
planner()
right
 window
,r.arg,r.tip
enemies
f.count
r.rail
r.rule
r.value
)or{})do
BOTTOMLEFT"
if type(
under
 this 
"Choose a 
,"The mouse wheel 
ROWS
,nil
button
"},
 task
or 
 in 
`
`!NS=`/NS
if `MlistText`$loadstring`$not `Mcompiling`'n `% `.
`!UI,P,State,T=`MUI,`MProgress,`MState,`MR`Ge.T
`!call,num=`Wcall,`Wnum
`!M={}
`MUIList.UI=M
`!`m,WIDTH,TALL=14,340,30
`!TITLES={`9="The `8",menu="Menu",`8s=`k`8",zones="Your starting zone",`5s="Start at a `5",
`T="Behind you",`J="Put off until `J",help="Chat comm`Fs",`D="Options",more="More"}
`!`#`\
`% `MPlanner
`.
`!`#short(s,n)
s=`Wplain(s):gsub("\n`< ")
`!`>=s:gsub("|c%x%x%x%x%x%x%x%x`<"):gsub("|r`<")
if#`><=n`'n `% s `.
s=`>:sub(1,n-3)
s=s:match("^(.+)%s%S*$")`rs
`% s:gsub("[\128-\255]+$`<").."..."
`.
`!`#percent(v,default)`% math.floor(num(v,0,2,default)*100+0.5).."%"`.
`!`=={}
`#`=.menu()
`%{
{"What should I play now?`<suggest`p
{`k`8`(`8s`p
{"Behind you`(`T`<What you `E`Y
{"Put off until `J`(`J`<What was too hard,`$when it comes `S`Y
{"Undo`' last change`<undo`p
{"More`(more`<Where to start, help with`jtask, chat comm`Fs`Y
{"Options`(`D`<Arrow, markers`$the`^. They are in`'`OOptions too, `i AddOns`Y
{"Hide`' `8`<hide"`)/fg or`' minimap `o brings it `S`Y
}
`.
`#`=.`D()
`!db=`Mdb
`!`3,`a=`MMarks`$`MMarks.`3(),`MMarks`$`MMarks.`3("`a")
`%{
{"Arrow`<arrow"`)The arrow that points to`'`q`Qarrow`$`Z`0`I},
{"Mark NPCs`<marks"`)A small marker over`' people`$monsters of`' step. Where`' game draws a `Aplate, not`sdungeons`Qmarks~=`I},
`3~=nil `F{"Fri`.ly `A`3`<`3",not `3,"The`Osetting. `1people need it.",`3`$`Z`0`I}
or{"Fri`.ly `A`3: see`'`O`D"`n`)`1people need`'m`Y
`a~=nil `F{"Enemy `A`3`<enemy`3",not `a,"The`Osetting (V). `1monsters need it.",`a`$`Z`0`I}
or{"Enemy `A`3: see`'`O`D"`n`)`1monsters need`'m (V)`Y
{"Lock`'`^`<lock"`)Locked, it cannot be moved`0resized`Qlock==`Z},
{"Fade`sa fight`<fade"`)The `8 is faint while you fight`Qfade==`Z},
{"Minimap `o`<minimap"`)/fg shows`$hides`'`^ too`Qminimap.hide~=`Z},
{"Dungeon `9`<dungeons"`)Dungeon quests in`' `8.",`Mchar.dungeons==`Z},
{"R`Ge tips`<tips"`)Tips of`' r`Ge `i`' step, such as what to keep `Xa `J quest`0how to fight an elite`Qtips~=`I},
{"Put new ranks on my action bars`<ranks"`)At a trainer, a higher rank takes`' place of`' old one`Qranks~=`I},
{"Measure speed`<measure"`)F`r/fg perf: what`' `8 costs.",`MPerf`$`MPerf.on`$`Z`0`I},
{"Window size`<scale"`)A click makes it bigger, after 140% it starts at 80% again.",percent(db.scale,1)},
{"Background`<opacity"`)0%: no`^ `T`' `Ls.",percent(db.opacity,0)},
{"Put everything `S`sits place`<reset"`)Place`$size of`'`^,`' arrow`$the minimap `o`Y
}
`.
`#`=.more()
`%{
{`kstarting zone`(zones`p
{"Start at a `5`(`5s`p
{`WarrowFree `F"Drag`' arrow,`'n click here"or"Move`' arrow`<movearrow`p
{"What to do at`jperson?`<here"`)Talk to somebody first`Y
{"Show`' nearest`q`<next"`)Of all that can be done now in`jstep`Y
{"Why`jtask? (chat)"`-why`p
{"Say`' current`q`schat"`-status`p
{"Say memory`$speed`schat"`-perf`p
{"Chat comm`Fs`(help`p
}
`.
`#`=.`8s()
`!`G={}
`Xk,o`,State.ask("`D"`f
`G[k]={o`? .."  `Po.`5s[1].."-`Po.`5s[2]..(o.current `F"  (you are here)"`ro.best `F"  (fits you)"or""),
"`8",o.`8}
`.
`% `G
`.
`#`=.zones()
`!`G={{"Let `/ find `G"`-start auto"}}
`X_,id`,`Mdata.order)do
if `Mdata.chains[id]`[`G[#`G+1]={`Mdata.packs[id][1]`-start `Pid:match("^%a+")}`.
`.
`% `G
`.
`#`=.`5s()
`!`G={}
`X`5=1,(`Mdata.top`040)-1 do `G[`5]={"Level `P`5`-`5 `P`5}`.
`% `G
`.
`#`=.`T()
`!L,`G=`\,{}
`Xk,row`,L`$L.`T(40`f
`G[k]={`Wleft(row),"go",row,"Go `S `Xit,`'n for`' rest you `E."}
`.
`G[1]=`G[1]or{"Nothing is `T you."}
`% `G
`.
`#`=.`J()
`!L,`G=`\,{}
`Xk,p`,L`$L.postponed(`f
`G[k]={"Level `Pp.`5 ..": `Pp.`A,"go",p.quest,"It comes `S by itself. Click to do it now anyway."}
`.
`G[1]=`G[1]or{"Nothing is put off."}
`% `G
`.
`#`=.help()
`!`G={}
`Xk,c`,`MComm`Fs.list`$`MComm`Fs.list(`f
`G[k]={c[1].."  `V`Pc[2].."|r"`n`n,c[1].."\n`Pc[2]}
`.
`% `G
`.
`!STATES={now="now",can="can be done now",done="done",na="not needed",passed="no longer needed",`E="`E",
blocked="needs a quest first",open=""}
`!COLOURS={now={1`491`464},can={0.95`492`484},open={0.95`492`484},done={0.55`462`45},
`E={0.62`457`448},blocked={0.62`457`448},`J={0.62`457`448},na={0.5`446`44},passed={0.5`446`44}}
`!WORDS={now="|cfff2604f",can="|cffe0b85a",done="|cff5dbf73",`E="|cffe0943a",blocked="|cffe0943a",`J="|cff7eb3e0"}
`!PARENT={`D`Rmore`R`8s`R`T`R`J`Rzones="more",`5s="more",help="more"}
`!HEAD,FOOT,VALUE=34,34,74
`!`#`;t,r,g,b,a)(t.SetColorTexture`0t.`2ure)(t,r,g,b,a)`.
`!`#`>(o,on)(on`$o.Show`0o.Hide)(o)`.
`!`#corner(f,text,`L,tip)
`!b`C,text,`L,tip)
b`:20,20)
`% b
`.
`!`#make()
`!f=`Wwindow("`/List")
`7f,"SetFrameStrata`<HIGH")
`7f,"EnableMouse",`Z)
`7f,"EnableMouseWheel",`Z)
f`:WIDTH,HEAD+`m*TALL+FOOT)
f:SetScale(`Mdb.scale)
f:SetScript("OnMouseWheel",function(_,delta)`Msafe(`Wact,"scroll",-3*delta)`.)
f:SetScript("OnHide",function()`Wopen=nil `.)
`!b`F=f`&BORDER")
b`F`"`*1,-1)
b`F`"`6-1,-1)
b`F`HHEAD-2)
`;b`F`411`408`406,1)
`!rail=f`&ARTWORK")
rail`"`*1,-1)
rail`:3,HEAD-2)
`;rail`477`424`42,1)
`!`i=f`&ARTWORK")
`i`"`*1,1-HEAD)
`i`"`6-1,1-HEAD)
`i`H1)
`;`i`442`433`418,1)
f.`S=corner(f,"<`(Back")
f.`S`"`*9,-7)
f.close=corner(f,"x`<close`<Close (Esc)")
f.close`"`6-8,-7)
f`?=`W`Ls(f)
`7f`?,"SetWordWrap",`I)
`7f`?,"`2Color",1`482,0)
`b=`W`Ls(f,"RIGHT")
`b`"`6-34,-11)
`b`@84)
`7`b,"`2Color"`477`471`459)
f.rows={}
`Xk=1,`m do
`!y= -HEAD-2-(k-1)*TALL
`!r,`S`C,"")
r`"`*4,y)
r`:WIDTH-8,TALL-1)
r.`S=`S
`7`U,"SetJustifyH`<LEFT")
`e=`W`Ls(r,"RIGHT")
`e`"RIGHT",-8,0)
`e`@VALUE)
`7`e,"SetWordWrap",`I)
`c=r`&ARTWORK")
`c`"TOPLEFT")
`c`"`g)
`c`@3)
`;`c`477`424`42,1)
`d=r`&BORDER")
`d`"`g,8,-1)
`d`"BOTTOMRIGHT",-8,-1)
`d`H1)
`;`d`418`414`409,1)
`!c,box`C`)tick")
c`"`*14,y-7)
c`:16,16)
`7c,"SetFrameLevel",(`7r,"GetFrameLevel")`r1)+2)
`;box`405`404`403,1)
`Wrim(c,`Z)
`!mark=c`&OVERLAY")
mark`"`*-2,2)
mark`"BOTTOMRIGHT",2,-2)
mark:`2ure("Interface\\AddOns\\`/\\media\\here")
r.check,r.mark,f.rows[k]=c,mark,r
`.
f.foot={}
`!x=10
`X_,b`,{{"Up`<scroll",-`m,52`l`N too`Y{"Down`<scroll",`m,60`l`N too`Y
{"Where I am`(`9",96,"Back to`'`q you are on."}})do
`!e`C,b[1],b[2],b[5],b[3])
e`:b[4],22)
e`"`g,x,7)
x=x+b[4]+6
f.foot[#f.foot+1]=e
`.
`h`K)=="table"`[`K[#`K+1]="`/List"`.
`Wlist=f
`% f
`.
`!`#anchor(f)
f`B
`!`],wide=`7`Wframe,"GetRight"),`7UIParent,"GetWidth")
`h`])=="number"`F type(wide)=="number"`F wide/`Mdb.scale-`]<WIDTH+10`'n
f`"`6`Wframe,"`*-6,0)
else
f`"`*`Wframe,"`66,0)
`.
`.
`!`#value(it)
`!v=it[5]
if v==`Z`'n `%"|cff5dbf73On|r"`.
if v==`I`'n `%"`VOff|r"`.
`hv)=="string"`[`%"|cffe0b85a`Pv .."|r"`.
if it[2]=="page"`[`%"`V>|r"`.
`%""
`.
`#M.page(`A)
`!f,L=`Wlist`0make(),`\
`!`9=(`A`0`Wopen)=="`9"
if `A`'n
`Wopen,`+=`A,0
if `9`$L`'n
`!_,at=L.at()
`+=(L.listPlace(at)`r1)-4
`.
anchor(f)
f:Show()
`7f,"Raise")
`.
`A=`Wopen
`!list=not `9`$`=[`A]()`rnil
`!n=list `F#list`0L`$L.listCount()`r0
`+=math.max(0,math.min(`+,n-`m))
`!to=math.min(`m,n-`+)
`!got=`9`$to>0`$L.listRows(`++1,`++to,{})
if got`$not got[to*3-2]`[to=0 `.
`!up=PARENT[`A]
f.`S.arg=up
`>(f.`S,up~=nil)
f`?`B
f`?`"`*up`$36`014,-11)
f`?`@WIDTH-(up`$36`014)-122)
f`?:`2(`9`$P.r`Ge()`F P.r`Ge()`?`0TITLES[`A])
`!`N=n>`m
`b:`2(`N `F("%d-%d of %d"):format(`++1,`++to,n)or"")
`Xk=1,`m do
`!r,tint=f.rows[k],COLOURS.can
`!c,st,`]=r.check`)"
r.`L`_,c.arg=nil`n`n`n
`>(r,k<=to)
`>(c,k<=to`$`9)
if k<=to`$`9`'n
`!t,x
t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`!`L=st=="`J"`F"`5 `Px`0STATES[st]
`!m=st=="blocked"`F P.inner.meta(x)
if m`$m[3]`[`L="needs `Pm[3]`.
`U:`2(short(t[T.TEXT],72-#`L)..(`L~=""`F"  "..(WORDS[st]or"`V").. `L .."|r"or""))
r.`L`_="go",t,t
c.arg=t
`>(r.mark,st=="done")
tint=COLOURS[st]`rtint
elseif k<=to`'n
`!it=list[`++k]
`]=value(it)
`U:`2(short(it[1],`]~=""`F 60`076))
r.`L`_=it[2],it[3],it[4]
if not(it[2]`rit[4])`[tint=COLOURS.`E `.
`.
`e:`2(`])
`!left=`9`$38`014
`U`B
`U`"LEFT",left,0)
`U`@WIDTH-8-left-(`]~=""`F VALUE+12`010))
`7`U,"`2Color",tint[1],tint[2],tint[3])
`;r.`S`43`408`407,st=="now"`F 0.6`00)
`>(`c,st=="now")
`>(`d,k<to)
`.
`Xk,b`,f.foot)do `>(b,`N `F(k<3`0`9))`.
f`HHEAD+2+math.max(1,to)*TALL+(`N`$FOOT`06))
`.
`#M.lines(`A)`% `=[`A]()`.
`#M.hint(t)
`ht)=="table"`[`% `Wplain(t[T.TEXT]).."\nClick: go`'re. The box: tick`0untick it by h`F."`.
`!L=`MPlanner
`!t=L`$`W`>`$L.current()
`%"`/"..(t `F"\n`P`Wplain(L.`A(t))or"").."\nLeft click: show`0hide`' `8\nRight click: menu\nDrag: move`j`o"
`.
]==]
