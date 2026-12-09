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
if 
.label
true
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
false
opacity
show(
"or"
 fight is over."
NS.
,"EnableMouse",
does
`
`"NS=ForeverGuideNS
`7`TpanelText`&loadstring`&`J`Tcompiling `#`*`$
`"UI,P,State,T=`TUI,`TProgress,`TState,`TRoute.T
`"call,num=`-call,`-num
`"`) onOff(v)`*v`@on`Roff"`$
`"`) planner()
`*`4
`$
`"M={}
`TUIPanel.UI=M
`"`) control(f,`6)
`"ok,c=p`1CreateFrame,`6`@CheckButton`RButton",nil,f,`6`@UICheckButtonTemplate`RUIPanelButtonTemplate")
`0 ok or `Jc`<n
c=`-button(f,"")
`==`9
`$
c:SetSize(`6`&`J`=`&26 or 300,`6`&`J`=`&26 or 24)
`7`6`&`J`=`<n
c`8=`-words(f)
c`8:SetPoint("LEFT",c,"RIGHT",4,0)
c`8:SetWidth(420)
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
`7`I `#`1`N,"SetFontObject",`I)`$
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
`"kind,other=`L`@check`Rpush",`L`@push`Rcheck"
`"c=slot[kind]or control(f,kind=="check")
slot[kind]=c
`7`:then
`::Hide()
`7`:`8 `#`:`8:Hide()`$
`$
c.word,c.arg,c.tip=it[2],it[3],it[4]
c:ClearAllPoints()
c`.,y)
`"text=it[1]..(type(it[5])=="string"and": ".. it[5]or `=`&`L`@: ".. onOff(it[5])or"")
`7c`8`<n
`1c,"SetChecked",it[5])
c`8:`?(text)
c`8:Show()
else`7`=`<n
c.text:`?(text)
else
`1c,"`?",text)
`$
c:Show()
y=y-30
`$
`$
`) M.menu()`*`-act("page","menu")`$
`"`V={}
`"`) `M(L)`*L`&P.`M`&P.route()`$
`"`) `D
`0 `-shown `#`-`Q`9)`$
`$
`"`) `G
`7`-list `#`-list:Hide()`$
`$
`!toggle()`-`Q`J`-shown)`$
`!hide()`-`Q`O)`$
`!fold()`-fold()`$
`!`H()`V.page("`H")`$
`!entry`B
`"`'
`7arg`&IsShiftKeyDown`&IsShiftKeyDown()and `M(L)`#L.`L(arg,`9)`$
`$
`!page`B
`D
`-page`B
`$
`V.close=close
`!scroll(by)`-offset=`-offset+by `$
`!menu()M.menu()`$
`!done()
`"`'
`0(`,`L())`#`(`Ano task to `L.")`$
`$
`!skip()
`"`'
`7`,skip()`#`*`$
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
`7L `#L.stop()`$
`$
`!go`B
`"`'
`0(`,go`B)`#`("That one is done al`M.")`$
`$
`!`L`B
`"`'
`7arg`&`M(L)`#L.`L(arg,P.status`B~="done")`$
`$
`!next()
`D
`%`3=`9
`7`4 `#`4.start()`$
`7`M(`4)`#`4.nearest()`$
`7`+ `#`+.`Q)`$
`G
`$
`!here()
`"`'
`D
`(`,talk()and"It is written in`< window.`RTalk to somebody first.")
`$
`!yes()`2ask("accept")`$
`!no()`2ask("decline")`$
`!suggest()
`D
`7`2off `#`*`$
`"s=`2ask("check",`9)
`0 s `#`*`("You are where you should be.")`$
`2seen=`9
`2ask("fill",s)
`G
`$
`!guide(id)
`7`2ask("choose",id)`#`Gelse `("This character can`Jfollow that guide.")`$
`$
`!command(line)
`Cline)
`G
`$
`!dungeons()`C"dungeons "..(`Tchar.dungeons`@off`Ron"))`$
`!measure()`C"perf "..(`TPerf`&`TPerf.on`@off`Ron"))`$
`!known()`;.known=`9 `$
`!reload()
`7ReloadUI `#ReloadUI()`$
`$
`!noreload()`TLoader.reloadFor=nil `$
`!ranks()`%ranks=`%ranks==`O `$
`!notrain()`Tchar.trained.hid=`2level()`$
`!`3()
`%`3=`J`%`3
`7`+ `#`+.`Q)`$
`$
`!move`3()
`D
`"A=`+
`7A `#A.`Q)`$
`"f=A`&`%`3`&A.frame
`0 f `#`*`(`Ano `3 on`< screen now.")`$
`-`3Free=`J`-`3Free
`1f,"SetMovable",`9)
`1f,"SetClampedToScreen",`9)
`1f,"SetDontSavePosition",`9)
`1f`U`-`3Free)
`1f,"RegisterForDrag","LeftButton")
f`/OnDragStart",`)(self)`1self,"StartMoving")`$)
f`/OnDragStop",`)(self)
`1self,"StopMovingOrSizing")
`-save(self,"`3")
`$)
`$
`!lock()
`%lock=`%lock~=`9
`-`F
`$
`!scale()
`"was,at=num(`%scale,0.8,1.4,1),`;.at
`"to=math.floor(was*10+1.5)/10
`7to>1.4 `#to=0.8 `$
`%scale=to
`7type(at)=="table"and num(at[3],0,0)and num(at[4],0,0)`#at[3],at[4]=at[3]*was/to,at[4]*was/to `$
`-`F
`$
`!`P()
`"to=math.floor(num(`%`P,0,1,0)*10+0.5)+2
`%`P=to>10`&0 or to/10
`-`F
`$
`!fade()
`%fade=`%fade~=`9
`-`F
`$
`!marks()`%marks=`%marks==`O `$
`!tips()`%tips=`%tips==`O `$
`!mark()
`7`5 `#`5.mute()`$
`$
`!plates(on)
`%platesAsked=`9
`0 `5 `#`*`$
`5.turn(on)
`7on`&`2combat()`#`(`E`<`S)`$
`$
`!enemyplates(on)
`%enemyPlatesAsked=`9
`0 `5 `#`*`$
`5.turn(on,"enemies")
`7on`&`2combat()`#`(`E`<`S)`$
`$
`!`>()
`%`>.hide=`%`>.hide~=`9
`-place()
`$
`!reset()
`"s,db=`;,`Tdb
s.at,s.w,s.h,s.`3=nil,nil,nil,nil
db.scale,db.`P,db.`>.angle,db.`>.hide,`-`3Free=1,nil,200,`O,nil
`D
`-`F
`-place()
`7`+`&`+.frame`<n
`+.anchor("TOP",0,-120)
`1`+.frame`U`O)
`$
`$
`) M.act(word,arg)
`7word=="bars"then
`TTrainer.`V`B
else`7`V[word]then
`V[word]`B
else
return
`$
`-refresh()
`7`-open`&word~="page"`#`-page()`$
`7`-canvas`&`1`-canvas,"IsVisible")`#M.`H()`$
`$
]==]
