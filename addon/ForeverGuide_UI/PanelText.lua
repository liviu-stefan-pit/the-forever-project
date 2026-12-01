-- Generated from Panel.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.panelText = [==[
function does.
local 
function
 and 
end
return 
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
if 
f:SetScript("
,"EnableMouse
toast("There is no
or 
 pages.
steps
and
true
out
UISpecialFrames
not 
Planner
opacity
MenuUtil.CreateContextMenu
dungeons
open
shown
word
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
`=`;panelText`$loadstring`$`H`;compiling `'`&`%
`"UI,P,`v,T=`;UI,`;Progress,`;`v,`;R`Fe.T
`"call,num=`.call,`.num
`"M={}
`;UIPanel.UI=M
`"`k,WIDTH,TALL=14,350,32
`"TITLES={`C="The `9",`n="Menu",`9s=`j`9",zones="Your starting zone",`8s="Start at a `8",
`l="Behind you",`r=`_",help="Chat comm`Ds"}
`"`# `)
`=`H`;`I `'`;Loader.part("`I")`%
`&`;`I
`%
`"`# short(s,n)
s=`.plain(s):gsub("\n`U ")
`"`N=s:gsub("|c%x%x%x%x%x%x%x%x`U"):gsub("|r`U")
if#`N<=n `'`&s `%
s=`N:sub(1,n-3)
s=s:match("^(.+)%s%S*$")`As
`&s:gsub("[\128-\255]+$`U")..`s."
`%
`"`# `pv)`&v `D"on`ioff"`%
`"`# percent(v,default)`&`enum(v,0,2,default)*100+0.5).."%"`%
`"`hs={}
`#`B`n()
`"db=`;db
return{
{"What should I play now?`Usuggest`P
{`j`9`-`9s`P
{`jstarting zone`-zones`P
{"Start at a `8`-`8s`P
{"Dungeon `C:`7`p`;char.`L),"`L"`<,"Dungeon quests in`4`9.`P
{"Behind you`-`l`UWhat you `\.`P
{`_`-`r`UWhat was too hard,`$when it comes back.`P
{"What to do at this person?`Uhere"`<,`Q.`P
{"Show`4nearest task`Unext`P
{"Arrow:`7`p`w`,),"`,`P
{`.`,Free `D"Drag`4`,, `'click here`iMove`4`,`Umove`,`P
{"Lock`4`]: `s(`wlock `D"yes`ino"),"lock"`<,"Locked, it can`Hbe moved `Aresized.`P
{"Window size:`7percent(`w`T,1),"`T`P
{"Background:`7percent(`w`J,0.9),"`J`P
{"Fade in a fight:`7`p`wfade==`E),"fade`P
{"Minimap `Y: `s(`w`:.hide==`E `D"hidden`i`N"),"`:"`<,"/fg shows`$hides`4`] too.`P
{"Put everything back in its place`Ureset"`<,"Place`$size of`4`],`4`,`$the `: `Y.`P
{"Undo`4last change`Uundo`P
{"Say`4current task in chat"`6status`P
{"Say memory`$speed in chat"`6perf`P
{"Measure speed:`7`p`;Perf`$`;Perf.on),"measure`P
{"Chat comm`Ds`-help`P
{"Hide`4`9`Uhide`P
}
`%
`#`B`9s()
`"`F={}
f`Ak,o`/`5options"`b
`F[k]={o`W .." `7o.`8s[1].."-`s o.`8s[2]..(o.current `D"  (you are here)"`Ao.best `D"  (fits you)`i"),
"`9",o.`9}
`%
`&`F
`%
`#`Bzones()
`"`F={{"Let `+ find `F"`6start auto"}}
f`A_,id`/`;data.order)do
`=`;data.chains[id]`'`F[#`F+1]={`;data.packs[id][1]`6start`7id:match("^%a+")}`%
`%
`&`F
`%
`#`B`8s()
`"`F={}
f`A`8=1,(`;data.top `A40)-1 do `F[`8]={"Level`7`8`6`8`7`8}`%
`&`F
`%
`#`B`l()
`"L,`F=`),{}
f`Ak,row`/L`$L.`l(40`b
`F[k]={`.left(row),"go",row,"Go back f`Ait, `'for`4rest you `\."}
`%
`F[1]=`F[1]or{"Nothing`t`l you."}
`&`F
`%
`#`B`r()
`"L,`F=`),{}
f`Ak,p`/L`$L.postponed(`b
`F[k]={"Level`7p.`8 ..":`7p.`o,"go",p.quest,"It comes back by itself. Click to do it now anyway."}
`%
`F[1]=`F[1]or{"Nothing`tput off."}
`&`F
`%
`#`Bhelp()
`"`F={}
f`Ak,c`/`;Comm`Ds.`d`$`;Comm`Ds.`d(`b
`F[k]={c[1].."  |cffc4b496`s c[2].."|r"`<`<,c[1].."\n`s c[2]}
`%
`&`F
`%
`"STATES={now="now",can="can be `m now",`m="`m",na="`Hneeded",passed="no longer needed",`\="`\",
blocked="needs a quest first",`M=""}
`"COLOURS={now={1,0.91,0.64},can={0.95,0.92,0.84},`m={0.36,0.75,0.45},`\={0.88,0.58,0.23},
`r={0.49,0.7,0.88}}
`"`# make()
`"f=`.`]("`+List")
`1f,"SetFrameStrata`UHIGH")
`1f`?",`E)
`1f`?Wheel",`E)
f`RWIDTH,`k*TALL+74)
f:SetScale(`*`T)
`>OnMouseWheel",`#(_,delta)`;safe(`.act,"scroll",-3*delta)`%)
`>OnHide",`#()`.`M=nil `%)
f`W=`.`Os(f)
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
`%
`"x=10
f`A_,b`/{{"Up`Uscroll",-`k,48},{"Down`Uscroll",`k,52},{"Where I am`-`C",94},{"Menu`-`n",56},
{"Close`U`S"`<,60}})do
`"e=`.`Y(f,b[1],b[2]`<,b[3])
e`Rb[4],24)
e`uBOTTOMLEFT",x,8)
x=x+b[4]+5
`%
`=`f`G)=`c`'`G[#`G+1]="`+List"`%
`.`d=f
`&f
`%
`"`# anchor(f)
f:ClearAllPoints()
`"right,wide=`1`.frame,"GetRight"),`1UIParent,"GetWidth")
`=`fright)=="number"`D `fwide)=="number"`D wide/`*`T-right<WIDTH+10`q
f`uTOPRIGHT",`.frame,"TOPLEFT",-6,0)
else
f`0`.frame,"TOPRIGHT",6,0)
`%
`%
`# M.`h(`o)
`"f,L=`.`d `Amake(),`)
`"`C=(`o `A`.`M)=="`C"
`=`o`q
`.`M,`(=`o,0
`=`C`$L`q
`"_,`N=L.at()
`(=(`N `A1)-4
`%
anchor(f)
f:Show()
`1f,"Raise")
`%
`o=`.`M
`"`d=`H`C`$`hs[`o]()`Anil
`"n=`d `D#`d `AL`$L.count()`A0
`(=math.max(0,math.min(`(,n-`k))
`"to=math.min(`k,n-`()
`"got=`C`$to>0`$L.rows(`(+1,`(+to,{})
`=got`$`Hgot[to*3-2]`'to=0 `%
f`W:SetText((`C`$P.r`Fe()`D P.r`Fe()`W `ATITLES[`o])
..(n>`k `D("  %d-%d of %d"):format(`(+1,`(+to,n)or""))
f`Ak=1,`k do
`"r,`[=f.rows[k],COLOURS.can
`"c=r.check
r.`O`V,c.arg=nil`<`<`<;
(k<=to`$r.Show `Ar.Hide)(r);
(k<=to`$`C`$c.Show `Ac.Hide)(c)
`=k<=to`$`C`q
`"t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`"`O=st=="`r"`D"`8`7x `ASTATES[st]
`"m=st=="blocked"`D P.inner.meta(x)
`=m`$m[3]`'`O="needs`7m[3]`%
`^t[T.TEXT],72-#`O).."  |cffc4b496`s `O .."|r")
r.`O`V="go",t,t
c.arg=t
r.mark:SetTexture("Interface\\AddOns\\`+\\media\\`s(st=="`m"`D"here`ibox"))
`[=COLOURS[st]`A`[
else`=k<=to`q
`"it=`d[`(+k]
`^it[1],76))
r.`O`V=it[2],it[3],it[4]
`%
`1`{,"SetTextColor",`[[1],`[[2],`[[3])
`%
`%
`# M.`n(owner)
`=`fMenuUtil)~`c`A`f`K)~="`#"`'`&`.act("`h`U`n")`%
`"lines,act=`hs.`n(),`.clicked
`K(owner `AUIParent,`#(_,root)
`1root,"CreateTitle`U`+")
f`A_,it`/lines)do
`"what={`O=it[2],arg=it[3]}
`1root,"CreateButton",it[1],`#()act(what)`%)
`%
`%)
`%
`# M.hint(t)
`=`ft)=`c`'`&`.plain(t[T.TEXT]).."\nClick: go there. The box: tick `Auntick it by h`D."`%
`"L=`;`I
`"t=L`$`.`N`$L.current()
return"`+`s(t `D"\n`s `.plain(L.`o(t))or"").."\nLeft click: show `Ahide`4`9\nRight click: `n\nDrag: move this `Y"
`%
`"does={}
`"`# `x(L)`&L`$P.`x`$P.r`Fe()`%
`"`# `M()
`=`H`.`N `'`.show(`E)`%
`%
`"`# `S()
`=`.`d `'`.`d:Hide()`%
`%
`!toggle()`.show(`H`.`N)`%
`!hide()`.show(false)`%
`!`h`a
`M()
M.`h`a
`%
does.`S=`S
`!scroll(by)`(=`(+by `%
`!`n()M.`n(`.mini)`%
`!`m()
`"L=`)
`=not(`3tick())`'`.`@ task to tick.")`%
`%
`!skip()
`"L=`)
`=`3skip()`'`&`%
`"held=L`$select(2,L.current())
`.`gheld `D"This one`t`m. Close`4`] `Awalk on.`iThere`tnothing to skip.")
`%
`!undo()
`"L=`)
`.told=nil
`=not(`3undo())`'`.`@thing to take back.")`%
`%
`!stop()
`"L=`)
`=L `'L.stop()`%
`%
`!go`a
`"L=`)
`=not(`3go`a)`'`.`g"That one`t`m al`x.")`%
`%
`!tick`a
`"L=`)
`=arg`$`x(L)`'L.tick(arg,P.status`a~="`m")`%
`%
`!next()
`M()
`*`,=`E
`=`;`I `'`;`I.start()`%
`=`2 `'`2`z)`%
`S()
`%
`!here()
`"L=`)
`M()
`.`g`3talk()`D"It`twritten in`4`]."or`Q.")
`%
`!yes()`5accept")`%
`!no()`5decline")`%
`!suggest()
`M()
`=`v.off `'`&`%
`"s=`5check",`E)
`=`Hs `'`&`.`g"You are where you should be.")`%
`v.seen=`E
`5fill",s)
`S()
`%
`!`9(id)
`=`5choose",id)`'`S()else `.`g"This character can`Hfollow that `9.")`%
`%
`!comm`D(line)
`;runComm`D(line)
`S()
`%
`!`L()`;runComm`D("`L `s(`;char.`L `D"off`ion"))`%
`!measure()`;runComm`D("perf `s(`;Perf`$`;Perf.on `D"off`ion"))`%
`!known()`;`Z.known=`E `%
`!reload()
`=ReloadUI `'ReloadUI()`%
`%
`!noreload()`;Loader.reloadFor=nil `%
`!`,()
`*`,=`H`*`,
`=`2 `'`2`z)`%
`%
`!move`,()
`M()
`"A=`2
`=A `'A`z)`%
`"f=A`$`*`,`$A`y
`=`Hf `'`&`.`@ `, on`4screen now.")`%
`.`,Free=`H`.`,Free
`1f,"SetMovable",`E)
`1f,"SetClampedToScreen",`E)
`1f,"SetDontSavePosition",`E)
`1f`?",`.`,Free)
`1f,"RegisterForDrag`ULeftButton")
`>OnDragStart",`#(self)`1self,"StartMoving")`%)
`>OnDragStop",`#(self)
`1self,"StopMovingOrSizing")
`.save(self,"`,")
`%)
`%
`!lock()
`*lock=`*lock~=`E
`.`X
`%
`!`T()
`"was,at=num(`*`T,0.8,1.4,1),`;`Z.at
`"to=`ewas*10+1.5)/10
`=to>1.4 `'to=0.8 `%
`*`T=to
`=`fat)=`c`D num(at[3],0,0)`D num(at[4],0,0)`'at[3],at[4]=at[3]*was/to,at[4]*was/to `%
`.`X
`%
`!`J()
`"to=`enum(`*`J,0,1,0.9)*10+0.5)-2
`*`J=to<0`$1 `Ato/10
`.`X
`%
`!fade()
`*fade=`*fade~=`E
`.`X
`%
`!`:()
`*`:.hide=`*`:.hide~=`E
`.place()
`%
`!reset()
`"s,db=`;`Z,`;db
s.at,s.w,s.h,s.`,=nil`<`<`<
`w`T,`w`J,`w`:.angle,`w`:.hide,`.`,Free=1`<,200,false`<
`M()
`.`X
`.place()
`=`2`$`2`y`q
`2.anchor("TOP",0,-120)
`1`2`y`?",false)
`%
`%
`# M.act(`O,arg)
`=`Hdoes[`O]`'`&`%
does[`O]`a
`.refresh()
`=`.`M`$`O~="`h"`'M.`h()`%
`%
]==]
