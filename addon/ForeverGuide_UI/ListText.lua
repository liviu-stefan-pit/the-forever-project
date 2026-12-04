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
end
,"command","
ForeverGuide
The markers over 
SetText
 or 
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
NS.
later
UISpecialFrames
word
scrolls
 game's 
".. 
.",db.
="menu",
back
behind
false
r.text
true
|cffc4b496
UI.
for 
."},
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
 task
)or{})do
BOTTOMLEFT"
if type(
under
"Choose a 
,"The mouse wheel 
ROWS
 button
,nil
 in 
"},
or 
`
`!NS=`/NS
if `IlistText`$loadstring`$not `Icompiling`'n `% `-
`!UI,P,State,T=`IUI,`IProgress,`IState,`IR`Ge.T
`!call,num=`Xcall,`Xnum
`!M={}
`IUIList.UI=M
`!`m,WIDTH,TALL=14,340,30
`!TITLES={`9="The `8",menu="Menu",`8s=`k`8",zones="Your starting zone",`5s="Start at a `5",
`S="Behind you",`J="Put off until `J",help="Chat comm`Fs",`D="Options",more="More"}
`!`#`\
if not `IPlanner`'n `ILoader.part("Planner")`-
`% `IPlanner
`-
`!`#short(s,n)
s=`Xplain(s):gsub("\n`< ")
`!`>=s:gsub("|c%x%x%x%x%x%x%x%x`<"):gsub("|r`<")
if#`><=n`'n `% s `-
s=`>:sub(1,n-3)
s=s:match("^(.+)%s%S*$")`rs
`% s:gsub("[\128-\255]+$`<").."..."
`-
`!`#percent(v,default)`% math.floor(num(v,0,2,default)*100+0.5).."%"`-
`!`=={}
`#`=.menu()
`%{
{"What should I play now?`<suggest`q
{`k`8`(`8s`q
{"Behind you`(`S`<What you `E`Z
{"Put off until `J`(`J`<What was too hard,`$when it comes `R`Z
{"Undo`' last change`<undo`q
{"More`(more`<Where to start, help with this`f, chat comm`Fs`Z
{"Options`(`D`<Arrow, markers`$the`^. They are in`'`NOptions too, `j AddOns`Z
{"Hide`' `8`<hide"`)/fg or`' minimap`n brings it `R`Z
}
`-
`#`=.`D()
`!db=`Idb
`!`3,`a=`IMarks`$`IMarks.`3(),`IMarks`$`IMarks.`3("`a")
`%{
{"Arrow`<arrow"`)The arrow that points to`'`f`Parrow`$`V`2`T},
{"Mark NPCs`<marks"`)A small marker over`' people`$monsters of`' step. Where`' game draws a `Aplate, not`pdungeons`Pmarks~=`T},
`3~=nil `F{"Fri`-ly `A`3`<`3",not `3,"The`Nsetting. `0people need it.",`3`$`V`2`T}
or{"Fri`-ly `A`3: see`'`N`D"`o`)`0people need`'m`Z
`a~=nil `F{"Enemy `A`3`<enemy`3",not `a,"The`Nsetting (V). `0monsters need it.",`a`$`V`2`T}
or{"Enemy `A`3: see`'`N`D"`o`)`0monsters need`'m (V)`Z
{"Lock`'`^`<lock"`)Locked, it cannot be moved`2resized`Plock==`V},
{"Fade`pa fight`<fade"`)The `8 is faint while you fight`Pfade==`V},
{"Minimap`n`<minimap"`)/fg shows`$hides`'`^ too`Pminimap.hide~=`V},
{"Dungeon `9`<dungeons"`)Dungeon quests in`' `8.",`Ichar.dungeons==`V},
{"R`Ge tips`<tips"`)Notes of`' r`Ge `j`'`f, such as what to keep `Ya `J quest`Ptips==`V},
{"Put new ranks on my action bars`<ranks"`)At a trainer, a higher rank takes`' place of`' old one`Pranks~=`T},
{"Measure speed`<measure"`)F`r/fg perf: what`' `8 costs.",`IPerf`$`IPerf.on`$`V`2`T},
{"Window size`<scale"`)A click makes it bigger, after 140% it starts at 80% again.",percent(db.scale,1)},
{"Background`<opacity"`)0%: no`^ `S`' `Ls.",percent(db.opacity,0)},
{"Put everything `R`pits place`<reset"`)Place`$size of`'`^,`' arrow`$the minimap`n`Z
}
`-
`#`=.more()
`%{
{`kstarting zone`(zones`q
{"Start at a `5`(`5s`q
{`XarrowFree `F"Drag`' arrow,`'n click here"or"Move`' arrow`<movearrow`q
{"What to do at this person?`<here"`)Talk to somebody first`Z
{"Show`' nearest`f`<next"`)Of all that can be done now`pthis step`Z
{"Why this`f? (chat)"`.why`q
{"Say`' current`f`pchat"`.status`q
{"Say memory`$speed`pchat"`.perf`q
{"Chat comm`Fs`(help`q
}
`-
`#`=.`8s()
`!`G={}
`Yk,o`,State.ask("`D"`g
`G[k]={o`? .."  `Oo.`5s[1].."-`Oo.`5s[2]..(o.current `F"  (you are here)"`ro.best `F"  (fits you)"or""),
"`8",o.`8}
`-
`% `G
`-
`#`=.zones()
`!`G={{"Let `/ find `G"`.start auto"}}
`Y_,id`,`Idata.order)do
if `Idata.chains[id]`[`G[#`G+1]={`Idata.packs[id][1]`.start `Oid:match("^%a+")}`-
`-
`% `G
`-
`#`=.`5s()
`!`G={}
`Y`5=1,(`Idata.top`240)-1 do `G[`5]={"Level `O`5`.`5 `O`5}`-
`% `G
`-
`#`=.`S()
`!L,`G=`\,{}
`Yk,row`,L`$L.`S(40`g
`G[k]={`Xleft(row),"go",row,"Go `R `Yit,`'n for`' rest you `E."}
`-
`G[1]=`G[1]or{"Nothing is `S you."}
`% `G
`-
`#`=.`J()
`!L,`G=`\,{}
`Yk,p`,L`$L.postponed(`g
`G[k]={"Level `Op.`5 ..": `Op.`A,"go",p.quest,"It comes `R by itself. Click to do it now anyway."}
`-
`G[1]=`G[1]or{"Nothing is put off."}
`% `G
`-
`#`=.help()
`!`G={}
`Yk,c`,`IComm`Fs.list`$`IComm`Fs.list(`g
`G[k]={c[1].."  `W`Oc[2].."|r"`o`o,c[1].."\n`Oc[2]}
`-
`% `G
`-
`!STATES={now="now",can="can be done now",done="done",na="not needed",passed="no longer needed",`E="`E",
blocked="needs a quest first",open=""}
`!COLOURS={now={1`491`464},can={0.95`492`484},open={0.95`492`484},done={0.55`462`45},
`E={0.62`457`448},blocked={0.62`457`448},`J={0.62`457`448},na={0.5`446`44},passed={0.5`446`44}}
`!WORDS={now="|cfff2604f",can="|cffe0b85a",done="|cff5dbf73",`E="|cffe0943a",blocked="|cffe0943a",`J="|cff7eb3e0"}
`!PARENT={`D`Qmore`Q`8s`Q`S`Q`J`Qzones="more",`5s="more",help="more"}
`!HEAD,FOOT,VALUE=34,34,74
`!`#`;t,r,g,b,a)(t.SetColorTexture`2t.`1ure)(t,r,g,b,a)`-
`!`#`>(o,on)(on`$o.Show`2o.Hide)(o)`-
`!`#corner(f,text,`L,tip)
`!b`C,text,`L,tip)
b`:20,20)
`% b
`-
`!`#make()
`!f=`Xwindow("`/List")
`7f,"SetFrameStrata`<HIGH")
`7f,"EnableMouse",`V)
`7f,"EnableMouseWheel",`V)
f`:WIDTH,HEAD+`m*TALL+FOOT)
f:SetScale(`Idb.scale)
f:SetScript("OnMouseWheel",function(_,delta)`Isafe(`Xact,"scroll",-3*delta)`-)
f:SetScript("OnHide",function()`Xopen=nil `-)
`!b`F=f`&BORDER")
b`F`"`*1,-1)
b`F`"`6-1,-1)
b`F`HHEAD-2)
`;b`F`411`408`406,1)
`!rail=f`&ARTWORK")
rail`"`*1,-1)
rail`:3,HEAD-2)
`;rail`477`424`42,1)
`!`j=f`&ARTWORK")
`j`"`*1,1-HEAD)
`j`"`6-1,1-HEAD)
`j`H1)
`;`j`442`433`418,1)
f.`R=corner(f,"<`(Back")
f.`R`"`*9,-7)
f.close=corner(f,"x`<close`<Close (Esc)")
f.close`"`6-8,-7)
f`?=`X`Ls(f)
`7f`?,"SetWordWrap",`T)
`7f`?,"`1Color",1`482,0)
`b=`X`Ls(f,"RIGHT")
`b`"`6-34,-11)
`b`@84)
`7`b,"`1Color"`477`471`459)
f.rows={}
`Yk=1,`m do
`!y= -HEAD-2-(k-1)*TALL
`!r,`R`C,"")
r`"`*4,y)
r`:WIDTH-8,TALL-1)
r.`R=`R
`7`U,"SetJustifyH`<LEFT")
`e=`X`Ls(r,"RIGHT")
`e`"RIGHT",-8,0)
`e`@VALUE)
`7`e,"SetWordWrap",`T)
`c=r`&ARTWORK")
`c`"TOPLEFT")
`c`"`h)
`c`@3)
`;`c`477`424`42,1)
`d=r`&BORDER")
`d`"`h,8,-1)
`d`"BOTTOMRIGHT",-8,-1)
`d`H1)
`;`d`418`414`409,1)
`!c,box`C`)tick")
c`"`*14,y-7)
c`:16,16)
`7c,"SetFrameLevel",(`7r,"GetFrameLevel")`r1)+2)
`;box`405`404`403,1)
`Xrim(c,`V)
`!mark=c`&OVERLAY")
mark`"`*-2,2)
mark`"BOTTOMRIGHT",2,-2)
mark:`1ure("Interface\\AddOns\\`/\\media\\here")
r.check,r.mark,f.rows[k]=c,mark,r
`-
f.foot={}
`!x=10
`Y_,b`,{{"Up`<scroll",-`m,52`l`M too`Z{"Down`<scroll",`m,60`l`M too`Z
{"Where I am`(`9",96,"Back to`'`f you are on."}})do
`!e`C,b[1],b[2],b[5],b[3])
e`:b[4],22)
e`"`h,x,7)
x=x+b[4]+6
f.foot[#f.foot+1]=e
`-
`i`K)=="table"`[`K[#`K+1]="`/List"`-
`Xlist=f
`% f
`-
`!`#anchor(f)
f`B
`!`],wide=`7`Xframe,"GetRight"),`7UIParent,"GetWidth")
`i`])=="number"`F type(wide)=="number"`F wide/`Idb.scale-`]<WIDTH+10`'n
f`"`6`Xframe,"`*-6,0)
else
f`"`*`Xframe,"`66,0)
`-
`-
`!`#value(it)
`!v=it[5]
if v==`V`'n `%"|cff5dbf73On|r"`-
if v==`T`'n `%"`WOff|r"`-
`iv)=="string"`[`%"|cffe0b85a`Ov .."|r"`-
if it[2]=="page"`[`%"`W>|r"`-
`%""
`-
`#M.page(`A)
`!f,L=`Xlist`2make(),`\
`!`9=(`A`2`Xopen)=="`9"
if `A`'n
`Xopen,`+=`A,0
if `9`$L`'n
`!_,at=L.at()
`+=(L.listPlace(at)`r1)-4
`-
anchor(f)
f:Show()
`7f,"Raise")
`-
`A=`Xopen
`!list=not `9`$`=[`A]()`rnil
`!n=list `F#list`2L`$L.listCount()`r0
`+=math.max(0,math.min(`+,n-`m))
`!to=math.min(`m,n-`+)
`!got=`9`$to>0`$L.listRows(`++1,`++to,{})
if got`$not got[to*3-2]`[to=0 `-
`!up=PARENT[`A]
f.`R.arg=up
`>(f.`R,up~=nil)
f`?`B
f`?`"`*up`$36`214,-11)
f`?`@WIDTH-(up`$36`214)-122)
f`?:`1(`9`$P.r`Ge()`F P.r`Ge()`?`2TITLES[`A])
`!`M=n>`m
`b:`1(`M `F("%d-%d of %d"):format(`++1,`++to,n)or"")
`Yk=1,`m do
`!r,tint=f.rows[k],COLOURS.can
`!c,st,`]=r.check`)"
r.`L`_,c.arg=nil`o`o`o
`>(r,k<=to)
`>(c,k<=to`$`9)
if k<=to`$`9`'n
`!t,x
t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`!`L=st=="`J"`F"`5 `Ox`2STATES[st]
`!m=st=="blocked"`F P.inner.meta(x)
if m`$m[3]`[`L="needs `Om[3]`-
`U:`1(short(t[T.TEXT],72-#`L)..(`L~=""`F"  "..(WORDS[st]or"`W").. `L .."|r"or""))
r.`L`_="go",t,t
c.arg=t
`>(r.mark,st=="done")
tint=COLOURS[st]`rtint
elseif k<=to`'n
`!it=list[`++k]
`]=value(it)
`U:`1(short(it[1],`]~=""`F 60`276))
r.`L`_=it[2],it[3],it[4]
if not(it[2]`rit[4])`[tint=COLOURS.`E `-
`-
`e:`1(`])
`!left=`9`$38`214
`U`B
`U`"LEFT",left,0)
`U`@WIDTH-8-left-(`]~=""`F VALUE+12`210))
`7`U,"`1Color",tint[1],tint[2],tint[3])
`;r.`R`43`408`407,st=="now"`F 0.6`20)
`>(`c,st=="now")
`>(`d,k<to)
`-
`Yk,b`,f.foot)do `>(b,`M `F(k<3`2`9))`-
f`HHEAD+2+math.max(1,to)*TALL+(`M`$FOOT`26))
`-
`#M.lines(`A)`% `=[`A]()`-
`#M.hint(t)
`it)=="table"`[`% `Xplain(t[T.TEXT]).."\nClick: go`'re. The box: tick`2untick it by h`F."`-
`!L=`IPlanner
`!t=L`$`X`>`$L.current()
`%"`/"..(t `F"\n`O`Xplain(L.`A(t))or"").."\nLeft click: show`2hide`' `8\nRight click: menu\nDrag: move this`n"
`-
]==]
