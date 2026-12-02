-- Generated from Panel.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.panelText = [==[
function does.
local 
function
end
 and 
then 
return 
NS.db.
UI.offset
planner()
 the 
: ".. onOff(
ForeverGuide
arrow
UI.
","page","
NS.
 in ipairs(
:SetPoint("TOPLEFT",
call(
,"command","
,nil,
ready(L)and L.
State.ask("
level
if 
guide
Planner
minimap
f:SetScript("
,"EnableMouse
toast(
or 
and
 pages.
dungeons
steps
true
not 
".. 
word
Arrow
out
"},
UISpecialFrames
opacity
"There is 
Marks.plates()
MenuUtil.CreateContextMenu
open
shown
window
 markers over people need
"Talk to somebody first
(arg)
:SetSize(
close
scale
","
,r.arg,r.tip
.title
apply()
behind
button
char.tracker
colour
skipped
r.text:SetText(short(
 nameplates
"Put off until later
)or{})do
="table"
done
false
list
math.floor(
type(
page
"Choose a 
 then
State
"or"
nil
ready
Marks
later
db.
 is 
:SetPoint("
return
does
 in 
.frame
`
`"NS=`-NS
`:`1panelText`%loadstring`%`G`1compiling `&`'`$
`"UI,P,`r,T=`1UI,`1Progress,`1`r,`1R`Ke.T
`"call,num=`/call,`/num
`"M={}
`1UIPanel.UI=M
`"ROWS,WIDTH,TALL=14,350,32
`"TITLES={`E="The `;",menu="Menu",`;s=`p`;",zones="Your starting zone",`9s="Start at a `9",
`_="Behind you",`w=`g",help="Chat comm`Bs"}
`"`# `*
`:`G`1`< `&`1Loader.part("`<")`$
`'`1`<
`$
`"`# short(s,n)
s=`/plain(s):gsub("\n`[ ")
`"`S=s:gsub("|c%x%x%x%x%x%x%x%x`["):gsub("|r`[")
if#`S<=n `&`'s `$
s=`S:sub(1,n-3)
s=s:match("^(.+)%s%S*$")`As
`'s:gsub("[\128-\255]+$`[").."..."
`$
`"`# onOff(v)`'v `B"on`soff"`$
`"`# percent(v,default)`'`mnum(v,0,2,default)*100+0.5).."%"`$
`"`os={}
`#`Cmenu()
`"db=`1db
`{{
{"What should I play now?`[suggest`L
{`p`;`0`;s`L
{`pstarting zone`0zones`L
{"Start at a `9`0`9s`L
{"Dungeon `E`,`1char.`D),"`D"`6"Dungeon quests in`+`;.`L
{"Behind you`0`_`[What you `d.`L
{`g`0`w`[What was too hard,`%when it comes back.`L
{"What to do at this person?`[here"`6`V.`L
{"Show`+nearest task`[next"`6"Of all that can be `j now`}this step.`L
{"Why this task? (chat)"`5why`L
{"`J`,`x`.),"`.`L
{"Mark NPCs`,`xmarks~=`k),"marks"`6"A small marker over`+people`%monsters of`+step. Where`+game draws a nameplate, `Gin `D.`L
`1`v`%`1`P~=`t `B{"Fri`$ly`f`,`1`P),"plates",`G`1`P,"The game's setting. The`U it."}
or{"Fri`$ly`f: see`+game's options"`6`t,"The`U them.`L
{`/`.Free `B"Drag`+`., `&click here`sMove`+`.`[move`.`L
{"Lock`+`T: "..(`xlock `B"yes`sno"),"lock"`6"Locked, it can`Gbe moved `Aresized.`L
{"Window size: `Hpercent(`x`Z,1),"`Z`L
{"Background: `Hpercent(`x`N,0),"`N"`6"0%: no `T `_`+`Is.`L
{"Fade`}a fight`,`xfade==`F),"fade`L
{"Put new ranks on my action bars`,`xranks~=`k),"ranks"`6"At a trainer, a higher rank takes`+place of`+old one.`L
{"Minimap `a: "..(`x`=.hide==`F `B"hidden`s`S"),"`="`6"/fg shows`%hides`+`T too.`L
{"Put everything back`}its place`[reset"`6"Place`%size of`+`T,`+`.`%the `= `a.`L
{"Undo`+last change`[undo`L
{"Say`+current task`}chat"`5status`L
{"Say memory`%speed`}chat"`5perf`L
{"Measure speed`,`1Perf`%`1Perf.on),"measure`L
{"Chat comm`Bs`0help`L
{"Hide`+`;`[hide`L
}
`$
`#`C`;s()
`"`K={}
f`Ak,o`2`8options"`h
`K[k]={o`] .."  `Ho.`9s[1].."-`Ho.`9s[2]..(o.current `B"  (you are here)"`Ao.best `B"  (fits you)`s"),
"`;",o.`;}
`$
`'`K
`$
`#`Czones()
`"`K={{"Let `- find `K"`5start auto"}}
f`A_,id`2`1data.order)do
`:`1data.chains[id]`&`K[#`K+1]={`1data.packs[id][1]`5start `Hid:match("^%a+")}`$
`$
`'`K
`$
`#`C`9s()
`"`K={}
f`A`9=1,(`1data.top `A40)-1 do `K[`9]={"Level `H`9`5`9 `H`9}`$
`'`K
`$
`#`C`_()
`"L,`K=`*,{}
f`Ak,row`2L`%L.`_(40`h
`K[k]={`/left(row),"go",row,"Go back f`Ait, `&for`+rest you `d."}
`$
`K[1]=`K[1]or{"Nothing`y`_ you."}
`'`K
`$
`#`C`w()
`"L,`K=`*,{}
f`Ak,p`2L`%L.postponed(`h
`K[k]={"Level `Hp.`9 ..": `Hp.name,"go",p.quest,"It comes back by itself. Click to do it now anyway."}
`$
`K[1]=`K[1]or{"Nothing`yput off."}
`'`K
`$
`#`Chelp()
`"`K={}
f`Ak,c`2`1Comm`Bs.`l`%`1Comm`Bs.`l(`h
`K[k]={c[1].."  |cffc4b496`Hc[2].."|r"`6`t,c[1].."\n`Hc[2]}
`$
`'`K
`$
`"STATES={now="now",can="can be `j now",`j="`j",na="`Gneeded",passed="no longer needed",`d="`d",
blocked="needs a quest first",`R=""}
`"COLOURS={now={1,0.91,0.64},can={0.95,0.92,0.84},`j={0.36,0.75,0.45},`d={0.88,0.58,0.23},
`w={0.49,0.7,0.88}}
`"`# make()
`"f=`/`T("`-List")
`4f,"SetFrameStrata`[HIGH")
`4f`?",`F)
`4f`?Wheel",`F)
f`XWIDTH,ROWS*TALL+74)
f:SetScale(`(`Z)
`>OnMouseWheel",`#(_,delta)`1safe(`/act,"scroll",-3*delta)`$)
`>OnHide",`#()`/`R=`t `$)
f`]=`/`Is(f)
f`]`310,-10)
f`]:SetWidth(WIDTH-20)
f.rows={}
f`Ak=1,ROWS do
`"y= -38-(k-1)*TALL
`"r=`/`a(f,"")
r`336,y)
r`XWIDTH-46,TALL-2)
r.text:SetWidth(WIDTH-56)
`4r.text,"SetJustifyH`[LEFT")
`"c,mark=`/`a(f`6"tick")
c`310,y-4)
c`X22,22)
r.check,r.mark,f.rows[k]=c,mark,r
`$
`"x=10
f`A_,b`2{{"Up`[scroll",-ROWS,48},{"Down`[scroll",ROWS,52},{"Where I am`0`E",94},{"Menu`0menu",56},
{"Close`[`Y"`660}})do
`"e=`/`a(f,b[1],b[2]`6b[3])
e`Xb[4],24)
e`zBOTTOMLEFT",x,8)
x=x+b[4]+5
`$
`:`n`M)=`i`&`M[#`M+1]="`-List"`$
`/`l=f
`'f
`$
`"`# anchor(f)
f:ClearAllPoints()
`"right,wide=`4`/frame,"GetRight"),`4UIParent,"GetWidth")
`:`nright)=="number"`B `nwide)=="number"`B wide/`(`Z-right<WIDTH+10`q
f`zTOPRIGHT",`/frame,"TOPLEFT",-6,0)
else
f`3`/frame,"TOPRIGHT",6,0)
`$
`$
`# M.`o(name)
`"f,L=`/`l `Amake(),`*
`"`E=(name `A`/`R)=="`E"
`:name`q
`/`R,`)=name,0
`:`E`%L`q
`"_,`S=L.at()
`)=(`S `A1)-4
`$
anchor(f)
f:Show()
`4f,"Raise")
`$
name=`/`R
`"`l=`G`E`%`os[name]()`A`t
`"n=`l `B#`l `AL`%L.count()`A0
`)=math.max(0,math.min(`),n-ROWS))
`"to=math.min(ROWS,n-`))
`"got=`E`%to>0`%L.rows(`)+1,`)+to,{})
`:got`%`Ggot[to*3-2]`&to=0 `$
f`]:SetText((`E`%P.r`Ke()`B P.r`Ke()`] `ATITLES[name])
..(n>ROWS `B("  %d-%d of %d"):format(`)+1,`)+to,n)or""))
f`Ak=1,ROWS do
`"r,`c=f.rows[k],COLOURS.can
`"c=r.check
r.`I`\,c.arg=`t`6`t,`t;
(k<=to`%r.Show `Ar.Hide)(r);
(k<=to`%`E`%c.Show `Ac.Hide)(c)
`:k<=to`%`E`q
`"t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`"`I=st=="`w"`B"`9 `Hx `ASTATES[st]
`"m=st=="blocked"`B P.inner.meta(x)
`:m`%m[3]`&`I="needs `Hm[3]`$
`et[T.TEXT],72-#`I).."  |cffc4b496`H`I .."|r")
r.`I`\="go",t,t
c.arg=t
r.mark:SetTexture("Interface\\AddOns\\`-\\media\\"..(st=="`j"`B"here`sbox"))
`c=COLOURS[st]`A`c
else`:k<=to`q
`"it=`l[`)+k]
`eit[1],76))
r.`I`\=it[2],it[3],it[4]
`$
`4r.text,"SetTextColor",`c[1],`c[2],`c[3])
`$
`$
`# M.menu(owner)
`:`nMenuUtil)~`i`A`n`Q)~="`#"`&`'`/act("`o`[menu")`$
`"lines,act=`os.menu(),`/clicked
`Q(owner `AUIParent,`#(_,root)
`4root,"CreateTitle`[`-")
f`A_,it`2lines)do
`"what={`I=it[2],arg=it[3]}
`4root,"CreateButton",it[1],`#()act(what)`$)
`$
`$)
`$
`# M.hint(t)
`:`nt)=`i`&`'`/plain(t[T.TEXT]).."\nClick: go there. The box: tick `Auntick it by h`B."`$
`"L=`1`<
`"t=L`%`/`S`%L.current()
`{"`-"..(t `B"\n`H`/plain(L.name(t))or"").."\nLeft click: show `Ahide`+`;\nRight click: menu\nDrag: move this `a"
`$
`"`|={}
`"`# `u(L)`'L`%P.`u`%P.r`Ke()`$
`"`# `R()
`:`G`/`S `&`/show(`F)`$
`$
`"`# `Y()
`:`/`l `&`/`l:Hide()`$
`$
`!toggle()`/show(`G`/`S)`$
`!hide()`/show(`k)`$
`!`o`W
`R()
M.`o`W
`$
`|.`Y=`Y
`!scroll(by)`)=`)+by `$
`!menu()M.menu(`/mini)`$
`!`j()
`"L=`*
`:not(`7tick())`&`/`@`Ono task to tick.")`$
`$
`!skip()
`"L=`*
`:`7skip()`&`'`$
`"held=L`%select(2,L.current())
`/`@held `B"This one`y`j. Close`+`T `Awalk on."or`Onothing to skip.")
`$
`!undo()
`"L=`*
`/told=`t
`:not(`7undo())`&`/`@`Onothing to take back.")`$
`$
`!stop()
`"L=`*
`:L `&L.stop()`$
`$
`!go`W
`"L=`*
`:not(`7go`W)`&`/`@"That one`y`j al`u.")`$
`$
`!tick`W
`"L=`*
`:arg`%`u(L)`&L.tick(arg,P.status`W~="`j")`$
`$
`!next()
`R()
`(`.=`F
`:`1`< `&`1`<.start()`$
`:`u(`1`<)`&`1`<.nearest()`$
`:`1`J `&`1`J.show()`$
`Y()
`$
`!here()
`"L=`*
`R()
`/`@`7talk()`B"It`ywritten in`+`T."or`V.")
`$
`!yes()`8accept")`$
`!no()`8decline")`$
`!suggest()
`R()
`:`r.off `&`'`$
`"s=`8check",`F)
`:`Gs `&`'`/`@"You are where you should be.")`$
`r.seen=`F
`8fill",s)
`Y()
`$
`!`;(id)
`:`8choose",id)`&`Y()else `/`@"This character can`Gfollow that `;.")`$
`$
`!comm`B(line)
`1runComm`B(line)
`Y()
`$
`!`D()`1runComm`B("`D "..(`1char.`D `B"off`son"))`$
`!measure()`1runComm`B("perf "..(`1Perf`%`1Perf.on `B"off`son"))`$
`!known()`1`b.known=`F `$
`!reload()
`:ReloadUI `&ReloadUI()`$
`$
`!noreload()`1Loader.reloadFor=`t `$
`!ranks()`(ranks=`(ranks==`k `$
`!notrain()`1char.trained.hid=`r.`9()`$
`!`.()
`(`.=`G`(`.
`:`1`J `&`1`J.show()`$
`$
`!move`.()
`R()
`"A=`1`J
`:A `&A.show()`$
`"f=A`%`(`.`%A`~
`:`Gf `&`'`/`@`Ono `. on`+screen now.")`$
`/`.Free=`G`/`.Free
`4f,"SetMovable",`F)
`4f,"SetClampedToScreen",`F)
`4f,"SetDontSavePosition",`F)
`4f`?",`/`.Free)
`4f,"RegisterForDrag`[LeftButton")
`>OnDragStart",`#(self)`4self,"StartMoving")`$)
`>OnDragStop",`#(self)
`4self,"StopMovingOrSizing")
`/save(self,"`.")
`$)
`$
`!lock()
`(lock=`(lock~=`F
`/`^
`$
`!`Z()
`"was,at=num(`(`Z,0.8,1.4,1),`1`b.at
`"to=`mwas*10+1.5)/10
`:to>1.4 `&to=0.8 `$
`(`Z=to
`:`nat)=`i`B num(at[3],0,0)`B num(at[4],0,0)`&at[3],at[4]=at[3]*was/to,at[4]*was/to `$
`/`^
`$
`!`N()
`"to=`mnum(`(`N,0,1,0)*10+0.5)+2
`(`N=to>10`%0 `Ato/10
`/`^
`$
`!fade()
`(fade=`(fade~=`F
`/`^
`$
`!marks()`(marks=`(marks==`k `$
`!mark()
`:`1`v `&`1`v.mute()`$
`$
`!plates(on)
`(platesAsked=`F
`:`G`1`v `&`'`$
`1`v.turn(on)
`:on`%`r.combat()`&`/`@"The`f come when`+fight`yover.")`$
`$
`!`=()
`(`=.hide=`(`=.hide~=`F
`/place()
`$
`!reset()
`"s,db=`1`b,`1db
s.at,s.w,s.h,s.`.=`t`6`t,`t
`x`Z,`x`N,`x`=.angle,`x`=.hide,`/`.Free=1`6200,`k,`t
`R()
`/`^
`/place()
`:`1`J`%`1`J`~`q
`1`J.anchor("TOP",0,-120)
`4`1`J`~`?",`k)
`$
`$
`# M.act(`I,arg)
`:`I=="bars"then
`1Trainer.`|`W
else`:`|[`I]then
`|[`I]`W
else
`{
`$
`/refresh()
`:`/`R`%`I~="`o"`&M.`o()`$
`$
]==]
