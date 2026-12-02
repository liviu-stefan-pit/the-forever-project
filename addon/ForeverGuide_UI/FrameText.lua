-- Generated from Frame.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.frameText = [==[
:CreateTexture(nil,"
local 
function
:SetPoint(
:SetScript("
call(
"TOPLEFT"
frame
then return end
CreateFrame("
NS.char.tracker
UI.
if not 
:SetAllPoints()
end
 then
,"SetAlpha",opacity
"BOTTOMRIGHT"
 and 
"BOTTOMLEFT"
head
back
true
colour(
return 
 in ipairs(
:ClearAllPoints()
:SetHeight(
,0.
track
",nil,
fought
:SetSize(
ARTWORK")
NS.Arrow.
"RegisterForClicks","LeftButtonUp",
 or 
"TOPRIGHT"
BACKGROUND
"Interface\\AddOns\\ForeverGuide
,"SetFrameLevel",
:Hide()
edges
refresh
"RegisterForDrag","LeftButton")
OVERLAY")
S.RegisterCanvasLayoutCategory
grip
NS.
)=="string"and 
,"SetTextColor"
",run("
:SetWidth(
button
category
if 
("PLAYER_REGEN_DISABLED",
"RightButton"and"menu"or
("PLAYER_REGEN_ENABLED",
rail
OnClick",
S.RegisterAddOnCategory
not 
nil
then
or 
opacity
`
`"NS=ForeverGuideNS
`X`Q`(Text`3loadstring`3`_`Qcompiling `)
`"UI,State=`QUI,`QState
`"call,num,run,after,floor=`,call,`,num,`,run,State.after,math.floor
`"M={}
`QUIFrame.UI=M
`"`# `8t,r,g,b,a)(t.SetColorTexture`Et.SetTexture)(t,r,g,b,a)`/
`"`# font(o)
`XGameFontHighlight`3o.SetFontObject`0
o:SetFontObject(GameFontHighlight)
else
`&o,"SetFont",STANDARD_TEXT_FONT or"Fonts\\FRIZQT__.TTF",12,"")
`/
`/
M.font=font
`"`# words(parent,justify)
`"fs=parent:CreateFontString(`a,"`N
font(fs)
`&fs,"SetJustifyH",justify or"LEFT")
`&fs,"SetWordWrap",`7)
`&fs,"SetNonSpaceWrap",`7)
`&fs`S`=95`=92`=84)
`9fs
`/
M.words=words
`"SIDES={{`',`F,`7},{`4,`2,`7},{`',`4},{`F,`2}}
`"`# `K(f,r,g,b,a)
`-f.`K`0
f.`K={}
f`ck,p`:SIDES)do
`"t=f`!BORDER")
t`$p[1])
t`$p[2])
`Xp[3]`b t`<1)else t`U1)`/
f.`K[k]=t
`/
`/
f`c_,t`:f.`K)do
`8t,r,g,b,a`E1)
t:Show()
`/
`/
M.`K=`K
`"`# rim(f,on)
`-f.rim`3`_on `)
`-f.rim`0
f.rim=f`!`G`?-8)
f.rim`.
`8f.rim`=55`=43`=22`=9)
`"`6=f.`6
`X`6`0
`6`;
`6`$`',1,-1)
`6`$`2,-1,1)
`/
`/
(on`3f.rim.Show`Ef.rim.Hide)(f.rim)
`/
M.rim=rim
`"`# hover(b)
b`%OnEnter",`,enter)
b`%OnLeave",`,leave)
`/
`"`# `V(parent,text,word,tip,arg)
`"b=`*Button`?parent)
`"`6=b`!`G")
`6`.
b.`6=`6
`Xtext`0
b.text=words(b,"CENTER")
b.text`$"CENTER")
b.text:SetText(text)
`Xtext~=""`b
`8`6`=16`=11`=07,1)
rim(b,`7)
`/
`/
b.word,b.tip,b.arg=word,tip,arg
b`%`]`,clicked)
hover(b)
`9b,`6
`/
M.`V=`V
`# M.row()
`"r,`6=`V(`,`(.child,"")
r.`6=`6
r.sign=r`!`B
r.sign`A16,16)
r.sign`$`',2,-1)
r.sign`J
`,pool[#`,pool+1]=r
`9r
`/
`# M.newMeter(k)
`"m=`*Frame`?`,`(.child)
m.count=words(m,"LEFT")
m.count`$`',8,-3)
m.`>=m`!`B
`8m.`>`=24`=18`=11,1)
m.`>`<3)
m.fill=m`!`N
m.fill`<3)
m.fill`$`',m.`>,`')
`,meters[k]=m
`9m
`/
`# M.panel(k)
`"child=`,`(.child
`"p=`*Frame`?child)
`&p`I`&child,"GetFrameLevel")`c1)
p.`6=p`!`G")
p.`6`.
rim(p,`7)
p.`\=p`!`B
p.`\`$`',1,-1)
p.`\`$`4,1,1)
p.`\`U3)
`,panels[k]=p
`9p
`/
`# M.window(name)
`"f=`*Frame",name,UIParent)
f`J
`&f,"SetClampedToScreen",`7)
f.`6=f`!`G")
f.`6`.
`8f.`6`=07`=05`=04`=96)
`K(f`=42`=33`=18,1)
`9f
`/
`"`# `>er()
`"f=M.window("ForeverGuideTracker")
`&f,"SetMovable",`7)
`&f,"SetResizable",`7)
`Xf.SetResizeBounds`0
f:SetResizeBounds(250,200,560,640)
else
`&f,"SetMinResize",250,200)
`&f,"SetMaxResize",560,640)
`/
`&f,"SetDontSavePosition",`7)
`"`5=`*Button`?f)
`5`$`')
`5`$`F)
`5.`6=`5`!`G")
`5.`6`.
`8`5.`6`=09`=065`=05`=94)
`K(`5`=42`=33`=18,1)
`"`\=`5`!`B
`\`$`',1,-1)
`\`$`4,1,1)
`\`U3)
`8`\`=77`=24`=2,1)
`5.`\=`\
f.`>=`5`!`B
f.`>`$`4,12,6)
f.`>`$`2,-10,6)
f.`>`<3)
`8f.`>`=24`=18`=11,1)
f.done=`5`!`N
f.done`$`',f.`>,`')
f.done`<3)
`8f.done`=88`=72`=35,1)
`&`5,`D"RightButtonUp")
`5`%`]`#(_,which)`Qsafe(`,act,which==`Z"fold")`/)
`5.tip="Drag: move the guide\nRight click: menu`3options"
hover(`5)
`&`5,`M
`5`%OnDragStart`TdragStart"))
`5`%OnDragStop`TdragStop"))
f.`5=`5
f.title=words(`5)
f.title`$`',12,-7)
`&f.title`S,1`=82,0)
f.step=words(`5)
f.step`$`',f.title,`4,0,-2)
`&f.step`S`=77`=71`=59)
`"fold,under=`V(`5,"-","fold","Fold the guide away,`Eopen it again.")
fold`A16,18)
fold`$`F,-8,-4)
fold.`6,f.fold=under,fold
`"bar={}
f`ck,b`:{{"Skip","skip","Leaves this task f`clater. It waits under Behind you.`?34,-64},
{"List","page","The whole guide, step by step.","steps",32,-28}})do
`"one,`6=`V(`5,b[1],b[2],b[3],b[4])
one`Ab[5],18)
one`$`F,b[6],-4)
one.`6,bar[k]=`6,one
`/
f.bar=bar
`"body=`*ScrollFrame`?f)
f.body,f.child=body,`*Frame`?body)
body:SetScrollChild(f.child)
`&body,"EnableMouseWheel",`7)
body`%OnMouseWheel",`#(_,delta)`,scrollBy(-40*delta)`/)
`"more=`V(f,"`?"The mouse wheel scrolls too.")
more`$`4,10,6)
more`$`2,-10,6)
more`<18)
more`%`]`#()`,scrollBy(`,scroll<`,far`3150 or-`,far)`/)
more`J
f.more=more
`"`P=`*Button`?f)
`P`A10,10)
`P`$`2)
`&`P`I(`&f,"GetFrameLevel")`c1)+10)
`"corner=`P`!`N
corner`.
corner:SetTexture(`H\\media\\`P")
`P.tip="Drag to make the window bigger`Esmaller."
`P`%OnMouseDown`TsizeStart"))
`P`%OnMouseUp`TsizeStop"))
hover(`P)
f.`P=`P
`,`(=f
`,light=f`!`N
`8`,light`=88`=72`=35`=25)
`,light`J
`/
`"`# mini()
`-Minimap `)
`"b=`*Button","ForeverGuideMinimapButton",Minimap)
b`A31,31)
`&b,"SetFrameStrata","MEDIUM")
`&b`I8)
`"icon=b`!`B
icon`.
icon:SetTexture(`H\\media\\icon")
`&b,`D"RightButtonUp")
`&b,`M
b`%`]`#(_,which)`Qsafe(`,act,which==`Z"toggle")`/)
b`%OnDragStart`TminiDrag"))
b`%OnDragStop",`#(self)self`%OnUpdate",`a)`/)
hover(b)
b.tip="mini"
`,mini=b
`/
`# M.save(f,key)
`"point,_,to,x,y=f:GetPoint(1)
`Xtype(point`Rnum(x,0,0)and num(y,0,0)`b
`+[key]={point,type(to`Rto`Epoint,x,y}
`/
`/
`"POINTS=" TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT BOTTOMLEFT BOTTOM BOTTOMRIGHT "
`"`# isPoint(p)`9type(p`RPOINTS:find(" ".. p .." ",1,`7)`/
`# M.put(f,key)
`"p=`+[key]
`Xtype(p)~="table"`c`_isPoint(p[1])`c`_isPoint(p[2])`b `9false `/
`"x,y=num(p[3],-9000,9000),num(p[4],-9000,9000)
`-x`E`_y`0 `9false `/
f`;
f`$p[1],UIParent,p[2],x,y)
`9`7
`/
`# M.dragStart()
`X`Qdb.lock~=`7`0 `&`,`(,"StartMoving")`/
`/
`# M.dragStop()
`&`,`(,"StopMovingOrSizing")
M.save(`,`(,"at")
`/
`# M.sizeStart()
`"f=`,`(
`,sizing=floor(f:GetHeight()+0.5)
f`%OnSizeChanged`Tsized"))
`&f,"StartSizing",`2)
`/
`# M.sized()
`"s,f=`+,`,`(
`"h=floor(f:GetHeight()+0.5)
s.w=floor(f:GetWidth()+0.5)
`X`,sizing==`7 or(`,sizing`3math.abs(h-`,sizing)>2)`b s.h,`,sizing=h,`7 `/
s.w,s.h=`,size()
`,`L()
`/
`# M.sizeStop()
`"f=`,`(
`&f,"StopMovingOrSizing")
f`%OnSizeChanged",`a)
M.sized()
`,sizing=`a
M.save(f,"at")
f`U(`,size()))
`/
`# M.fold()
`+.fold=`_`+.fold`E`a
`,`L()
`/
`# M.fade(now)
`,`(:SetAlpha(`,`@`3State.combat()and 0.3`E1)
`-now`3`,`@`0 after(0.1,`#()`,fade(`7)`/)`/
`/
`"`# fading(on)
`Xon`3`_`,`@`0
`,`@=run("fade")
`Qon`Y`,`@)
`Qon`[`,`@)
else`-on`3`,`@`0
`Qoff`Y`,`@)
`Qoff`[`,`@)
`,`@=`a
`/
M.fade(`7)
`/
`# M.apply()
`"db=`Qdb
db.scale=num(db.scale`=8,1.4,1)
`"free,`(=db.lock~=`7,`,`(
`-`( `)
`(:SetScale(db.scale)
`(`A`,size())
`-M.put(`(,"at")`b
`(`;
`(`$`',UIParent,`',20,-150)
`/
`"`d=num(db.`d,0,1,0)
`&`(.`6`1)
f`c_,e`:`(.`K)do `&e`1)`/
`"`5=`(.`5
`&`5.`6`1>0`31`E0)
`&`5.`\`1>0`31`E0)
f`c_,e`:`5.`K)do `&e`1>0`31`E0)`/
`&`(,"EnableMouse",free`3`d>0)
`&`(.`5,"EnableMouse",free);
(free`3`(.`P.Show`E`(.`P.Hide)(`(.`P)
fading(db.fade==`7`3`,shown==`7)
`X`,list`0 `,list:SetScale(db.scale)`/
`/
`# M.place()
`"b,map=`,mini,Minimap
`-b `)
`"a=num(`Qdb.minimap.angle,-720,720,200)*math.pi/180
`"r=num(map:GetWidth(),50,500,140)/2+10
b`;
b`$"CENTER",map,"CENTER",r*math.cos(a),r*math.sin(a));
(`Qdb.minimap.hide==`7`3b.Hide`Eb.Show)(b)
`/
`"`# miniMoved()
`"x,y=GetCursorPosition()
`"s,cx,cy=Minimap:GetEffectiveScale(),Minimap:GetCenter()
`-x`E`_cx`E`_s`Es<=0 `)
`Qdb.minimap.angle=floor(math.atan2(y/s-cy,x/s-cx)*180/math.pi+0.5)%360
M.place()
`/
`# M.miniDrag(b)b`%OnUpdate",miniMoved)`/
`# M.show(on)
`"`(=`,`(
`+.hide=`_on
`-on`0
`-`,shown `)
`,shown,`,told,`,spots,`,card=`a,`a,`a,`a
`X`,goals`0 `,watch(`a)`/
`X`QMarks`0 `QMarks.set(`a)`/
State.listen(`a)
`X`QPlanner`0
`QPlanner.sleep()
`ConMove("`>er")
`Cshow(false)
`/
`X`,list`0 `,list`J`/
f`c_,r`:`,pool)do r.word,r.arg,r.tip=`a,`a,`a `/
fading(false)
`(`J
return
`/
`-`(`0
`>er()
`(=`,`(
`/
`,shown=`7
`-`QPlanner`0 `QLoader.part("Planner")`/
`XC_NamePlate`3`_`QMarks`0 `QLoader.part("Marks")`/
`"L=`QPlanner
`XL`0
`-`,listens`0
`,listens=`7
L.listen(`,heard)
`/
`,seen=L.change
`Cshow(`7)
`ConMove("`>er",8,`,moved)
`Xtype(`+.arrow)=="table"`b
`Canchor("TOP",0,-120)
M.put(`C`(,"arrow")
`/
L.start()
`/
State.listen(`,`L)
`(:Show()
M.apply()
`,`L()
`-`QProgress.current()`b
after(3,`,`L)
after(12,`,`L)
`/
`/
`"`# settings()
`"S=Settings
`Xtype(S)~="table"`ctype(`O)~="`#"`ctype(`^)~="`#"`)
`"f=`*Frame")
f`J
f`%OnShow",`#()`Qsafe(`,options)`/)
`"ok,`W=p`&`O,f,"ForeverGuide")
`Xok`3`W`0
p`&`^,`W)
`,canvas,`,`W=f,`W
`/
`/
`# M.start()
`X`,began `)
`,began=`7
settings()
`QProgress.onChange(`,`L)
mini()
M.apply()
M.place()
`X`+.hide~=`7`0 M.show(`7)`/
`/
]==]
