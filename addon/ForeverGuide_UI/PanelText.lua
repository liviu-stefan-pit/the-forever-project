-- Generated from Panel.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.panelText = [==[
function does.
local 
function
end
 and 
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
 the 
call(
NS.Arrow
ready(L)and L.
State.ask("
 ".. 
level
,"command","
NS.
,nil,
guide
minimap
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
word
Planner
opacity
MenuUtil.CreateContextMenu
dungeons
open
shown
not 
"},
"Talk to somebody first
(arg)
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
onOff(
skipped
window
r.text:SetText(short(
"Put off until later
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
 then
State
later
"..
nil
db.
 is 
:SetPoint("
ready
return
does
.frame
.show(
r.text
`
`"NS=`+NS
`=`9panelText`%loadstring`%`O`9compiling `'`&`$
`"UI,P,`r,T=`9UI,`9Progress,`9`r,`9R`Fe.T
`"call,num=`.call,`.num
`"M={}
`9UIPanel.UI=M
`"`l,WIDTH,TALL=14,350,32
`"TITLES={`C="The `;",`o="Menu",`;s=`k`;",zones="Your starting zone",`7s="Start at a `7",
`m="Behind you",`s=`b",help="Chat comm`Ds"}
`"`# `)
`=`O`9`I `'`9Loader.part("`I")`$
`&`9`I
`$
`"`# short(s,n)
s=`.plain(s):gsub("\n`V ")
`"`N=s:gsub("|c%x%x%x%x%x%x%x%x`V"):gsub("|r`V")
if#`N<=n `'`&s `$
s=`N:sub(1,n-3)
s=s:match("^(.+)%s%S*$")`As
`&s:gsub("[\128-\255]+$`V")..`t."
`$
`"`# `]v)`&v `D"on`joff"`$
`"`# percent(v,default)`&`fnum(v,0,2,default)*100+0.5).."%"`$
`"`is={}
`#`B`o()
`"db=`9db
`z{
{"What should I play now?`Vsuggest`P
{`k`;`-`;s`P
{`kstarting zone`-zones`P
{"Start at a `7`-`7s`P
{"Dungeon `C:`6`]`9char.`L),"`L"`:"Dungeon quests in`1`;.`P
{"Behind you`-`m`VWhat you `^.`P
{`b`-`s`VWhat was too hard,`%when it comes back.`P
{"What to do at this person?`Vhere"`:`Q.`P
{"Show`1nearest task`Vnext`P
{"Arrow:`6`]`v`,),"`,`P
{`.`,Free `D"Drag`1`,, `'click here`jMove`1`,`Vmove`,`P
{"Lock`1`_: `t(`vlock `D"yes`jno"),"lock"`:"Locked, it can`Obe moved `Aresized.`P
{"Window size:`6percent(`v`U,1),"`U`P
{"Background:`6percent(`v`J,0.9),"`J`P
{"Fade in a fight:`6`]`vfade==`E),"fade`P
{"Put new ranks on my action bars:`6`]`vranks~=false),"ranks"`:"At a trainer, a higher rank takes`1place of`1old one.`P
{"Minimap `Z: `t(`v`<.hide==`E `D"hidden`j`N"),"`<"`:"/fg shows`%hides`1`_ too.`P
{"Put everything back in its place`Vreset"`:"Place`%size of`1`_,`1`,`%the `< `Z.`P
{"Undo`1last change`Vundo`P
{"Say`1current task in chat"`8status`P
{"Say memory`%speed in chat"`8perf`P
{"Measure speed:`6`]`9Perf`%`9Perf.on),"measure`P
{"Chat comm`Ds`-help`P
{"Hide`1`;`Vhide`P
}
`$
`#`B`;s()
`"`F={}
f`Ak,o`/`5options"`c
`F[k]={o`X .." `6o.`7s[1].."-`t o.`7s[2]..(o.current `D"  (you are here)"`Ao.best `D"  (fits you)`j"),
"`;",o.`;}
`$
`&`F
`$
`#`Bzones()
`"`F={{"Let `+ find `F"`8start auto"}}
f`A_,id`/`9data.order)do
`=`9data.chains[id]`'`F[#`F+1]={`9data.packs[id][1]`8start`6id:match("^%a+")}`$
`$
`&`F
`$
`#`B`7s()
`"`F={}
f`A`7=1,(`9data.top `A40)-1 do `F[`7]={"Level`6`7`8`7`6`7}`$
`&`F
`$
`#`B`m()
`"L,`F=`),{}
f`Ak,row`/L`%L.`m(40`c
`F[k]={`.left(row),"go",row,"Go back f`Ait, `'for`1rest you `^."}
`$
`F[1]=`F[1]or{"Nothing`w`m you."}
`&`F
`$
`#`B`s()
`"L,`F=`),{}
f`Ak,p`/L`%L.postponed(`c
`F[k]={"Level`6p.`7 ..":`6p.`p,"go",p.quest,"It comes back by itself. Click to do it now anyway."}
`$
`F[1]=`F[1]or{"Nothing`wput off."}
`&`F
`$
`#`Bhelp()
`"`F={}
f`Ak,c`/`9Comm`Ds.`e`%`9Comm`Ds.`e(`c
`F[k]={c[1].."  |cffc4b496`t c[2].."|r"`:`u,c[1].."\n`t c[2]}
`$
`&`F
`$
`"STATES={now="now",can="can be `n now",`n="`n",na="`Oneeded",passed="no longer needed",`^="`^",
blocked="needs a quest first",`M=""}
`"COLOURS={now={1,0.91,0.64},can={0.95,0.92,0.84},`n={0.36,0.75,0.45},`^={0.88,0.58,0.23},
`s={0.49,0.7,0.88}}
`"`# make()
`"f=`.`_("`+List")
`2f,"SetFrameStrata`VHIGH")
`2f`?",`E)
`2f`?Wheel",`E)
f`SWIDTH,`l*TALL+74)
f:SetScale(`*`U)
`>OnMouseWheel",`#(_,delta)`9safe(`.act,"scroll",-3*delta)`$)
`>OnHide",`#()`.`M=`u `$)
f`X=`.`Hs(f)
f`X`010,-10)
f`X:SetWidth(WIDTH-20)
f.rows={}
f`Ak=1,`l do
`"y= -38-(k-1)*TALL
`"r=`.`Z(f,"")
r`036,y)
r`SWIDTH-46,TALL-2)
`~:SetWidth(WIDTH-56)
`2`~,"SetJustifyH`VLEFT")
`"c,mark=`.`Z(f`:"tick")
c`010,y-4)
c`S22,22)
r.check,r.mark,f.rows[k]=c,mark,r
`$
`"x=10
f`A_,b`/{{"Up`Vscroll",-`l,48},{"Down`Vscroll",`l,52},{"Where I am`-`C",94},{"Menu`-`o",56},
{"Close`V`T"`:60}})do
`"e=`.`Z(f,b[1],b[2]`:b[3])
e`Sb[4],24)
e`xBOTTOMLEFT",x,8)
x=x+b[4]+5
`$
`=`g`G)=`d`'`G[#`G+1]="`+List"`$
`.`e=f
`&f
`$
`"`# anchor(f)
f:ClearAllPoints()
`"right,wide=`2`.frame,"GetRight"),`2UIParent,"GetWidth")
`=`gright)=="number"`D `gwide)=="number"`D wide/`*`U-right<WIDTH+10`q
f`xTOPRIGHT",`.frame,"TOPLEFT",-6,0)
else
f`0`.frame,"TOPRIGHT",6,0)
`$
`$
`# M.`i(`p)
`"f,L=`.`e `Amake(),`)
`"`C=(`p `A`.`M)=="`C"
`=`p`q
`.`M,`(=`p,0
`=`C`%L`q
`"_,`N=L.at()
`(=(`N `A1)-4
`$
anchor(f)
f:Show()
`2f,"Raise")
`$
`p=`.`M
`"`e=`O`C`%`is[`p]()`A`u
`"n=`e `D#`e `AL`%L.count()`A0
`(=math.max(0,math.min(`(,n-`l))
`"to=math.min(`l,n-`()
`"got=`C`%to>0`%L.rows(`(+1,`(+to,{})
`=got`%`Ogot[to*3-2]`'to=0 `$
f`X:SetText((`C`%P.r`Fe()`D P.r`Fe()`X `ATITLES[`p])
..(n>`l `D("  %d-%d of %d"):format(`(+1,`(+to,n)or""))
f`Ak=1,`l do
`"r,`\=f.rows[k],COLOURS.can
`"c=r.check
r.`H`W,c.arg=`u`:`u,`u;
(k<=to`%r.Show `Ar.Hide)(r);
(k<=to`%`C`%c.Show `Ac.Hide)(c)
`=k<=to`%`C`q
`"t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`"`H=st=="`s"`D"`7`6x `ASTATES[st]
`"m=st=="blocked"`D P.inner.meta(x)
`=m`%m[3]`'`H="needs`6m[3]`$
`at[T.TEXT],72-#`H).."  |cffc4b496`t `H .."|r")
r.`H`W="go",t,t
c.arg=t
r.mark:SetTexture("Interface\\AddOns\\`+\\media\\`t(st=="`n"`D"here`jbox"))
`\=COLOURS[st]`A`\
else`=k<=to`q
`"it=`e[`(+k]
`ait[1],76))
r.`H`W=it[2],it[3],it[4]
`$
`2`~,"SetTextColor",`\[1],`\[2],`\[3])
`$
`$
`# M.`o(owner)
`=`gMenuUtil)~`d`A`g`K)~="`#"`'`&`.act("`i`V`o")`$
`"lines,act=`is.`o(),`.clicked
`K(owner `AUIParent,`#(_,root)
`2root,"CreateTitle`V`+")
f`A_,it`/lines)do
`"what={`H=it[2],arg=it[3]}
`2root,"CreateButton",it[1],`#()act(what)`$)
`$
`$)
`$
`# M.hint(t)
`=`gt)=`d`'`&`.plain(t[T.TEXT]).."\nClick: go there. The box: tick `Auntick it by h`D."`$
`"L=`9`I
`"t=L`%`.`N`%L.current()
`z"`+`t(t `D"\n`t `.plain(L.`p(t))or"").."\nLeft click: show `Ahide`1`;\nRight click: `o\nDrag: move this `Z"
`$
`"`{={}
`"`# `y(L)`&L`%P.`y`%P.r`Fe()`$
`"`# `M()
`=`O`.`N `'`.show(`E)`$
`$
`"`# `T()
`=`.`e `'`.`e:Hide()`$
`$
`!toggle()`.show(`O`.`N)`$
`!hide()`.show(false)`$
`!`i`R
`M()
M.`i`R
`$
`{.`T=`T
`!scroll(by)`(=`(+by `$
`!`o()M.`o(`.mini)`$
`!`n()
`"L=`)
`=not(`4tick())`'`.`@ task to tick.")`$
`$
`!skip()
`"L=`)
`=`4skip()`'`&`$
`"held=L`%select(2,L.current())
`.`hheld `D"This one`w`n. Close`1`_ `Awalk on.`jThere`wnothing to skip.")
`$
`!undo()
`"L=`)
`.told=`u
`=not(`4undo())`'`.`@thing to take back.")`$
`$
`!stop()
`"L=`)
`=L `'L.stop()`$
`$
`!go`R
`"L=`)
`=not(`4go`R)`'`.`h"That one`w`n al`y.")`$
`$
`!tick`R
`"L=`)
`=arg`%`y(L)`'L.tick(arg,P.status`R~="`n")`$
`$
`!next()
`M()
`*`,=`E
`=`9`I `'`9`I.start()`$
`=`3 `'`3`})`$
`T()
`$
`!here()
`"L=`)
`M()
`.`h`4talk()`D"It`wwritten in`1`_."or`Q.")
`$
`!yes()`5accept")`$
`!no()`5decline")`$
`!suggest()
`M()
`=`r.off `'`&`$
`"s=`5check",`E)
`=`Os `'`&`.`h"You are where you should be.")`$
`r.seen=`E
`5fill",s)
`T()
`$
`!`;(id)
`=`5choose",id)`'`T()else `.`h"This character can`Ofollow that `;.")`$
`$
`!comm`D(line)
`9runComm`D(line)
`T()
`$
`!`L()`9runComm`D("`L `t(`9char.`L `D"off`jon"))`$
`!measure()`9runComm`D("perf `t(`9Perf`%`9Perf.on `D"off`jon"))`$
`!known()`9`[.known=`E `$
`!reload()
`=ReloadUI `'ReloadUI()`$
`$
`!noreload()`9Loader.reloadFor=`u `$
`!ranks()`*ranks=`*ranks==false `$
`!notrain()`9char.trained.hid=`r.`7()`$
`!`,()
`*`,=`O`*`,
`=`3 `'`3`})`$
`$
`!move`,()
`M()
`"A=`3
`=A `'A`})`$
`"f=A`%`*`,`%A`|
`=`Of `'`&`.`@ `, on`1screen now.")`$
`.`,Free=`O`.`,Free
`2f,"SetMovable",`E)
`2f,"SetClampedToScreen",`E)
`2f,"SetDontSavePosition",`E)
`2f`?",`.`,Free)
`2f,"RegisterForDrag`VLeftButton")
`>OnDragStart",`#(self)`2self,"StartMoving")`$)
`>OnDragStop",`#(self)
`2self,"StopMovingOrSizing")
`.save(self,"`,")
`$)
`$
`!lock()
`*lock=`*lock~=`E
`.`Y
`$
`!`U()
`"was,at=num(`*`U,0.8,1.4,1),`9`[.at
`"to=`fwas*10+1.5)/10
`=to>1.4 `'to=0.8 `$
`*`U=to
`=`gat)=`d`D num(at[3],0,0)`D num(at[4],0,0)`'at[3],at[4]=at[3]*was/to,at[4]*was/to `$
`.`Y
`$
`!`J()
`"to=`fnum(`*`J,0,1,0.9)*10+0.5)-2
`*`J=to<0`%1 `Ato/10
`.`Y
`$
`!fade()
`*fade=`*fade~=`E
`.`Y
`$
`!`<()
`*`<.hide=`*`<.hide~=`E
`.place()
`$
`!reset()
`"s,db=`9`[,`9db
s.at,s.w,s.h,s.`,=`u`:`u,`u
`v`U,`v`J,`v`<.angle,`v`<.hide,`.`,Free=1`:200,false,`u
`M()
`.`Y
`.place()
`=`3`%`3`|`q
`3.anchor("TOP",0,-120)
`2`3`|`?",false)
`$
`$
`# M.act(`H,arg)
`=`H=="bars"then
`9Trainer.`{`R
else`=`{[`H]then
`{[`H]`R
else
`z
`$
`.refresh()
`=`.`M`%`H~="`i"`'M.`i()`$
`$
]==]
