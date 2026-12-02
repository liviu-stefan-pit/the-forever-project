-- Generated from Panel.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.panelText = [==[
function does.
local 
then 
end
NS.db.
 and 
L=planner()
function
UI.toast(
return 
NS.Arrow
ready(L)and L.
UI.
:SetPoint("TOPLEFT",16
:SetScript("
NS.Planner
if not
call(
State.ask("
arrow
tickable
if 
.label
true
slot[other]
NS.char.tracker
c.plain
minimap
SetText
 and"
"There is 
(arg)
NS.runCommand(
open()
 the
apply()
close()
options
NS.
GameFontNormalLarge
not 
f.note
tick
State
ready
f.title
opacity
show(
"or"
,"EnableMouse",
IsShiftKeyDown
dungeons
f.rows
false
it[5]
to=math.floor(
words(f)
does
check"
`
`"NS=ForeverGuideNS
`6`GpanelText`&loadstring`&`I`Gcompiling `#`*`$
`"UI,P,`L,T=`GUI,`GProgress,`G`L,`GRoute.T
`"call,num=`-call,`-num
`"`( onOff(v)`*v`>on`Qoff"`$
`"`( planner()
`1 `0 `#`GLoader.part("Planner")`$
`*`0
`$
`"M={}
`GUIPanel.UI=M
`"`( control(f,`5)
`"ok,c=p`2CreateFrame,`5`>CheckButton`QButton",nil,f,`5`>UICheckButtonTemplate`QUIPanelButtonTemplate")
`1 ok or `Ic`Cn
c=`-button(f,"")
`;=`8
`$
c:SetSize(`5`&`I`;`&26 or 300,`5`&`I`;`&26 or 24)
`6`5`&`I`;`Cn
c`7=`-`Y
c`7:SetPoint("LEFT",c,"RIGHT",4,0)
c`7:SetWidth(420)
`$
c`/OnClick",`-clicked)
c`/OnEnter",`-enter)
c`/OnLeave",`-leave)
`*c
`$
`( M.`F()
`"f=`-canvas
`1 f `#`*`$
`1 `U`Cn
`U={}
`N=`-`Y
`6`H `#`2`N,"SetFontObject",`H)`$
`N`.,-16)
`N:`=("ForeverGuide")
`J=`-`Y
`J`.,-44)
`J:SetWidth(520)
`2`J,"`=Color",0.7,0.7,0.7)
`J:`=("Skip`&List are on`C guide itself. A right click on its header, or on`C `< button, has`C rest.")
`$
`"y= -76
for k,it in ipairs(`-lines("`F"))do
`"slot=`U[k]or{}
`U[k]=slot
`"`K=type(`W)=="boolean"
`"kind,other=`K`>check`Qpush",`K`>push`Q`[
`"c=slot[kind]or control(f,kind=="`[)
slot[kind]=c
`6`9then
`9:Hide()
`6`9`7 `#`9`7:Hide()`$
`$
c.word,c.arg,c.tip=it[2],it[3],it[4]
c:ClearAllPoints()
c`.,y)
`"text=it[1]..(type(`W)=="string"and": ".. `Wor `;`&`K`>: ".. onOff(`W)or"")
`6c`7`Cn
`2c,"SetChecked",`W)
c`7:`=(text)
c`7:Show()
else`6`;`Cn
c.text:`=(text)
else
`2c,"`=",text)
`$
c:Show()
y=y-30
`$
`$
`( M.menu()`*`-act("page","menu")`$
`"`Z={}
`"`( `M(L)`*L`&P.`M`&P.route()`$
`"`( `B
`1 `-shown `#`-`P`8)`$
`$
`"`( `E
`6`-list `#`-list:Hide()`$
`$
`!toggle()`-`P`I`-shown)`$
`!hide()`-`P`V)`$
`!fold()`-fold()`$
`!`F()`Z.page("`F")`$
`!entry`@
`"`'
`6arg`&`S`&`S()and `M(L)`#L.`K(arg,`8)`$
`$
`!page`@
`B
`-page`@
`$
`Z.close=close
`!scroll(by)`-offset=`-offset+by `$
`!menu()M.menu()`$
`!done()
`"`'
`1(`,`K())`#`)`?no task to `K.")`$
`$
`!skip()
`"`'
`6`,skip()`#`*`$
`"held=L`&select(2,L.current())
`)held`>This one is done. Close`C window or walk on."or`?nothing to skip.")
`$
`!undo()
`"`'
`-told=nil
`1(`,undo())`#`)`?nothing to take back.")`$
`$
`!stop()
`"`'
`6L `#L.stop()`$
`$
`!go`@
`"`'
`1(`,go`@)`#`)"That one is done al`M.")`$
`$
`!`K`@
`"`'
`6arg`&`M(L)`#L.`K(arg,P.status`@~="done")`$
`$
`!next()
`B
`%`4=`8
`6`0 `#`0.start()`$
`6`M(`0)`#`0.nearest()`$
`6`+ `#`+.`P)`$
`E
`$
`!here()
`"`'
`B
`)`,talk()and"It is written in`C window.`QTalk to somebody first.")
`$
`!yes()`3accept")`$
`!no()`3decline")`$
`!suggest()
`B
`6`L.off `#`*`$
`"s=`3`[,`8)
`1 s `#`*`)"You are where you should be.")`$
`L.seen=`8
`3fill",s)
`E
`$
`!guide(id)
`6`3choose",id)`#`Eelse `)"This character can`Ifollow that guide.")`$
`$
`!command(line)
`Aline)
`E
`$
`!`T()`A"`T "..(`Gchar.`T`>off`Qon"))`$
`!measure()`A"perf "..(`GPerf`&`GPerf.on`>off`Qon"))`$
`!known()`:.known=`8 `$
`!reload()
`6ReloadUI `#ReloadUI()`$
`$
`!noreload()`GLoader.reloadFor=nil `$
`!ranks()`%ranks=`%ranks==`V `$
`!notrain()`Gchar.trained.hid=`L.level()`$
`!`4()
`%`4=`I`%`4
`6`+ `#`+.`P)`$
`$
`!move`4()
`B
`"A=`+
`6A `#A.`P)`$
`"f=A`&`%`4`&A.frame
`1 f `#`*`)`?no `4 on`C screen now.")`$
`-`4Free=`I`-`4Free
`2f,"SetMovable",`8)
`2f,"SetClampedToScreen",`8)
`2f,"SetDontSavePosition",`8)
`2f`R`-`4Free)
`2f,"RegisterForDrag","LeftButton")
f`/OnDragStart",`((self)`2self,"StartMoving")`$)
f`/OnDragStop",`((self)
`2self,"StopMovingOrSizing")
`-save(self,"`4")
`$)
`$
`!lock()
`%lock=`%lock~=`8
`-`D
`$
`!scale()
`"was,at=num(`%scale,0.8,1.4,1),`:.at
`"`Xwas*10+1.5)/10
`6to>1.4 `#to=0.8 `$
`%scale=to
`6type(at)=="table"and num(at[3],0,0)and num(at[4],0,0)`#at[3],at[4]=at[3]*was/to,at[4]*was/to `$
`-`D
`$
`!`O()
`"`Xnum(`%`O,0,1,0)*10+0.5)+2
`%`O=to>10`&0 or to/10
`-`D
`$
`!fade()
`%fade=`%fade~=`8
`-`D
`$
`!marks()`%marks=`%marks==`V `$
`!tips()`%tips=`%tips~=`8 `$
`!mark()
`6`GMarks `#`GMarks.mute()`$
`$
`!plates(on)
`%platesAsked=`8
`1 `GMarks `#`*`$
`GMarks.turn(on)
`6on`&`L.combat()`#`)"The nameplates come when`C fight is over.")`$
`$
`!`<()
`%`<.hide=`%`<.hide~=`8
`-place()
`$
`!reset()
`"s,db=`:,`Gdb
s.at,s.w,s.h,s.`4=nil,nil,nil,nil
db.scale,db.`O,db.`<.angle,db.`<.hide,`-`4Free=1,nil,200,`V,nil
`B
`-`D
`-place()
`6`+`&`+.frame`Cn
`+.anchor("TOP",0,-120)
`2`+.frame`R`V)
`$
`$
`( M.act(word,arg)
`6word=="bars"then
`GTrainer.`Z`@
else`6`Z[word]then
`Z[word]`@
else
return
`$
`-refresh()
`6`-open`&word~="page"`#`-page()`$
`6`-canvas`&`2`-canvas,"IsVisible")`#M.`F()`$
`$
]==]
