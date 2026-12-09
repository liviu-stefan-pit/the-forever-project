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
:SetAllPoints()
if not 
end
,"SetAlpha",opacity
"BOTTOMRIGHT"
 then
"BOTTOMLEFT"
head
 and 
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
)=="string"and 
,"SetTextColor"
",run("
:SetWidth(
NS.db.minimap.
button
category
("PLAYER_REGEN_DISABLED",
if 
"RightButton"and"menu"or
("PLAYER_REGEN_ENABLED",
rail
OnClick",
S.RegisterAddOnCategory
NS.
not 
nil
then
or 
opacity
`
`"NS=ForeverGuideNS
`Y`_`(Text`5loadstring`5`a`_compiling `)
`"UI,State=`_UI,`_State
`"call,num,run,after,floor=`,call,`,num,`,run,State.after,math.floor
`"M={}
`_UIFrame.UI=M
`"`# `8t,r,g,b,a)(t.SetColorTexture`Et.SetTexture)(t,r,g,b,a)`/
`"`# font(o)
`YGameFontHighlight`5o.SetFontObject`2
o:SetFontObject(GameFontHighlight)
else
`&o,"SetFont",STANDARD_TEXT_FONT or"Fonts\\FRIZQT__.TTF",12,"")
`/
`/
M.font=font
`"`# words(parent,justify)
`"fs=parent:CreateFontString(`b,"`N
font(fs)
`&fs,"SetJustifyH",justify or"LEFT")
`&fs,"SetWordWrap",`7)
`&fs,"SetNonSpaceWrap",`7)
`&fs`R`=95`=92`=84)
`9fs
`/
M.words=words
`"SIDES={{`',`F,`7},{`3,`1,`7},{`',`3},{`F,`1}}
`"`# `K(f,r,g,b,a)
`.f.`K`2
f.`K={}
f`dk,p`:SIDES)do
`"t=f`!BORDER")
t`$p[1])
t`$p[2])
`Yp[3]`c t`<1)else t`T1)`/
f.`K[k]=t
`/
`/
f`d_,t`:f.`K)do
`8t,r,g,b,a`E1)
t:Show()
`/
`/
M.`K=`K
`"`# rim(f,on)
`.f.rim`5`aon `)
`.f.rim`2
f.rim=f`!`G`?-8)
f.rim`-
`8f.rim`=55`=43`=22`=9)
`"`6=f.`6
`Y`6`2
`6`;
`6`$`',1,-1)
`6`$`1,-1,1)
`/
`/
(on`5f.rim.Show`Ef.rim.Hide)(f.rim)
`/
M.rim=rim
`"`# hover(b)
b`%OnEnter",`,enter)
b`%OnLeave",`,leave)
`/
`"`# `V(parent,text,word,tip,arg)
`"b=`*Button`?parent)
`"`6=b`!`G")
`6`-
b.`6=`6
`Ytext`2
b.text=words(b,"CENTER")
b.text`$"CENTER")
b.text:SetText(text)
`Ytext~=""`c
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
`&p`I`&child,"GetFrameLevel")`d1)
p.`6=p`!`G")
p.`6`-
rim(p,`7)
p.`\=p`!`B
p.`\`$`',1,-1)
p.`\`$`3,1,1)
p.`\`T3)
`,panels[k]=p
`9p
`/
`# M.window(name)
`"f=`*Frame",name,UIParent)
f`J
`&f,"SetClampedToScreen",`7)
f.`6=f`!`G")
f.`6`-
`8f.`6`=07`=05`=04`=96)
`K(f`=42`=33`=18,1)
`9f
`/
`"`# `>er()
`"f=M.window("ForeverGuideTracker")
`&f,"SetMovable",`7)
`&f,"SetResizable",`7)
`Yf.SetResizeBounds`2
f:SetResizeBounds(250,200,560,640)
else
`&f,"SetMinResize",250,200)
`&f,"SetMaxResize",560,640)
`/
`&f,"SetDontSavePosition",`7)
`"`4=`*Button`?f)
`4`$`')
`4`$`F)
`4.`6=`4`!`G")
`4.`6`-
`8`4.`6`=09`=065`=05`=94)
`K(`4`=42`=33`=18,1)
`"`\=`4`!`B
`\`$`',1,-1)
`\`$`3,1,1)
`\`T3)
`8`\`=77`=24`=2,1)
`4.`\=`\
f.`>=`4`!`B
f.`>`$`3,12,6)
f.`>`$`1,-10,6)
f.`>`<3)
`8f.`>`=24`=18`=11,1)
f.done=`4`!`N
f.done`$`',f.`>,`')
f.done`<3)
`8f.done`=88`=72`=35,1)
`&`4,`D"RightButtonUp")
`4`%`]`#(_,which)`_safe(`,act,which==`Z"fold")`/)
`4.tip="Drag: move the guide\nRight click: menu`5options"
hover(`4)
`&`4,`M
`4`%OnDragStart`SdragStart"))
`4`%OnDragStop`SdragStop"))
f.`4=`4
f.title=words(`4)
f.title`$`',12,-7)
`&f.title`R,1`=82,0)
f.step=words(`4)
f.step`$`',f.title,`3,0,-2)
`&f.step`R`=77`=71`=59)
`"fold,under=`V(`4,"-","fold","Fold the guide away,`Eopen it again.")
fold`A16,18)
fold`$`F,-8,-4)
fold.`6,f.fold=under,fold
`"bar={}
f`dk,b`:{{"Skip","skip","Leaves this task f`dlater. It waits under Behind you.`?34,-64},
{"List","page","The whole guide, step by step.","steps",32,-28}})do
`"one,`6=`V(`4,b[1],b[2],b[3],b[4])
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
more`$`3,10,6)
more`$`1,-10,6)
more`<18)
more`%`]`#()`,scrollBy(`,scroll<`,far`5150 or-`,far)`/)
more`J
f.more=more
`"`P=`*Button`?f)
`P`A10,10)
`P`$`1)
`&`P`I(`&f,"GetFrameLevel")`d1)+10)
`"corner=`P`!`N
corner`-
corner:SetTexture(`H\\media\\`P")
`P.tip="Drag to make the window bigger`Esmaller."
`P`%OnMouseDown`SsizeStart"))
`P`%OnMouseUp`SsizeStop"))
hover(`P)
f.`P=`P
`,`(=f
`,light=f`!`N
`8`,light`=88`=72`=35`=25)
`,light`J
`/
`"`# mini()
`.Minimap `)
`"b=`*Button","ForeverGuideMinimapButton",Minimap)
b`A31,31)
`&b,"SetFrameStrata","MEDIUM")
`&b`I8)
`"icon=b`!`B
icon`-
icon:SetTexture(`H\\media\\icon")
`&b,`D"RightButtonUp")
`&b,`M
b`%`]`#(_,which)`_safe(`,act,which==`Z"toggle")`/)
b`%OnDragStart`SminiDrag"))
b`%OnDragStop",`#(self)self`%OnUpdate",`b)`/)
hover(b)
b.tip="mini"
`,mini=b
`/
`# M.save(f,key)
`"point,_,to,x,y=f:GetPoint(1)
`Ytype(point`Qnum(x,0,0)and num(y,0,0)`c
`+[key]={point,type(to`Qto`Epoint,x,y}
`/
`/
`"POINTS=" TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT BOTTOMLEFT BOTTOM BOTTOMRIGHT "
`"`# isPoint(p)`9type(p`QPOINTS:find(" ".. p .." ",1,`7)`/
`# M.put(f,key)
`"p=`+[key]
`Ytype(p)~="table"`d`aisPoint(p[1])`d`aisPoint(p[2])`c `9false `/
`"x,y=num(p[3],-9000,9000),num(p[4],-9000,9000)
`.x`E`ay`2 `9false `/
f`;
f`$p[1],UIParent,p[2],x,y)
`9`7
`/
`# M.dragStart()
`Y`_db.lock~=`7`2 `&`,`(,"StartMoving")`/
`/
`# M.dragStop()
`&`,`(,"StopMovingOrSizing")
M.save(`,`(,"at")
`/
`# M.sizeStart()
`"f=`,`(
`,sizing=floor(f:GetHeight()+0.5)
f`%OnSizeChanged`Ssized"))
`&f,"StartSizing",`1)
`/
`# M.sized()
`"s,f=`+,`,`(
`"h=floor(f:GetHeight()+0.5)
s.w=floor(f:GetWidth()+0.5)
`Y`,sizing==`7 or(`,sizing`5math.abs(h-`,sizing)>2)`c s.h,`,sizing=h,`7 `/
s.w,s.h=`,size()
`,`L()
`/
`# M.sizeStop()
`"f=`,`(
`&f,"StopMovingOrSizing")
f`%OnSizeChanged",`b)
M.sized()
`,sizing=`b
M.save(f,"at")
f`T(`,size()))
`/
`# M.fold()
`+.fold=`a`+.fold`E`b
`,`L()
`/
`# M.fade(now)
`,`(:SetAlpha(`,`@`5State.combat()and 0.3`E1)
`.now`5`,`@`2 after(0.1,`#()`,fade(`7)`/)`/
`/
`"`# fading(on)
`Yon`5`a`,`@`2
`,`@=run("fade")
`_on`X`,`@)
`_on`[`,`@)
else`.on`5`,`@`2
`_off`X`,`@)
`_off`[`,`@)
`,`@=`b
`/
M.fade(`7)
`/
`# M.apply()
`"db=`_db
db.scale=num(db.scale`=8,1.4,1)
`"free,`(=db.lock~=`7,`,`(
`.`( `)
`(:SetScale(db.scale)
`(`A`,size())
`.M.put(`(,"at")`c
`(`;
`(`$`',UIParent,`',20,-150)
`/
`"`e=num(db.`e,0,1,0)
`&`(.`6`0)
f`d_,e`:`(.`K)do `&e`0)`/
`"`4=`(.`4
`&`4.`6`0>0`51`E0)
`&`4.`\`0>0`51`E0)
f`d_,e`:`4.`K)do `&e`0>0`51`E0)`/
`&`(,"EnableMouse",free`5`e>0)
`&`(.`4,"EnableMouse",free);
(free`5`(.`P.Show`E`(.`P.Hide)(`(.`P)
fading(db.fade==`7`5`,shown==`7)
`Y`,list`2 `,list:SetScale(db.scale)`/
`/
`# M.place()
`"b,map=`,mini,Minimap
`.b `)
`"a=num(`Uangle,-720,720,200)*math.pi/180
`"r=num(map:GetWidth(),50,500,140)/2+10
b`;
b`$"CENTER",map,"CENTER",r*math.cos(a),r*math.sin(a));
(`Uhide==`7`5b.Hide`Eb.Show)(b)
`/
`"`# miniMoved()
`"x,y=GetCursorPosition()
`"s,cx,cy=Minimap:GetEffectiveScale(),Minimap:GetCenter()
`.x`E`acx`E`as`Es<=0 `)
`Uangle=floor(math.atan2(y/s-cy,x/s-cx)*180/math.pi+0.5)%360
M.place()
`/
`# M.miniDrag(b)b`%OnUpdate",miniMoved)`/
`# M.show(on)
`"`(=`,`(
`+.hide=`aon
`.on`2
`.`,shown `)
`,shown,`,told,`,spots,`,card=`b,`b,`b,`b
`Y`,goals`2 `,watch(`b)`/
`Y`_Marks`2 `_Marks.set(`b)`/
State.listen(`b)
`Y`_Planner`2
`_Planner.sleep()
`ConMove("`>er")
`Cshow(false)
`/
`Y`,list`2 `,list`J`/
f`d_,r`:`,pool)do r.word,r.arg,r.tip=`b,`b,`b `/
fading(false)
`(`J
return
`/
`.`(`2
`>er()
`(=`,`(
`/
`,shown=`7
`"L=`_Planner
`YL`2
`.`,listens`2
`,listens=`7
L.listen(`,heard)
`/
`,seen=L.change
`Cshow(`7)
`ConMove("`>er",8,`,moved)
`Ytype(`+.arrow)=="table"`c
`Canchor("TOP",0,-120)
M.put(`C`(,"arrow")
`/
L.start()
`/
State.listen(`,`L)
`(:Show()
M.apply()
`,`L()
`.`_Progress.current()`c
after(3,`,`L)
after(12,`,`L)
`/
`/
`"`# settings()
`"S=Settings
`Ytype(S)~="table"`dtype(`O)~="`#"`dtype(`^)~="`#"`)
`"f=`*Frame")
f`J
f`%OnShow",`#()`_safe(`,options)`/)
`"ok,`W=p`&`O,f,"ForeverGuide")
`Yok`5`W`2
p`&`^,`W)
`,canvas,`,`W=f,`W
`/
`/
`# M.start()
`Y`,began `)
`,began=`7
settings()
`_Progress.onChange(`,`L)
mini()
M.apply()
M.place()
`Y`+.hide~=`7`2 M.show(`7)`/
`/
]==]
