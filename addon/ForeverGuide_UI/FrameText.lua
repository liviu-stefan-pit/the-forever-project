-- Generated from Frame.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.frameText = [==[
local 
function
:CreateTexture(nil,"
:SetScript("
:SetPoint(
frame
 then return end
call(
CreateFrame("
UI.
NS.char.tracker
if not 
 then
end
"BOTTOMRIGHT"
:SetAllPoints()
"BOTTOMLEFT"
"TOPLEFT"
true
button
return 
 and 
fought
:SetSize(
NS.Arrow.
"TOPRIGHT"
"Interface\\AddOns\\ForeverGuide
,0.
:ClearAllPoints()
back
colour(
"RegisterForDrag","LeftButton")
grip
:SetHeight(
Frame",nil,
)=="string"and 
,"SetTextColor"
NS.
",run("
refresh
Minimap
head
("PLAYER_REGEN_DISABLED",
("PLAYER_REGEN_ENABLED",
 or 
,"StopMovingOrSizing")
:Hide()
BACKGROUND")
Planner
edge(f,
if 
,nil
"CENTER"
,"EnableMouse",free)
db.minimap.
db.scale
words
","
not 
 M.
tracker
f,"
then
`
`!NS=ForeverGuideNS
`S`F`&Text`6loadstring`6`[`Fcompiling`'
`!UI,State=`FUI,`FState
`!call,num,run,after,floor=`*call,`*num,`*run,State.after,math.floor
`!M={}
`FUIFrame.UI=M
`!`" `?t,r,g,b,a)(t.SetColorTexture`Mt.SetTexture)(t,r,g,b,a)`.
`!`" font(o)
`SGameFontHighlight`6o.SetFontObject`-
o:SetFontObject(GameFontHighlight)
else
`(o,"SetFont",STANDARD_TEXT_FONT or"Fonts\\FRIZQT__.TTF",12,"")
`.
`.
M.font=font
`!`" `Y(parent,justify)
`!fs=parent:CreateFontString(nil,"OVERLAY")
font(fs)
`(fs,"SetJustifyH",justify or"LEFT")
`(fs,"SetWordWrap",`3)
`(fs,"SetNonSpaceWrap",`3)
`(fs`E`<95`<92`<84)
`5fs
`.
M.`Y=`Y
`!`" hover(b)
b`$OnEnter",`*enter)
b`$OnLeave",`*leave)
`.
`!`" `4(parent,text,word,tip,arg)
`!b=`)Button"`T,parent)
`!`>=b`#`P
`>`0
`Stext`-
`?`>`<24`<16`<06`<95)
b.text=`Y(b,`U)
b.text`%`U)
b.text:SetText(text)
`.
b.word,b.tip,b.arg=word,tip,arg
b`$OnClick",`*clicked)
hover(b)
`5b,`>
`.
M.`4=`4
`"`\row()
`!r,`>=`4(`*`&.child,"")
r.`>=`>
`*pool[#`*pool+1]=r
`5r
`.
`"`\newMeter(k)
`!m=`)`C`*`&.child)
`!track=m`#BORDER")
track`%`1,22,2)
track`%`/,-4,2)
track`B4)
`?track`<2`<16`<12,1)
m.bar=m`#ARTWORK")
m.bar`%`1,22,2)
m.bar`B4)
m.box=m`#ARTWORK")
m.box`%`2,3,-4)
m.box`814,14)
m.count=`Y(m,"RIGHT")
m.count`%`:,-4,-3)
`*meters[k]=m
`5m
`.
`!`" `Rat,to,wide)
`!t=f`#BORDER")
`?t`<42`<33`<18,1)
t`%at)
t`%to)
`Swide`- t`B1)else t:SetWidth(1)`.
`.
`"`\window(name)
`!f=`)Frame",name,UIParent)
f`O
`(`^SetClampedToScreen",`3)
f.`>=f`#`P
f.`>`0
`?f.`>`<07`<05`<04,1)
`R`2,`:,`3)
`R`1,`/,`3)
`R`2,`1)
`R`:,`/)
`5f
`.
`!`" `]()
`!f=M.window("ForeverGuideTracker")
`(`^SetMovable",`3)
`(`^SetResizable",`3)
`Sf.SetResizeBounds`-
f:SetResizeBounds(250,200,560,640)
else
`(`^SetMinResize",250,200)
`(`^SetMaxResize",560,640)
`.
`(`^SetDontSavePosition",`3)
`!`J=`)`Cf)
`J`%`2)
`J`%`:)
`!`>=`J`#`P
`>`0
`?`>`<36`<08`<08`<9)
`(`J,`@
`J`$OnDragStart`GdragStart"))
`J`$OnDragStop`GdragStop"))
f.`J=`J
f.title=`Y(`J)
f.title`%`2,10,-6)
`(f.title`E,1`<91`<64)
f.step=`Y(`J)
f.step`%`2,f.title,`1,0,-2)
`(f.step`E`<77`<71`<59)
`!x=`4(`J,"x`Zhide`ZHide the guide. /fg`Mthe minimap `4 brings it `>.")
x`824,20)
x`%`:,-8,-5)
`!body=`)Scroll`Cf)
f.body,f.child=body,`)`Cbody)
body:SetScrollChild(f.child)
`(body,"EnableMouseWheel",`3)
body`$OnMouseWheel",`"(_,delta)`*scrollBy(-40*delta)`.)
`!more=`4(`^"`T,"The mouse wheel scrolls too.")
more`%`1,10,36)
more`%`/,-10,36)
more`B18)
more`$OnClick",`"()`*scrollBy(`*scroll<`*far`6150 or-`*far)`.)
more`O
f.more=more
`!bar={
`4(`^Back`Zundo`ZTakes the last change `>."),
`4(`^Done`Zdone`ZTicks this task by hand."),
`4(`^Skip`Zskip`ZLeaves this task for later. It waits under Behind you."),
`4(`^List`Zpage`ZThe whole guide, step by step.`Zsteps"),
(`4(`^Menu`Zpage`ZGuides, options`6help.`Zmenu")),
}
f.bar=bar
`!`A=`)Button"`T,f)
`A`810,10)
`A`%`/)
`(`A,"SetFrameLevel",(`(`^GetFrameLevel")or 1)+10)
`!corner=`A`#OVERLAY")
corner`0
corner:SetTexture(`;\\media\\`A")
`A.tip="Drag to make the window bigger`Msmaller."
`A`$OnMouseDown`GsizeStart"))
`A`$OnMouseUp`GsizeStop"))
hover(`A)
f.`A=`A
`*`&=f
`*light=f`#OVERLAY")
`?`*light`<88`<72`<35`<25)
`*light`O
`.
`!`" mini()
`,`I`'
`!b=`)Button`ZForeverGuide`IButton",`I)
b`831,31)
`(b,"SetFrameStrata`ZMEDIUM")
`(b,"SetFrameLevel",8)
`!icon=b`#ARTWORK")
icon`0
icon:SetTexture(`;\\media\\icon")
`(b,"RegisterForClicks`ZLeftButtonUp`ZRightButtonUp")
`(b,`@
b`$OnClick",`"(_,which)`Fsafe(`*act,which=="RightButton"and"menu"or"toggle")`.)
b`$OnDragStart`GminiDrag"))
b`$OnDragStop",`"(self)self`$OnUpdate"`T)`.)
hover(b)
b.tip="mini"
`*mini=b
`.
`"`\save(f,key)
`!point,_,to,x,y=f:GetPoint(1)
`Stype(point`Dnum(x,0,0)and num(y,0,0)`_
`+[key]={point,type(to`Dto`Mpoint,x,y}
`.
`.
`!POINTS=" TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT BOTTOMLEFT BOTTOM BOTTOMRIGHT "
`!`" isPoint(p)`5type(p`DPOINTS:find(" ".. p .." ",1,`3)`.
`"`\put(f,key)
`!p=`+[key]
`Stype(p)~="table"or `[isPoint(p[1])or `[isPoint(p[2])`_ `5false `.
`!x,y=num(p[3],-9000,9000),num(p[4],-9000,9000)
`,x`M`[y`- `5false `.
f`=
f`%p[1],UIParent,p[2],x,y)
`5`3
`.
`"`\dragStart()
`S`Fdb.lock~=`3`- `(`*`&,"StartMoving")`.
`.
`"`\dragStop()
`(`*`&`N
M.save(`*`&,"at")
`.
`"`\sizeStart()
`!f=`*`&
f`$OnSizeChanged`Gsized"))
`(`^StartSizing",`/)
`.
`"`\sized()
`!s,f=`+,`*`&
s.w,s.h=floor(f:GetWidth()+0.5),floor(f:GetHeight()+0.5)
s.w,s.h=`*size()
`*`H()
`.
`"`\sizeStop()
`!f=`*`&
`(f`N
f`$OnSizeChanged"`T)
M.sized()
M.save(`^at")
f`8`*size())
`.
`"`\fade(now)
`*`&:SetAlpha(`*`7`6State.combat()and 0.3`M1)
`,now`6`*`7`- after(0.1,`"()`*fade(`3)`.)`.
`.
`!`" fading(on)
`Son`6`[`*`7`-
`*`7=run("fade")
`Fon`K`*`7)
`Fon`L`*`7)
else`,on`6`*`7`-
`Foff`K`*`7)
`Foff`L`*`7)
`*`7=nil
`.
M.fade(`3)
`.
`"`\apply()
`!db=`Fdb
`X=num(`X`<8,1.4,1)
`!free,`&=db.lock~=`3,`*`&
`,`&`'
`&:SetScale(`X)
`&`8`*size())
`,M.put(`&,"at")`_
`&`=
`&`%`2,UIParent,`2,20,-150)
`.
`(`&.`>,"SetAlpha",num(db.opacity,0,1`<9))
`(`&`V
`(`&.`J`V;
(free`6`&.`A.Show`M`&.`A.Hide)(`&.`A)
fading(db.fade==`3`6`*shown==`3)
`S`*list`- `*list:SetScale(`X)`.
`.
`"`\place()
`!b,map=`*mini,`I
`,b`'
`!a=num(`F`Wangle,-720,720,200)*math.pi/180
`!r=num(map:GetWidth(),50,500,140)/2+10
b`=
b`%`U,map,`U,r*math.cos(a),r*math.sin(a));
(`F`Whide==`3`6b.Hide`Mb.Show)(b)
`.
`!`" miniMoved()
`!x,y=GetCursorPosition()
`!s,cx,cy=`I:GetEffectiveScale(),`I:GetCenter()
`,x`M`[cx`M`[s`Ms<=0`'
`F`Wangle=floor(math.atan2(y/s-cy,x/s-cx)*180/math.pi+0.5)%360
M.place()
`.
`"`\miniDrag(b)b`$OnUpdate",miniMoved)`.
`"`\show(on)
`!`&=`*`&
`+.hide=`[on
`,on`-
`,`*shown`'
`*shown,`*told,`*spots,`*card=nil`T`T`T
`S`*goals`- `*watch(nil)`.
`S`FMarks`- `FMarks.set(nil)`.
State.listen(nil)
`S`F`Q`-
`F`Q.sleep()
`9onMove("`]")
`9show(false)
`.
`S`*list`- `*list`O`.
for _,r in ipairs(`*pool)do r.word,r.arg,r.tip=nil`T`T `.
fading(false)
`&`O
return
`.
`,`&`-
`]()
`&=`*`&
`.
`*shown=`3
`,`F`Q`- `FLoader.part("`Q")`.
`SC_NamePlate`6`[`FMarks`- `FLoader.part("Marks")`.
`!L=`F`Q
`SL`-
`,`*listens`-
`*listens=`3
L.listen(`*heard)
`.
`*seen=L.change
`9show(`3)
`9onMove("`]",8,`*moved)
`Stype(`+.arrow)=="table"`_
`9anchor("TOP",0,-120)
M.put(`9`&,"arrow")
`.
L.start()
`.
State.listen(`*`H)
`&:Show()
M.apply()
`*`H()
`,`FProgress.current()`_
after(3,`*`H)
after(12,`*`H)
`.
`.
`"`\start()
`S`*began`'
`*began=`3
`FProgress.onChange(`*`H)
mini()
M.apply()
M.place()
`S`+.hide~=`3`-`\show(`3)`.
`.
]==]
