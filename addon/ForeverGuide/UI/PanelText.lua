-- Generated from Panel.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.panelText = [==[
function does.
local 
then 
NS.db.
end
L=planner()
 and 
function 
UI.toast(
return 
UI.apply()
ready(L)and L.
:SetPoint("TOPLEFT",16
if 
NS.Arrow
State.
NS.Planner
UI.
NS.Marks
tickable
.label
not 
=true
slot[other]
NS.char.tracker
c.plain
minimap
SetText
(arg)
 nameplates come when the
c:SetScript("
 and"
arrow
close()
open()
"There is nothing to
 the
GameFontNormalLarge
f.note
tick
ready
f.title
opacity
options
 fight is over."
NS.
"or"
==false 
IsShiftKeyDown
ask("
does
and
`
`"NS=ForeverGuideNS
`.`NpanelText`'loadstring`'`6`Ncompiling `#`*`%
`"UI,P,State,T=`NUI,`NProgress,`NState,`NRoute.T
`"call,num=`2call,`2num
`"`(onOff(v)`*v`@on`Ooff"`%
`"`(planner()
`*`1
`%
`"M={}
`NUIPanel.UI=M
`"`(control(f,`4)
`"ok,c=pcall(CreateFrame,`4`@CheckButton`OButton",nil,f,`4`@UICheckButtonTemplate`OUIPanelButtonTemplate")
`.`6ok or `6c`En
c=`2button(f,"")
`:`7
`%
c:SetSize(`4`'`6`:`'26 or 300,`4`'`6`:`'26 or 24)
`.`4`'`6`:`En
c`5=`2words(f)
c`5:SetPoint("LEFT",c,"RIGHT",4,0)
c`5:SetWidth(420)
`%
`?OnClick",`2clicked)
`?OnEnter",`2enter)
`?OnLeave",`2leave)
`*c
`%
`(M.`L()
`"f=`2canvas
`.`6f `#`*`%
`.`6f.rows`En
f.rows={}
`J=`2words(f)
`.`F `#call(`J,"SetFontObject",`F)`%
`J`-,-16)
`J:`<("ForeverGuide")
`G=`2words(f)
`G`-,-44)
`G:SetWidth(520)
call(`G,"`<Color",0.7,0.7,0.7)
`G:`<("Skip`'List are on`E guide itself. A right click on its header, or on`E `; button, has`E rest.")
`%
`"y= -76
for k,it in ipairs(`2lines("settings"))do
`"slot=f.rows[k]or{}
f.rows[k]=slot
`"`H=type(it[5])=="boolean"
`"kind,other=`H`@check`Opush",`H`@push`Ocheck"
`"c=slot[kind]or control(f,kind=="check")
slot[kind]=c
`.`8then
`8:Hide()
`.`8`5 `#`8`5:Hide()`%
`%
c.word,c.arg,c.tip=it[2],it[3],it[4]
c:ClearAllPoints()
c`-,y)
`"text=it[1]..(type(it[5])=="string"`T": ".. it[5]or `:`'`H`@: ".. onOff(it[5])or"")
`.c`5`En
call(c,"SetChecked",it[5])
c`5:`<(text)
c`5:Show()
else`.`:`En
c.text:`<(text)
else
call(c,"`<",text)
`%
c:Show()
y=y-30
`%
`%
`(M.menu()`*`2act("page","menu")`%
`"`S={}
`"`(`I(L)`*L`'P.`I`'P.route()`%
`"`(`C
`.`6`2shown `#`2show(true)`%
`%
`"`(`B
`.`2list `#`2list:Hide()`%
`%
`!toggle()`2show(`6`2shown)`%
`!hide()`2show(false)`%
`!fold()`2fold()`%
`!`L()`S.page("`L")`%
`!entry`=
`"`&
`.arg`'`Q`'`Q()`T `I(L)`#L.`H(arg,true)`%
`%
`!page`=
`C
`2page`=
`%
`S.close=close
`!scroll(by)`2offset=`2offset+by `%
`!menu()M.menu()`%
`!done()
`"`&
`.not(`,`H())`#`)"There is no task to `H.")`%
`%
`!skip()
`"`&
`.`,skip()`#`*`%
`"held=L`'select(2,L.current())
`)held`@This one is done. Close`E window or walk on."or`D skip.")
`%
`!undo()
`"`&
`2told=nil
`.not(`,undo())`#`)`D take back.")`%
`%
`!stop()
`"`&
`.L `#L.stop()`%
`%
`!go`=
`"`&
`.not(`,go`=)`#`)"That one is done al`I.")`%
`%
`!`H`=
`"`&
`.arg`'`I(L)`#L.`H(arg,P.status`=~="done")`%
`%
`!next()
`C
`$`A`7
`.`1 `#`1.start()`%
`.`I(`1)`#`1.nearest()`%
`.`/ `#`/.show()`%
`B
`%
`!here()
`"`&
`C
`)`,talk()`T"It is written in`E window.`OTalk to somebody first.")
`%
`!yes()`0`Raccept")`%
`!no()`0`Rdecline")`%
`!suggest()
`C
`.`0off `#`*`%
`"s=`0`Rcheck",true)
`.`6s `#`*`)"You are where you should be.")`%
`0seen`7
`0`Rfill",s)
`B
`%
`!guide(id)
`.`0`Rchoose",id)`#`Belse `)"This character can`6follow that guide.")`%
`%
`!comm`T(line)
`NrunComm`T(line)
`B
`%
`!dungeons()`NrunComm`T("dungeons "..(`Nchar.dungeons`@off`Oon"))`%
`!known()`9.known`7 `%
`!reload()
`.ReloadUI `#ReloadUI()`%
`%
`!noreload()`NLoader.reloadFor=nil `%
`!ranks()`$ranks=`$ranks`P`%
`!notrain()`Nchar.trained.hid=`0level()`%
`!`A()
`$`A=`6`$`A
`.`/ `#`/.show()`%
`+
`%
`!`Alock()
`$`ALock=`$`ALock~`7
`+
`%
`!lock()
`$lock=`$lock~`7
`+
`%
`!scale()
`"was,at=num(`$scale,0.8,1.4,1),`9.at
`"to=math.floor(was*10+1.5)/10
`.to>1.4 `#to=0.8 `%
`$scale=to
`.type(at)=="table"`T num(at[3],0,0)`T num(at[4],0,0)`#at[3],at[4]=at[3]*was/to,at[4]*was/to `%
`+
`%
`!`K()
`"to=math.floor(num(`$`K,0,1,0)*10+0.5)+2
`$`K=to>10`'0 or to/10
`+
`%
`!fade()
`$fade=`$fade~`7
`+
`%
`!marks()`$marks=`$marks`P`%
`!tips()`$tips=`$tips`P`%
`!mark()
`.`3 `#`3.mute()`%
`%
`!plates(on)
`$platesAsked`7
`.`6`3 `#`*`%
`3.turn(on)
`.on`'`0combat()`#`)"The`>`M)`%
`%
`!enemyplates(on)
`$enemyPlatesAsked`7
`.`6`3 `#`*`%
`3.turn(on,"enemies")
`.on`'`0combat()`#`)"The`>`M)`%
`%
`!`;()
`$`;.hide=`$`;.hide~`7
`2place()
`%
`!reset()
`"s,db=`9,`Ndb
s.at,s.w,s.h,s.`A=nil,nil,nil,nil
db.scale,db.`K,db.`;.angle,db.`;.hide=1,nil,200,false
`C
`+
`2place()
`.`/`'`/.frame `#`/.anchor("TOP",0,-120)`%
`%
`(M.act(word,arg)
`.word=="bars"then
`NTrainer.`S`=
else`.`S[word]then
`S[word]`=
else
return
`%
`2refresh()
`.`2open`'word~="page"`#`2page()`%
`.`2canvas`'call(`2canvas,"IsVisible")`#M.`L()`%
`%
]==]
