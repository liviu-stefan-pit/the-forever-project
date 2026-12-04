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
if not
UI.
:SetPoint("TOPLEFT",16
:SetScript("
NS.Planner
call(
State.
arrow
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
NS.
"or"
 fight is over."
,"EnableMouse",
does
`
`"NS=ForeverGuideNS
`8`QpanelText`&loadstring`&`J`Qcompiling `#`*`$
`"UI,P,State,T=`QUI,`QProgress,`QState,`QRoute.T
`"call,num=`.call,`.num
`"`) onOff(v)`*v`@on`Roff"`$
`"`) planner()
`- `1 `#`QLoader.part("Planner")`$
`*`1
`$
`"M={}
`QUIPanel.UI=M
`"`) control(f,`6)
`"ok,c=p`2CreateFrame,`6`@CheckButton`RButton",nil,f,`6`@UICheckButtonTemplate`RUIPanelButtonTemplate")
`- ok or `Jc`<n
c=`.button(f,"")
`==`7
`$
c:SetSize(`6`&`J`=`&26 or 300,`6`&`J`=`&26 or 24)
`8`6`&`J`=`<n
c`9=`.words(f)
c`9:SetPoint("LEFT",c,"RIGHT",4,0)
c`9:SetWidth(420)
`$
c`0OnClick",`.clicked)
c`0OnEnter",`.enter)
c`0OnLeave",`.leave)
`*c
`$
`) M.`H()
`"f=`.canvas
`- f `#`*`$
`- f.rows`<n
f.rows={}
`N=`.words(f)
`8`I `#`2`N,"SetFontObject",`I)`$
`N`/,-16)
`N:`?("ForeverGuide")
`K=`.words(f)
`K`/,-44)
`K:SetWidth(520)
`2`K,"`?Color",0.7,0.7,0.7)
`K:`?("Skip`&List are on`< guide itself. A right click on its header, or on`< `> button, has`< rest.")
`$
`"y= -76
for k,it in ipairs(`.lines("`H"))do
`"slot=f.rows[k]or{}
f.rows[k]=slot
`"`L=type(it[5])=="boolean"
`"kind,other=`L`@check`Rpush",`L`@push`Rcheck"
`"c=slot[kind]or control(f,kind=="check")
slot[kind]=c
`8`:then
`::Hide()
`8`:`9 `#`:`9:Hide()`$
`$
c.word,c.arg,c.tip=it[2],it[3],it[4]
c:ClearAllPoints()
c`/,y)
`"text=it[1]..(type(it[5])=="string"and": ".. it[5]or `=`&`L`@: ".. onOff(it[5])or"")
`8c`9`<n
`2c,"SetChecked",it[5])
c`9:`?(text)
c`9:Show()
else`8`=`<n
c.text:`?(text)
else
`2c,"`?",text)
`$
c:Show()
y=y-30
`$
`$
`) M.menu()`*`.act("page","menu")`$
`"`U={}
`"`) `M(L)`*L`&P.`M`&P.route()`$
`"`) `D
`- `.shown `#`.`P`7)`$
`$
`"`) `G
`8`.list `#`.list:Hide()`$
`$
`!toggle()`.`P`J`.shown)`$
`!hide()`.`Pfalse)`$
`!fold()`.fold()`$
`!`H()`U.page("`H")`$
`!entry`B
`"`'
`8arg`&IsShiftKeyDown`&IsShiftKeyDown()and `M(L)`#L.`L(arg,`7)`$
`$
`!page`B
`D
`.page`B
`$
`U.close=close
`!scroll(by)`.offset=`.offset+by `$
`!menu()M.menu()`$
`!done()
`"`'
`-(`,`L())`#`(`Ano task to `L.")`$
`$
`!skip()
`"`'
`8`,skip()`#`*`$
`"held=L`&select(2,L.current())
`(held`@This one is done. Close`< window or walk on."or`Anothing to skip.")
`$
`!undo()
`"`'
`.told=nil
`-(`,undo())`#`(`Anothing to take back.")`$
`$
`!stop()
`"`'
`8L `#L.stop()`$
`$
`!go`B
`"`'
`-(`,go`B)`#`("That one is done al`M.")`$
`$
`!`L`B
`"`'
`8arg`&`M(L)`#L.`L(arg,P.status`B~="done")`$
`$
`!next()
`D
`%`4=`7
`8`1 `#`1.start()`$
`8`M(`1)`#`1.nearest()`$
`8`+ `#`+.`P)`$
`G
`$
`!here()
`"`'
`D
`(`,talk()and"It is written in`< window.`RTalk to somebody first.")
`$
`!yes()`3ask("accept")`$
`!no()`3ask("decline")`$
`!suggest()
`D
`8`3off `#`*`$
`"s=`3ask("check",`7)
`- s `#`*`("You are where you should be.")`$
`3seen=`7
`3ask("fill",s)
`G
`$
`!guide(id)
`8`3ask("choose",id)`#`Gelse `("This character can`Jfollow that guide.")`$
`$
`!command(line)
`Cline)
`G
`$
`!dungeons()`C"dungeons "..(`Qchar.dungeons`@off`Ron"))`$
`!measure()`C"perf "..(`QPerf`&`QPerf.on`@off`Ron"))`$
`!known()`;.known=`7 `$
`!reload()
`8ReloadUI `#ReloadUI()`$
`$
`!noreload()`QLoader.reloadFor=nil `$
`!ranks()`%ranks=`%ranks==false `$
`!notrain()`Qchar.trained.hid=`3level()`$
`!`4()
`%`4=`J`%`4
`8`+ `#`+.`P)`$
`$
`!move`4()
`D
`"A=`+
`8A `#A.`P)`$
`"f=A`&`%`4`&A.frame
`- f `#`*`(`Ano `4 on`< screen now.")`$
`.`4Free=`J`.`4Free
`2f,"SetMovable",`7)
`2f,"SetClampedToScreen",`7)
`2f,"SetDontSavePosition",`7)
`2f`T`.`4Free)
`2f,"RegisterForDrag","LeftButton")
f`0OnDragStart",`)(self)`2self,"StartMoving")`$)
f`0OnDragStop",`)(self)
`2self,"StopMovingOrSizing")
`.save(self,"`4")
`$)
`$
`!lock()
`%lock=`%lock~=`7
`.`F
`$
`!scale()
`"was,at=num(`%scale,0.8,1.4,1),`;.at
`"to=math.floor(was*10+1.5)/10
`8to>1.4 `#to=0.8 `$
`%scale=to
`8type(at)=="table"and num(at[3],0,0)and num(at[4],0,0)`#at[3],at[4]=at[3]*was/to,at[4]*was/to `$
`.`F
`$
`!`O()
`"to=math.floor(num(`%`O,0,1,0)*10+0.5)+2
`%`O=to>10`&0 or to/10
`.`F
`$
`!fade()
`%fade=`%fade~=`7
`.`F
`$
`!marks()`%marks=`%marks==false `$
`!tips()`%tips=`%tips~=`7 `$
`!mark()
`8`5 `#`5.mute()`$
`$
`!plates(on)
`%platesAsked=`7
`- `5 `#`*`$
`5.turn(on)
`8on`&`3combat()`#`(`E`<`S)`$
`$
`!enemyplates(on)
`%enemyPlatesAsked=`7
`- `5 `#`*`$
`5.turn(on,"enemies")
`8on`&`3combat()`#`(`E`<`S)`$
`$
`!`>()
`%`>.hide=`%`>.hide~=`7
`.place()
`$
`!reset()
`"s,db=`;,`Qdb
s.at,s.w,s.h,s.`4=nil,nil,nil,nil
db.scale,db.`O,db.`>.angle,db.`>.hide,`.`4Free=1,nil,200,false,nil
`D
`.`F
`.place()
`8`+`&`+.frame`<n
`+.anchor("TOP",0,-120)
`2`+.frame`Tfalse)
`$
`$
`) M.act(word,arg)
`8word=="bars"then
`QTrainer.`U`B
else`8`U[word]then
`U[word]`B
else
return
`$
`.refresh()
`8`.open`&word~="page"`#`.page()`$
`8`.canvas`&`2`.canvas,"IsVisible")`#M.`H()`$
`$
]==]
