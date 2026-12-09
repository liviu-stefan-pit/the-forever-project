-- Generated from List.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.listText = [==[
local 
:SetPoint("
function 
 and 
:CreateTexture(nil,"
return
 the
,nil,"
TOPLEFT",
UI.offset
","page","
 in ipairs(
options
ForeverGuide
end
 or 
The markers over 
SetText
plates
,0.
level
TOPRIGHT",
out[#out+1]=
call(
steps
guide
:SetSize(
colour(
skipped
pages
shown
","
.title
:SetWidth(
name
:ClearAllPoints()
=UI.button(f
.",db.
:SetHeight(
later
UISpecialFrames
word
and
out
scrolls
back
behind
false
r.text
for 
true
then 
UI.
 ".. 
NS.
planner()
right
 window
,r.arg,r.tip
enemies
f.count
r.rail
r.rule
r.value
 game's 
 you
BOTTOMLEFT"
Locked, it cannot be
if type(
"Choose a 
,"The mouse wheel 
ROWS
 button
:gsub("
 it
nil
`
`!NS=`.NS
if `WlistText`$loadstring`$not `Wcompiling`'n `& `/
`!UI,P,State,T=`WUI,`WProgress,`WState,`WR`Le.T
`!call,num=`Ucall,`Unum
`!M={}
`WUIList.UI=M
`!`i,WIDTH,TALL=14,340,30
`!TITLES={`9="The `:",menu="Menu",`:s=`g`:",zones="Your starting zone",`5s="Start at a `5",
`O="Behind`c",`H="Put off until `H",`-="Options"}
`!`#`X
`& `WPlanner
`/
`!`#short(s,n)
s=`Uplain(s)`k\n`@ ")
`!`?=s`k|c%x%x%x%x%x%x%x%x`@")`k|r`@")
if#`?<=n`'n `& s `/
s=`?:sub(1,n-3)
s=s:match("^(.+)%s%S*$")or s
`& s`k[\128-\255]+$`@").."..."
`/
`!`#percent(v,default)`& math.floor(num(v,0,2,default)*100+0.5).."%"`/
`!`>={}
`#`>.menu()
`&{
{`g`:`+`:s"},
{"Options`+`-`@What`c `=`0put off, where to start,`' arrow,`' markers`$the`Z."},
}
`/
`#`>.settings()
`!db=`Wdb
`!`3,`\=`WMarks`$`WMarks.`3(),`WMarks`$`WMarks.`3("`\")
`&{
{"Arrow`@arrow"`(The arrow that points to`' task. Drag`l to where`c want`l`Farrow`$`S`0`P},
{"Lock`' arrow`@arrowlock"`(`e dragged`$clicks go through`l`FarrowLock==`S},
{"Mark NPCs`@marks"`(A small marker over`' people`$monsters of`' step. Where`' game draws a `Cplate, not in dungeons`Fmarks~=`P},
`3~=`m `K{"Fri`/ly `C`3`@`3",not `3,"The`bsetting. `1people need`l.",`3`$`S`0`P}
or{"Fri`/ly `C`3: see`'`b`-",`m`(`1people need`'m."},
`\~=`m `K{"Enemy `C`3`@enemy`3",not `\,"The`bsetting (V). `1monsters need`l.",`\`$`S`0`P}
or{"Enemy `C`3: see`'`b`-",`m`(`1monsters need`'m (V)."},
{"Lock`'`Z`@lock"`(`e moved`0resized`Flock==`S},
{"Fade in a fight`@fade"`(The `: is faint while`c fight`Ffade==`S},
{"Minimap`j`@minimap"`(/fg shows`$hides`'`Z too`Fminimap.hide~=`S},
{"Dungeon `9`@dungeons"`(Dungeon quests in`' `:.",`Wchar.dungeons==`S},
{"R`Le tips`@tips"`(Tips of`' r`Le under`' step, such as what to keep `Ra `H quest`0how to fight an elite`Ftips~=`P},
{"Put new ranks on my action bars`@ranks"`(At a trainer, a higher rank takes`' place of`' old one`Franks~=`P},
{"Window size`@scale"`(A click makes`l bigger, after 140%`l starts at 80% again.",percent(db.scale,1)},
{"Background`@opacity"`(0%: no`Z `O`' `Js.",percent(db.opacity,0)},
{"Put everything `N in`ls place`@reset"`(Place`$size of`'`Z,`' arrow`$the minimap`j."},
}
`/
`#`>.`-()
`!`L={
{"Behind`c`+`O`@What`c `=."},
{"Put off until `H`+`H`@What was too hard,`$when`l comes `N."},
{"Undo`' last change`@undo"},
}
`R_,it`,`>.settings())do `7it `/
`7{`gstarting zone`+zones"}
`7{"Start at a `5`+`5s"}
`7{"Hide`' `:`@hide"`(/fg or`' minimap`j brings`l `N."}
`& `L
`/
`#`>.`:s()
`!`L={}
`Rk,o`,State.ask("`-")or{})do
`L[k]={o`A .." `Vo.`5s[1].."-".. o.`5s[2]..(o.current `K"  (you are here)"or o.best `K"  (fits`c)"or""),
"`:",o.`:}
`/
`& `L
`/
`#`>.zones()
`!`L={{"Let `. find `L`@comm`K`@start auto"}}
`R_,id`,`Wdata.order)do
if `Wdata.chains[id]`T`7{`Wdata.packs[id][1],"comm`K`@start`Vid:match("^%a+")}`/
`/
`& `L
`/
`#`>.`5s()
`!`L={}
`R`5=1,(`Wdata.top`040)-1 do `L[`5]={"Level`V`5,"comm`K`@`5`V`5}`/
`& `L
`/
`#`>.`O()
`!L,`L=`X,{}
`Rk,row`,L`$L.`O(40)or{})do
`L[k]={`Uleft(row),"go",row,"Go `N `Rit,`'n for`' rest`c `=."}
`/
`L[1]=`L[1]or{"Nothing is `O`c."}
`& `L
`/
`#`>.`H()
`!L,`L=`X,{}
`Rk,p`,L`$L.postponed()or{})do
`L[k]={"Level`Vp.`5 ..":`Vp.`C,"go",p.quest,"It comes `N by`lself. Click to do`l now anyway."}
`/
`L[1]=`L[1]or{"Nothing is put off."}
`& `L
`/
`!STATES={now="now",can="can be done now",done="done",na="not needed",passed="no longer needed",`=="`=",
blocked="needs a quest first",open=""}
`!COLOURS={now={1`491`464},can={0.95`492`484},open={0.95`492`484},done={0.55`462`45},
`=={0.62`457`448},blocked={0.62`457`448},`H={0.62`457`448},na={0.5`446`44},passed={0.5`446`44}}
`!WORDS={now="|cfff2604f",can="|cffe0b85a",done="|cff5dbf73",`=="|cffe0943a",blocked="|cffe0943a",`H="|cff7eb3e0"}
`!PARENT={`-="menu",`:s="menu",`O="`-",`H="`-",zones="`-",`5s="`-"}
`!HEAD,FOOT,VALUE=34,34,74
`!`#`<t,r,g,b,a)(t.SetColorTexture`0t.`2ure)(t,r,g,b,a)`/
`!`#`?(o,on)(on`$o.Show`0o.Hide)(o)`/
`!`#corner(f,text,`J,tip)
`!b`E,text,`J,tip)
b`;20,20)
`& b
`/
`!`#make()
`!f=`Uwindow("`.List")
`8f,"SetFrameStrata`@HIGH")
`8f,"EnableMouse",`S)
`8f,"EnableMouseWheel",`S)
f`;WIDTH,HEAD+`i*TALL+FOOT)
f:SetScale(`Wdb.scale)
f:SetScript("OnMouseWheel",function(_,delta)`Wsafe(`Uact,"scroll",-3*delta)`/)
f:SetScript("OnHide",function()`Uopen=`m `/)
`!b`K=f`%BORDER")
b`K`"`)1,-1)
b`K`"`6-1,-1)
b`K`GHEAD-2)
`<b`K`411`408`406,1)
`!rail=f`%ARTWORK")
rail`"`)1,-1)
rail`;3,HEAD-2)
`<rail`477`424`42,1)
`!under=f`%ARTWORK")
under`"`)1,1-HEAD)
under`"`6-1,1-HEAD)
under`G1)
`<under`442`433`418,1)
f.`N=corner(f,"<`+Back")
f.`N`"`)9,-7)
f.close=corner(f,"x`@close`@Close (Esc)")
f.close`"`6-8,-7)
f`A=`U`Js(f)
`8f`A,"SetWordWrap",`P)
`8f`A,"`2Color",1`482,0)
`]=`U`Js(f,"RIGHT")
`]`"`6-34,-11)
`]`B84)
`8`],"`2Color"`477`471`459)
f.rows={}
`Rk=1,`i do
`!y= -HEAD-2-(k-1)*TALL
`!r,`N`E,"")
r`"`)4,y)
r`;WIDTH-8,TALL-1)
r.`N=`N
`8`Q,"SetJustifyH`@LEFT")
`a=`U`Js(r,"RIGHT")
`a`"RIGHT",-8,0)
`a`BVALUE)
`8`a,"SetWordWrap",`P)
`^=r`%ARTWORK")
`^`"TOPLEFT")
`^`"`d)
`^`B3)
`<`^`477`424`42,1)
`_=r`%BORDER")
`_`"`d,8,-1)
`_`"BOTTOMRIGHT",-8,-1)
`_`G1)
`<`_`418`414`409,1)
`!c,box`E`(tick")
c`"`)14,y-7)
c`;16,16)
`8c,"SetFrameLevel",(`8r,"GetFrameLevel")or 1)+2)
`<box`405`404`403,1)
`Urim(c,`S)
`!mark=c`%OVERLAY")
mark`"`)-2,2)
mark`"BOTTOMRIGHT",2,-2)
mark:`2ure("Interface\\AddOns\\`.\\media\\here")
r.check,r.mark,f.rows[k]=c,mark,r
`/
f.foot={}
`!x=10
`R_,b`,{{"Up`@scroll",-`i,52`h`M too."},{"Down`@scroll",`i,60`h`M too."},
{"Where I am`+`9",96,"Back to`' task`c are on."}})do
`!e`E,b[1],b[2],b[5],b[3])
e`;b[4],22)
e`"`d,x,7)
x=x+b[4]+6
f.foot[#f.foot+1]=e
`/
`f`I)=="table"`T`I[#`I+1]="`.List"`/
`Ulist=f
`& f
`/
`!`#anchor(f)
f`D
`!`Y,wide=`8`Uframe,"GetRight"),`8UIParent,"GetWidth")
`f`Y)=="number"`K type(wide)=="number"`K wide/`Wdb.scale-`Y<WIDTH+10`'n
f`"`6`Uframe,"`)-6,0)
else
f`"`)`Uframe,"`66,0)
`/
`/
`!`#value(it)
`!v=it[5]
if v==`S`'n `&"|cff5dbf73On|r"`/
if v==`P`'n `&"|cffc4b496Off|r"`/
`fv)=="string"`T`&"|cffe0b85a".. v .."|r"`/
if`l[2]=="page"`T`&"|cffc4b496>|r"`/
`&""
`/
`#M.page(`C)
`!f,L=`Ulist`0make(),`X
`!`9=(`C`0`Uopen)=="`9"
if `C`'n
`Uopen,`*=`C,0
if `9`$L`'n
`!_,at=L.at()
`*=(L.listPlace(at)or 1)-4
`/
anchor(f)
f:Show()
`8f,"Raise")
`/
`C=`Uopen
`!list=not `9`$`>[`C]()or `m
`!n=list `K#list`0L`$L.listCount()or 0
`*=math.max(0,math.min(`*,n-`i))
`!to=math.min(`i,n-`*)
`!got=`9`$to>0`$L.listRows(`*+1,`*+to,{})
if got`$not got[to*3-2]`Tto=0 `/
`!up=PARENT[`C]
f.`N.arg=up
`?(f.`N,up~=`m)
f`A`D
f`A`"`)up`$36`014,-11)
f`A`BWIDTH-(up`$36`014)-122)
f`A:`2(`9`$P.r`Le()`K P.r`Le()`A`0TITLES[`C])
`!`M=n>`i
`]:`2(`M `K("%d-%d of %d"):format(`*+1,`*+to,n)or"")
`Rk=1,`i do
`!r,tint=f.rows[k],COLOURS.can
`!c,st,`Y=r.check`("
r.`J`[,c.arg=`m,`m,`m,`m
`?(r,k<=to)
`?(c,k<=to`$`9)
if k<=to`$`9`'n
`!t,x
t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`!`J=st=="`H"`K"`5`Vx`0STATES[st]
`!m=st=="blocked"`K P.inner.meta(x)
if m`$m[3]`T`J="needs`Vm[3]`/
`Q:`2(short(t[T.TEXT],72-#`J)..(`J~=""`K"  "..(WORDS[st]or"|cffc4b496").. `J .."|r"or""))
r.`J`[="go",t,t
c.arg=t
`?(r.mark,st=="done")
tint=COLOURS[st]or tint
elseif k<=to`'n
`!it=list[`*+k]
`Y=value(it)
`Q:`2(short(it[1],`Y~=""`K 60`076))
r.`J`[=it[2],it[3],it[4]
if not(it[2]or`l[4])`Ttint=COLOURS.`= `/
`/
`a:`2(`Y)
`!left=`9`$38`014
`Q`D
`Q`"LEFT",left,0)
`Q`BWIDTH-8-left-(`Y~=""`K VALUE+12`010))
`8`Q,"`2Color",tint[1],tint[2],tint[3])
`<r.`N`43`408`407,st=="now"`K 0.6`00)
`?(`^,st=="now")
`?(`_,k<to)
`/
`Rk,b`,f.foot)do `?(b,`M `K(k<3`0`9))`/
f`GHEAD+2+math.max(1,to)*TALL+(`M`$FOOT`06))
`/
`#M.lines(`C)`& `>[`C]()`/
`#M.hint(t)
`ft)=="table"`T`& `Uplain(t[T.TEXT]).."\nClick: go`'re. The box: tick`0untick`l by h`K."`/
`!L=`WPlanner
`!t=L`$`U`?`$L.current()
`&"`."..(t `K"\n".. `Uplain(L.`C(t))or"").."\nLeft click: show`0hide`' `:\nRight click: menu\nDrag: move this`j"
`/
]==]
