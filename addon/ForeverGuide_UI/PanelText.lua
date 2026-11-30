-- Generated from Panel.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.panelText = [==[
function does.
local 
function
end
return 
 and 
then 
UI.offset
planner()
NS.db.
ForeverGuide
arrow
","page","
UI.
 in ipairs(
:SetPoint("TOPLEFT",
call(
NS.Arrow
ready(L)and L.
 the 
State.ask("
,"command","
 ".. 
level
guide
minimap
NS.
,nil
f:SetScript("
if 
,"EnableMouse
toast("There is no
or 
 pages.
steps
and
true
out
UISpecialFrames
Planner
opacity
MenuUtil.CreateContextMenu
dungeons
open
shown
word
not 
"},
"Talk to somebody first
:SetSize(
close
scale
","
,r.arg,r.tip
.title
apply()
button
char.tracker
colour
skipped
window
r.text:SetText(short(
"Put off until later
(arg)
)or{})do
="table"
list
math.floor(
type(
toast(
page
"or"
"Choose a 
ROWS
behind
done
menu
name
onOff(
 then
later
"..
 is 
:SetPoint("
State
db.
ready
.frame
.show(
r.text
`
`"NS=`+NS
`>`;panelText`&loadstring`&`O`;compiling `'`%`$
`"UI,P,`v,T=`;UI,`;Progress,`;`v,`;R`Fe.T
`"call,num=`.call,`.num
`"M={}
`;UIPanel.UI=M
`"`k,WIDTH,TALL=14,350,32
`"TITLES={`C="The `9",`n="Menu",`9s=`j`9",zones="Your starting zone",`8s="Start at a `8",
`l="Behind you",`r=`_",help="Chat comm`Ds"}
`"`# `)
`>`O`;`H `'`;Loader.part("`H")`$
`%`;`H
`$
`"`# short(s,n)
s=`.plain(s):gsub("\n`U ")
`"`M=s:gsub("|c%x%x%x%x%x%x%x%x`U"):gsub("|r`U")
if#`M<=n `'`%s `$
s=`M:sub(1,n-3)
s=s:match("^(.+)%s%S*$")`As
`%s:gsub("[\128-\255]+$`U")..`s."
`$
`"`# `pv)`%v `D"on`ioff"`$
`"`# percent(v,default)`%`enum(v,0,2,default)*100+0.5).."%"`$
`"`hs={}
`#`B`n()
`"db=`;db
return{
{"What should I play now?`Usuggest`P
{`j`9`-`9s`P
{`jstarting zone`-zones`P
{"Start at a `8`-`8s`P
{"Dungeon `C:`7`p`;char.`K),"`K"`<,"Dungeon quests in`4`9.`P
{"Behind you`-`l`UWhat you `\.`P
{`_`-`r`UWhat was too hard,`&when it comes back.`P
{"What to do at this person?`Uhere"`<,`Q.`P
{"Show`4nearest task`Unext`P
{"Arrow:`7`p`w`,),"`,`P
{`.`,Free `D"Drag`4`,, `'click here`iMove`4`,`Umove`,`P
{"Lock`4`]: `s(`wlock `D"yes`ino"),"lock"`<,"Locked, it can`Obe moved `Aresized.`P
{"Window size:`7percent(`w`T,1),"`T`P
{"Background:`7percent(`w`I,0.9),"`I`P
{"Fade in a fight:`7`p`wfade==`E),"fade`P
{"Minimap `Y: `s(`w`:.hide==`E `D"hidden`i`M"),"`:"`<,"/fg shows`&hides`4`] too.`P
{"Put everything back in its place`Ureset"`<,"Place`&size of`4`],`4`,`&the `: `Y.`P
{"Undo`4last change`Uundo`P
{"Say`4current task in chat"`6status`P
{"Say memory`&speed in chat"`6perf`P
{"Measure speed:`7`p`;Perf`&`;Perf.on),"measure`P
{"Chat comm`Ds`-help`P
{"Hide`4`9`Uhide`P
}
`$
`#`B`9s()
`"`F={}
f`Ak,o`/`5options"`b
`F[k]={o`W .." `7o.`8s[1].."-`s o.`8s[2]..(o.current `D"  (you are here)"`Ao.best `D"  (fits you)`i"),
"`9",o.`9}
`$
`%`F
`$
`#`Bzones()
`"`F={{"Let `+ find `F"`6start auto"}}
f`A_,id`/`;data.order)do
`>`;data.chains[id]`'`F[#`F+1]={`;data.packs[id][1]`6start`7id:match("^%a+")}`$
`$
`%`F
`$
`#`B`8s()
`"`F={}
f`A`8=1,(`;data.top `A40)-1 do `F[`8]={"Level`7`8`6`8`7`8}`$
`%`F
`$
`#`B`l()
`"L,`F=`),{}
f`Ak,row`/L`&L.`l(40`b
`F[k]={`.left(row),"go",row,"Go back f`Ait, `'for`4rest you `\."}
`$
`F[1]=`F[1]or{"Nothing`t`l you."}
`%`F
`$
`#`B`r()
`"L,`F=`),{}
f`Ak,p`/L`&L.postponed(`b
`F[k]={"Level`7p.`8 ..":`7p.`o,"go",p.quest,"It comes back by itself. Click to do it now anyway."}
`$
`F[1]=`F[1]or{"Nothing`tput off."}
`%`F
`$
`#`Bhelp()
`"`F={}
f`Ak,c`/`;Comm`Ds.`d`&`;Comm`Ds.`d(`b
`F[k]={c[1].."  |cffc4b496`s c[2].."|r"`<`<,c[1].."\n`s c[2]}
`$
`%`F
`$
`"STATES={now="now",can="can be `m now",`m="`m",na="`Oneeded",passed="no longer needed",`\="`\",
blocked="needs a quest first",`L=""}
`"COLOURS={now={1,0.91,0.64},can={0.95,0.92,0.84},`m={0.36,0.75,0.45},`\={0.88,0.58,0.23},
`r={0.49,0.7,0.88}}
`"`# make()
`"f=`.`]("`+List")
`1f,"SetFrameStrata`UHIGH")
`1f`?",`E)
`1f`?Wheel",`E)
f`RWIDTH,`k*TALL+74)
f:SetScale(`*`T)
`=OnMouseWheel",`#(_,delta)`;safe(`.act,"scroll",-3*delta)`$)
`=OnHide",`#()`.`L=nil `$)
f`W=`.`Ns(f)
f`W`010,-10)
f`W:SetWidth(WIDTH-20)
f.rows={}
f`Ak=1,`k do
`"y= -38-(k-1)*TALL
`"r=`.`Y(f,"")
r`036,y)
r`RWIDTH-46,TALL-2)
`{:SetWidth(WIDTH-56)
`1`{,"SetJustifyH`ULEFT")
`"c,mark=`.`Y(f`<,"tick")
c`010,y-4)
c`R22,22)
r.check,r.mark,f.rows[k]=c,mark,r
`$
`"x=10
f`A_,b`/{{"Up`Uscroll",-`k,48},{"Down`Uscroll",`k,52},{"Where I am`-`C",94},{"Menu`-`n",56},
{"Close`U`S"`<,60}})do
`"e=`.`Y(f,b[1],b[2]`<,b[3])
e`Rb[4],24)
e`uBOTTOMLEFT",x,8)
x=x+b[4]+5
`$
`>`f`G)=`c`'`G[#`G+1]="`+List"`$
`.`d=f
`%f
`$
`"`# anchor(f)
f:ClearAllPoints()
`"right,wide=`1`.frame,"GetRight"),`1UIParent,"GetWidth")
`>`fright)=="number"`D `fwide)=="number"`D wide/`*`T-right<WIDTH+10`q
f`uTOPRIGHT",`.frame,"TOPLEFT",-6,0)
else
f`0`.frame,"TOPRIGHT",6,0)
`$
`$
`# M.`h(`o)
`"f,L=`.`d `Amake(),`)
`"`C=(`o `A`.`L)=="`C"
`>`o`q
`.`L,`(=`o,0
`>`C`&L`q
`"_,`M=L.at()
`(=(`M `A1)-4
`$
anchor(f)
f:Show()
`1f,"Raise")
`$
`o=`.`L
`"`d=`O`C`&`hs[`o]()`Anil
`"n=`d `D#`d `AL`&L.count()`A0
`(=math.max(0,math.min(`(,n-`k))
`"to=math.min(`k,n-`()
`"got=`C`&to>0`&L.rows(`(+1,`(+to,{})
f`W:SetText((`C`&P.r`Fe()`D P.r`Fe()`W `ATITLES[`o])
..(n>`k `D("  %d-%d of %d"):format(`(+1,`(+to,n)or""))
f`Ak=1,`k do
`"r,`[=f.rows[k],COLOURS.can
`"c=r.check
r.`N`V,c.arg=nil`<`<`<;
(k<=to`&r.Show `Ar.Hide)(r);
(k<=to`&`C`&c.Show `Ac.Hide)(c)
`>k<=to`&`C`q
`"t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`"`N=st=="`r"`D"`8`7x `ASTATES[st]
`"m=st=="blocked"`D P.inner.meta(x)
`>m`&m[3]`'`N="needs`7m[3]`$
`^t[T.TEXT],72-#`N).."  |cffc4b496`s `N .."|r")
r.`N`V="go",t,t
c.arg=t
r.mark:SetTexture("Interface\\AddOns\\`+\\media\\`s(st=="`m"`D"here`ibox"))
`[=COLOURS[st]`A`[
else`>k<=to`q
`"it=`d[`(+k]
`^it[1],76))
r.`N`V=it[2],it[3],it[4]
`$
`1`{,"SetTextColor",`[[1],`[[2],`[[3])
`$
`$
`# M.`n(owner)
`>`fMenuUtil)~`c`A`f`J)~="`#"`'`%`.act("`h`U`n")`$
`"lines,act=`hs.`n(),`.clicked
`J(owner `AUIParent,`#(_,root)
`1root,"CreateTitle`U`+")
f`A_,it`/lines)do
`"what={`N=it[2],arg=it[3]}
`1root,"CreateButton",it[1],`#()act(what)`$)
`$
`$)
`$
`# M.hint(t)
`>`ft)=`c`'`%`.plain(t[T.TEXT]).."\nClick: go there. The box: tick `Auntick it by h`D."`$
`"L=`;`H
`"t=L`&`.`M`&L.current()
return"`+`s(t `D"\n`s `.plain(L.`o(t))or"").."\nLeft click: show `Ahide`4`9\nRight click: `n\nDrag: move this `Y"
`$
`"does={}
`"`# `x(L)`%L`&P.`x`&P.r`Fe()`$
`"`# `L()
`>`O`.`M `'`.show(`E)`$
`$
`"`# `S()
`>`.`d `'`.`d:Hide()`$
`$
`!toggle()`.show(`O`.`M)`$
`!hide()`.show(false)`$
`!`h`a
`L()
M.`h`a
`$
does.`S=`S
`!scroll(by)`(=`(+by `$
`!`n()M.`n(`.mini)`$
`!`m()
`"L=`)
`>not(`3tick())`'`.`@ task to tick.")`$
`$
`!skip()
`"L=`)
`>`3skip()`'`%`$
`"held=L`&select(2,L.current())
`.`gheld `D"This one`t`m. Close`4`] `Awalk on.`iThere`tnothing to skip.")
`$
`!undo()
`"L=`)
`.told=nil
`>not(`3undo())`'`.`@thing to take back.")`$
`$
`!stop()
`"L=`)
`>L `'L.stop()`$
`$
`!go`a
`"L=`)
`>not(`3go`a)`'`.`g"That one`t`m al`x.")`$
`$
`!tick`a
`"L=`)
`>arg`&`x(L)`'L.tick(arg,P.status`a~="`m")`$
`$
`!next()
`L()
`*`,=`E
`>`;`H `'`;`H.start()`$
`>`2 `'`2`z)`$
`S()
`$
`!here()
`"L=`)
`L()
`.`g`3talk()`D"It`twritten in`4`]."or`Q.")
`$
`!yes()`5accept")`$
`!no()`5decline")`$
`!suggest()
`L()
`>`v.off `'`%`$
`"s=`5check",`E)
`>`Os `'`%`.`g"You are where you should be.")`$
`v.seen=`E
`5fill",s)
`S()
`$
`!`9(id)
`>`5choose",id)`'`S()else `.`g"This character can`Ofollow that `9.")`$
`$
`!comm`D(line)
`;runComm`D(line)
`S()
`$
`!`K()`;runComm`D("`K `s(`;char.`K `D"off`ion"))`$
`!measure()`;runComm`D("perf `s(`;Perf`&`;Perf.on `D"off`ion"))`$
`!known()`;`Z.known=`E `$
`!reload()
`>ReloadUI `'ReloadUI()`$
`$
`!noreload()`;Loader.reloadFor=nil `$
`!`,()
`*`,=`O`*`,
`>`2 `'`2`z)`$
`$
`!move`,()
`L()
`"A=`2
`>A `'A`z)`$
`"f=A`&`*`,`&A`y
`>`Of `'`%`.`@ `, on`4screen now.")`$
`.`,Free=`O`.`,Free
`1f,"SetMovable",`E)
`1f,"SetClampedToScreen",`E)
`1f,"SetDontSavePosition",`E)
`1f`?",`.`,Free)
`1f,"RegisterForDrag`ULeftButton")
`=OnDragStart",`#(self)`1self,"StartMoving")`$)
`=OnDragStop",`#(self)
`1self,"StopMovingOrSizing")
`.save(self,"`,")
`$)
`$
`!lock()
`*lock=`*lock~=`E
`.`X
`$
`!`T()
`"was,at=num(`*`T,0.8,1.4,1),`;`Z.at
`"to=`ewas*10+1.5)/10
`>to>1.4 `'to=0.8 `$
`*`T=to
`>`fat)=`c`D num(at[3],0,0)`D num(at[4],0,0)`'at[3],at[4]=at[3]*was/to,at[4]*was/to `$
`.`X
`$
`!`I()
`"to=`enum(`*`I,0,1,0.9)*10+0.5)-2
`*`I=to<0`&1 `Ato/10
`.`X
`$
`!fade()
`*fade=`*fade~=`E
`.`X
`$
`!`:()
`*`:.hide=`*`:.hide~=`E
`.place()
`$
`!reset()
`"s,db=`;`Z,`;db
s.at,s.w,s.h,s.`,=nil`<`<`<
`w`T,`w`I,`w`:.angle,`w`:.hide,`.`,Free=1`<,200,false`<
`L()
`.`X
`.place()
`>`2`&`2`y`q
`2.anchor("TOP",0,-120)
`1`2`y`?",false)
`$
`$
`# M.act(`N,arg)
`>`Odoes[`N]`'`%`$
does[`N]`a
`.refresh()
`>`.`L`&`N~="`h"`'M.`h()`$
`$
]==]
