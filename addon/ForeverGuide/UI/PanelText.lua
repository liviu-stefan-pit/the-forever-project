-- Generated from Panel.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.panelText = [==[
function does.
local 
then 
end
NS.db.
 and 
L=planner()
UI.toast(
function
return 
NS.Arrow
ready(L)and L.
UI.
:SetPoint("TOPLEFT",16
:SetScript("
if not
call(
State.
arrow
NS.Planner
NS.Marks
tickable
true
if 
.label
slot[other]
NS.char.tracker
 the
c.plain
minimap
SetText
 and"
"There is 
(arg)
NS.runCommand(
open()
"The nameplates come when
apply()
close()
options
GameFontNormalLarge
not 
f.note
tick
ready
f.title
opacity
show(
"or"
 fight is over."
NS.
,"EnableMouse",
does
`
`"NS=ForeverGuideNS
`8`SpanelText`&loadstring`&`J`Scompiling `#`*`$
`"UI,P,State,T=`SUI,`SProgress,`SState,`SRoute.T
`"call,num=`-call,`-num
`"`) onOff(v)`*v`@on`Qoff"`$
`"`) planner()
`*`4
`$
`"M={}
`SUIPanel.UI=M
`"`) control(f,`6)
`"ok,c=p`1CreateFrame,`6`@CheckButton`QButton",nil,f,`6`@UICheckButtonTemplate`QUIPanelButtonTemplate")
`0 ok or `Jc`<n
c=`-button(f,"")
`==`7
`$
c:SetSize(`6`&`J`=`&26 or 300,`6`&`J`=`&26 or 24)
`8`6`&`J`=`<n
c`9=`-words(f)
c`9:SetPoint("LEFT",c,"RIGHT",4,0)
c`9:SetWidth(420)
`$
c`/OnClick",`-clicked)
c`/OnEnter",`-enter)
c`/OnLeave",`-leave)
`*c
`$
`) M.`H()
`"f=`-canvas
`0 f `#`*`$
`0 f.rows`<n
f.rows={}
`N=`-words(f)
`8`I `#`1`N,"SetFontObject",`I)`$
`N`.,-16)
`N:`?("ForeverGuide")
`K=`-words(f)
`K`.,-44)
`K:SetWidth(520)
`1`K,"`?Color",0.7,0.7,0.7)
`K:`?("Skip`&List are on`< guide itself. A right click on its header, or on`< `> button, has`< rest.")
`$
`"y= -76
for k,it in ipairs(`-lines("`H"))do
`"slot=f.rows[k]or{}
f.rows[k]=slot
`"`L=type(it[5])=="boolean"
`"kind,other=`L`@check`Qpush",`L`@push`Qcheck"
`"c=slot[kind]or control(f,kind=="check")
slot[kind]=c
`8`:then
`::Hide()
`8`:`9 `#`:`9:Hide()`$
`$
c.word,c.arg,c.tip=it[2],it[3],it[4]
c:ClearAllPoints()
c`.,y)
`"text=it[1]..(type(it[5])=="string"and": ".. it[5]or `=`&`L`@: ".. onOff(it[5])or"")
`8c`9`<n
`1c,"SetChecked",it[5])
c`9:`?(text)
c`9:Show()
else`8`=`<n
c.text:`?(text)
else
`1c,"`?",text)
`$
c:Show()
y=y-30
`$
`$
`) M.menu()`*`-act("page","menu")`$
`"`U={}
`"`) `M(L)`*L`&P.`M`&P.route()`$
`"`) `D
`0 `-shown `#`-`P`7)`$
`$
`"`) `G
`8`-list `#`-list:Hide()`$
`$
`!toggle()`-`P`J`-shown)`$
`!hide()`-`Pfalse)`$
`!fold()`-fold()`$
`!`H()`U.page("`H")`$
`!entry`B
`"`'
`8arg`&IsShiftKeyDown`&IsShiftKeyDown()and `M(L)`#L.`L(arg,`7)`$
`$
`!page`B
`D
`-page`B
`$
`U.close=close
`!scroll(by)`-offset=`-offset+by `$
`!menu()M.menu()`$
`!done()
`"`'
`0(`,`L())`#`(`Ano task to `L.")`$
`$
`!skip()
`"`'
`8`,skip()`#`*`$
`"held=L`&select(2,L.current())
`(held`@This one is done. Close`< window or walk on."or`Anothing to skip.")
`$
`!undo()
`"`'
`-told=nil
`0(`,undo())`#`(`Anothing to take back.")`$
`$
`!stop()
`"`'
`8L `#L.stop()`$
`$
`!go`B
`"`'
`0(`,go`B)`#`("That one is done al`M.")`$
`$
`!`L`B
`"`'
`8arg`&`M(L)`#L.`L(arg,P.status`B~="done")`$
`$
`!next()
`D
`%`3=`7
`8`4 `#`4.start()`$
`8`M(`4)`#`4.nearest()`$
`8`+ `#`+.`P)`$
`G
`$
`!here()
`"`'
`D
`(`,talk()and"It is written in`< window.`QTalk to somebody first.")
`$
`!yes()`2ask("accept")`$
`!no()`2ask("decline")`$
`!suggest()
`D
`8`2off `#`*`$
`"s=`2ask("check",`7)
`0 s `#`*`("You are where you should be.")`$
`2seen=`7
`2ask("fill",s)
`G
`$
`!guide(id)
`8`2ask("choose",id)`#`Gelse `("This character can`Jfollow that guide.")`$
`$
`!command(line)
`Cline)
`G
`$
`!dungeons()`C"dungeons "..(`Schar.dungeons`@off`Qon"))`$
`!measure()`C"perf "..(`SPerf`&`SPerf.on`@off`Qon"))`$
`!known()`;.known=`7 `$
`!reload()
`8ReloadUI `#ReloadUI()`$
`$
`!noreload()`SLoader.reloadFor=nil `$
`!ranks()`%ranks=`%ranks==false `$
`!notrain()`Schar.trained.hid=`2level()`$
`!`3()
`%`3=`J`%`3
`8`+ `#`+.`P)`$
`$
`!move`3()
`D
`"A=`+
`8A `#A.`P)`$
`"f=A`&`%`3`&A.frame
`0 f `#`*`(`Ano `3 on`< screen now.")`$
`-`3Free=`J`-`3Free
`1f,"SetMovable",`7)
`1f,"SetClampedToScreen",`7)
`1f,"SetDontSavePosition",`7)
`1f`T`-`3Free)
`1f,"RegisterForDrag","LeftButton")
f`/OnDragStart",`)(self)`1self,"StartMoving")`$)
f`/OnDragStop",`)(self)
`1self,"StopMovingOrSizing")
`-save(self,"`3")
`$)
`$
`!lock()
`%lock=`%lock~=`7
`-`F
`$
`!scale()
`"was,at=num(`%scale,0.8,1.4,1),`;.at
`"to=math.floor(was*10+1.5)/10
`8to>1.4 `#to=0.8 `$
`%scale=to
`8type(at)=="table"and num(at[3],0,0)and num(at[4],0,0)`#at[3],at[4]=at[3]*was/to,at[4]*was/to `$
`-`F
`$
`!`O()
`"to=math.floor(num(`%`O,0,1,0)*10+0.5)+2
`%`O=to>10`&0 or to/10
`-`F
`$
`!fade()
`%fade=`%fade~=`7
`-`F
`$
`!marks()`%marks=`%marks==false `$
`!tips()`%tips=`%tips~=`7 `$
`!mark()
`8`5 `#`5.mute()`$
`$
`!plates(on)
`%platesAsked=`7
`0 `5 `#`*`$
`5.turn(on)
`8on`&`2combat()`#`(`E`<`R)`$
`$
`!enemyplates(on)
`%enemyPlatesAsked=`7
`0 `5 `#`*`$
`5.turn(on,"enemies")
`8on`&`2combat()`#`(`E`<`R)`$
`$
`!`>()
`%`>.hide=`%`>.hide~=`7
`-place()
`$
`!reset()
`"s,db=`;,`Sdb
s.at,s.w,s.h,s.`3=nil,nil,nil,nil
db.scale,db.`O,db.`>.angle,db.`>.hide,`-`3Free=1,nil,200,false,nil
`D
`-`F
`-place()
`8`+`&`+.frame`<n
`+.anchor("TOP",0,-120)
`1`+.frame`Tfalse)
`$
`$
`) M.act(word,arg)
`8word=="bars"then
`STrainer.`U`B
else`8`U[word]then
`U[word]`B
else
return
`$
`-refresh()
`8`-open`&word~="page"`#`-page()`$
`8`-canvas`&`1`-canvas,"IsVisible")`#M.`H()`$
`$
]==]
