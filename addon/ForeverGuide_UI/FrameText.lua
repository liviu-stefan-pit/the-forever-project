-- Generated from Frame.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.frameText = [==[
local 
function
:SetScript("
:SetPoint(
:CreateTexture(nil,"
frame
call(
NS.char.tracker
 then return end
CreateFrame("
UI.
if not 
end
 then
"Interface\\AddOns\\ForeverGuide
"BOTTOMRIGHT"
:SetAllPoints()
 and 
"TOPLEFT"
true
,"SetTextColor",
return 
"BOTTOMLEFT"
opacity
fought
:SetSize(
NS.Arrow.
back
 or 
",run("
:ClearAllPoints()
refresh
"RegisterForDrag","LeftButton")
,nil
button
grip
 in ipairs(
)=="string"and 
head
NS.
colour(
Minimap
,0.
"TOPRIGHT"
SetTexture
("PLAYER_REGEN_DISABLED",
("PLAYER_REGEN_ENABLED",
,"SetAlpha",
,"StopMovingOrSizing")
:Hide()
ForeverGuide
Planner
edge(f,
not 
if 
"CENTER"
:SetHeight(
 M.
","
tracker
OnClick",
then
nil
`
`!NS=`SNS
`W`H`&Text`2loadstring`2`V`Hcompiling`)
`!UI,State=`HUI,`HState
`!call,num,run,after,floor=`+call,`+num,`+run,State.after,math.floor
`!M={}
`HUIFrame.UI=M
`!`" `It,r,g,b,a)(t.SetColorTexture`=t.`M)(t,r,g,b,a)`-
`!`" font(o)
`WGameFontHighlight`2o.SetFontObject`.
o:SetFontObject(GameFontHighlight)
else
`'o,"SetFont",STANDARD_TEXT_FONT or"Fonts\\FRIZQT__.TTF",12,"")
`-
`-
M.font=font
`!`" words(parent,justify)
`!fs=parent:CreateFontString(`_,"OVERLAY")
font(fs)
`'fs,"SetJustifyH",justify or"LEFT")
`'fs,"SetWordWrap",`4)
`'fs,"SetNonSpaceWrap",`4)
`'fs`50.95`K92`K84)
`6fs
`-
M.words=words
`!`" hover(b)
b`#OnEnter",`+enter)
b`#OnLeave",`+leave)
`-
`!`" `C(parent,text,word,tip,arg)
`!b=`*Button"`B,parent)
`!`<=b`%BACKGROUND")
`<`1
`Wtext`.
`I`<`K24`K16`K06`K95)
b.text=words(b,`X)
b.text`$`X)
b.text:SetText(text)
`-
b.word,b.tip,b.arg=word,tip,arg
b`#`]`+clicked)
hover(b)
`6b,`<
`-
M.`C=`C
`"`Zrow()
`!r,`<=`C(`+`&.child,"")
r.`<=`<
`+pool[#`+pool+1]=r
`6r
`-
`"`ZnewMeter(k)
`!m=`*Frame"`B,`+`&.child)
m.count=words(m,"LEFT")
m.count`$`3,8,-3)
`+meters[k]=m
`6m
`-
`!`" `Uat,to,wide)
`!t=f`%BORDER")
f.edges[#f.edges+1]=t
`It`K42`K33`K18,1)
t`$at)
t`$to)
`Wwide`. t`Y1)else t:SetWidth(1)`-
`-
`"`Zwindow(name)
`!f=`*Frame",name,UIParent)
f`R
`'f,"SetClampedToScreen",`4)
f.`<=f`%BACKGROUND")
f.`<`1
`If.`<`K07`K05`K04,1)
f.edges={}
`U`3,`L,`4)
`U`7,`0,`4)
`U`3,`7)
`U`L,`0)
`6f
`-
`!`" `\()
`!f=M.window("`STracker")
`'f,"SetMovable",`4)
`'f,"SetResizable",`4)
`Wf.SetResizeBounds`.
f:SetResizeBounds(250,200,560,640)
else
`'f,"SetMinResize",250,200)
`'f,"SetMaxResize",560,640)
`-
`'f,"SetDontSavePosition",`4)
`!`G=`*Button"`B,f)
`G`$`3)
`G`$`L)
`!line=`G`%ARTWORK")
line`$`7,8,0)
line`$`0,-8,0)
line`Y1)
`Iline`K62`K5`K2`K7)
`G`#OnClick`>fold"))
`'`G,`A
`G`#OnDragStart`>dragStart"))
`G`#OnDragStop`>dragStop"))
f.`G=`G
f.title=words(`G)
f.title`$`3,10,-6)
`'f.title`51`K82,0)
f.step=words(`G)
f.step`$`3,f.title,`7,0,-2)
`'f.step`50.7`K7`K7)
`!gear=`C(`G`B,"page`[Menu: guides, options`2help.`[menu")
gear`:18,18)
gear`$`L,-8,-5)
f.gear=gear
`!cog=gear`%ARTWORK")
cog`1
cog:`M(`/\\media\\gear")
`'cog,"SetVertexColor",1`K82,0)
`!body=`*ScrollFrame"`B,f)
f.body,f.child=body,`*Frame"`B,body)
body:SetScrollChild(f.child)
`'body,"EnableMouseWheel",`4)
body`#OnMouseWheel",`"(_,delta)`+scrollBy(-40*delta)`-)
`!more=`C(f,""`B,"The mouse wheel scrolls too.")
more`$`7,10,36)
more`$`0,-10,36)
more`Y18)
more`#`]`"()`+scrollBy(`+scroll<`+far`2150 or-`+far)`-)
more`R
f.more=more
`!bar={}
for k,b`E{{"Back`[undo`[Takes the last change `<."},{"Done`[done`[Ticks this task by hand."},
{"Skip`[skip`[Leaves this task for later. It waits under Behind you."},{"List`[page`[The whole guide, step by step.`[steps"},
{"Hide`[hide`[Hide the guide. /fg`=the minimap `C brings it `<."}})do
`!one,`<=`C(f,b[1],b[2],b[3],b[4])
one.`<,bar[k]=`<,one
`-
f.bar=bar
`!`D=`*Button"`B,f)
`D`:10,10)
`D`$`0)
`'`D,"SetFrameLevel",(`'f,"GetFrameLevel")or 1)+10)
`!corner=`D`%OVERLAY")
corner`1
corner:`M(`/\\media\\`D")
`D.tip="Drag to make the window bigger`=smaller."
`D`#OnMouseDown`>sizeStart"))
`D`#OnMouseUp`>sizeStop"))
hover(`D)
f.`D=`D
`+`&=f
`+light=f`%OVERLAY")
`I`+light`K88`K72`K35`K25)
`+light`R
`-
`!`" mini()
`,`J`)
`!b=`*Button`[`S`JButton",`J)
b`:31,31)
`'b,"SetFrameStrata`[MEDIUM")
`'b,"SetFrameLevel",8)
`!icon=b`%ARTWORK")
icon`1
icon:`M(`/\\media\\icon")
`'b,"RegisterForClicks`[LeftButtonUp`[RightButtonUp")
`'b,`A
b`#`]`"(_,which)`Hsafe(`+act,which=="RightButton"and"menu"or"toggle")`-)
b`#OnDragStart`>miniDrag"))
b`#OnDragStop",`"(self)self`#OnUpdate"`B)`-)
hover(b)
b.tip="mini"
`+mini=b
`-
`"`Zsave(f,key)
`!point,_,to,x,y=f:GetPoint(1)
`Wtype(point`Fnum(x,0,0)and num(y,0,0)`^
`([key]={point,type(to`Fto`=point,x,y}
`-
`-
`!POINTS=" TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT BOTTOMLEFT BOTTOM BOTTOMRIGHT "
`!`" isPoint(p)`6type(p`FPOINTS:find(" ".. p .." ",1,`4)`-
`"`Zput(f,key)
`!p=`([key]
`Wtype(p)~="table"or `VisPoint(p[1])or `VisPoint(p[2])`^ `6false `-
`!x,y=num(p[3],-9000,9000),num(p[4],-9000,9000)
`,x`=`Vy`. `6false `-
f`?
f`$p[1],UIParent,p[2],x,y)
`6`4
`-
`"`ZdragStart()
`W`Hdb.lock~=`4`. `'`+`&,"StartMoving")`-
`-
`"`ZdragStop()
`'`+`&`Q
M.save(`+`&,"at")
`-
`"`ZsizeStart()
`!f=`+`&
`+sizing=`4
f`:`+size())
f`#OnSizeChanged`>sized"))
`'f,"StartSizing",`0)
`-
`"`Zsized()
`!s,f=`(,`+`&
s.w,s.h=floor(f:GetWidth()+0.5),floor(f:GetHeight()+0.5)
s.w,s.h=`+size()
`+`@()
`-
`"`ZsizeStop()
`!f=`+`&
`+sizing=`_
`'f`Q
f`#OnSizeChanged"`B)
M.sized()
M.save(f,"at")
f`:`+size())
`-
`"`Zfold()
`(.fold=`V`(.fold`=`_
`+`@()
`-
`"`Zfade(now)
`+`&:SetAlpha(`+`9`2State.combat()and 0.3`=1)
`,now`2`+`9`. after(0.1,`"()`+fade(`4)`-)`-
`-
`!`" fading(on)
`Won`2`V`+`9`.
`+`9=run("fade")
`Hon`N`+`9)
`Hon`O`+`9)
else`,on`2`+`9`.
`Hoff`N`+`9)
`Hoff`O`+`9)
`+`9=`_
`-
M.fade(`4)
`-
`"`Zapply()
`!db=`Hdb
db.scale=num(db.scale`K8,1.4,1)
`!free,`&=db.lock~=`4,`+`&
`,`&`)
`&:SetScale(db.scale)
`&`:`+size())
`,M.put(`&,"at")`^
`&`?
`&`$`3,UIParent,`3,20,-150)
`-
`!`8=num(db.`8,0,1,0)
`'`&.`<`P`8)
for _,e`E`&.edges)do `'e`P`8)`-
for _,b`E`&.bar)do
`'b.`<`P`8>0`21`=0)
`'b.text`5`8>0`20.95`=0.7,`8>0`20.92`=0.7,`8>0`20.84`=0.7)
`-
`'`&,"EnableMouse",free`2`8>0)
`'`&.`G,"EnableMouse",free);
(free`2`&.`D.Show`=`&.`D.Hide)(`&.`D)
fading(db.fade==`4`2`+shown==`4)
`W`+list`. `+list:SetScale(db.scale)`-
`-
`"`Zplace()
`!b,map=`+mini,`J
`,b`)
`!a=num(`Hdb.minimap.angle,-720,720,200)*math.pi/180
`!r=num(map:GetWidth(),50,500,140)/2+10
b`?
b`$`X,map,`X,r*math.cos(a),r*math.sin(a));
(`Hdb.minimap.hide==`4`2b.Hide`=b.Show)(b)
`-
`!`" miniMoved()
`!x,y=GetCursorPosition()
`!s,cx,cy=`J:GetEffectiveScale(),`J:GetCenter()
`,x`=`Vcx`=`Vs`=s<=0`)
`Hdb.minimap.angle=floor(math.atan2(y/s-cy,x/s-cx)*180/math.pi+0.5)%360
M.place()
`-
`"`ZminiDrag(b)b`#OnUpdate",miniMoved)`-
`"`Zshow(on)
`!`&=`+`&
`(.hide=`Von
`,on`.
`,`+shown`)
`+shown,`+told,`+spots,`+card=`_`B`B`B
`W`+goals`. `+watch(`_)`-
`W`HMarks`. `HMarks.set(`_)`-
State.listen(`_)
`W`H`T`.
`H`T.sleep()
`;onMove("`\")
`;show(false)
`-
`W`+list`. `+list`R`-
for _,r`E`+pool)do r.word,r.arg,r.tip=`_`B`B `-
fading(false)
`&`R
return
`-
`,`&`.
`\()
`&=`+`&
`-
`+shown=`4
`,`H`T`. `HLoader.part("`T")`-
`WC_NamePlate`2`V`HMarks`. `HLoader.part("Marks")`-
`!L=`H`T
`WL`.
`,`+listens`.
`+listens=`4
L.listen(`+heard)
`-
`+seen=L.change
`;show(`4)
`;onMove("`\",8,`+moved)
`Wtype(`(.arrow)=="table"`^
`;anchor("TOP",0,-120)
M.put(`;`&,"arrow")
`-
L.start()
`-
State.listen(`+`@)
`&:Show()
M.apply()
`+`@()
`,`HProgress.current()`^
after(3,`+`@)
after(12,`+`@)
`-
`-
`"`Zstart()
`W`+began`)
`+began=`4
`HProgress.onChange(`+`@)
mini()
M.apply()
M.place()
`W`(.hide~=`4`.`Zshow(`4)`-
`-
]==]
