-- Generated from Frame.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.frameText = [==[
local 
function
:SetScript("
:CreateTexture(nil,"
:SetPoint(
frame
 then return end
call(
UI.
CreateFrame("
NS.char.tracker
if not 
end
:SetAllPoints()
 then
true
BOTTOMRIGHT
button
"TOPLEFT"
fought
return 
NS.Arrow.
 and 
BOTTOMLEFT
"Interface\\AddOns\\ForeverGuide
:ClearAllPoints()
back
"RegisterForDrag","LeftButton")
,"SetTextColor",
:SetSize(
grip
)=="string"and 
,0.
",run("
colour(
refresh
Minimap
"TOPRIGHT"
,nil
NS.Planner
NS.db.minimap.
head
("PLAYER_REGEN_DISABLED",
("PLAYER_REGEN_ENABLED",
 or 
,"StopMovingOrSizing")
:Hide()
BACKGROUND")
edge(f,
","
"CENTER"
,"EnableMouse",free)
db.scale
 isPoint(p
SetTexture
tracker
if 
 M.
,"SetFrameLevel",
GameFontHighlight
NS.
f,"
not 
then
`
`!NS=ForeverGuideNS
`Y`]`&Text`7loadstring`7`_`]compiling`'
`!UI,State=`]UI,`]State
`!call,num,run,after,floor=`)call,`)num,`)run,State.after,math.floor
`!M={}
`]UIFrame.UI=M
`!`" `Ct,r,g,b,a)(t.SetColorTexture`Mt.`W)(t,r,g,b,a)`-
`!`" font(o)
`Y`\`7o.SetFontObject`/
o:SetFontObject(`\)
else
`(o,"SetFont",STANDARD_TEXT_FONT or"Fonts\\FRIZQT__.TTF",12,"")
`-
`-
M.font=font
`!`" words(parent,justify)
`!fs=parent:CreateFontString(nil,"OVERLAY")
font(fs)
`(fs,"SetJustifyH",justify or"LEFT")
`(fs,"SetWordWrap",`0)
`(fs,"SetNonSpaceWrap",`0)
`(fs`=0.95`A92`A84)
`5fs
`-
M.words=words
`!`" hover(b)
b`#OnEnter",`)enter)
b`#OnLeave",`)leave)
`-
`!`" `2(parent,text,word,tip,arg)
`!b=`*Button"`G,parent)
`!`;=b`$`P
`;`.
`Ytext`/
`C`;`A24`A16`A06`A95)
b.text=words(b,`S)
b.text`%`S)
b.text:SetText(text)
`-
b.word,b.tip,b.arg=word,tip,arg
b`#OnClick",`)clicked)
hover(b)
`5b,`;
`-
M.`2=`2
`"`Zrow()
`!r,`;=`2(`)`&.child,"")
r.`;=`;
`)pool[#`)pool+1]=r
`5r
`-
`!`" `Qat,to,wide)
`!t=f`$BORDER")
`Ct`A42`A33`A18,1)
t`%at)
t`%to)
`Ywide`/ t:SetHeight(1)else t:SetWidth(1)`-
`-
`"`Zwindow(name)
`!f=`*Frame",name,UIParent)
f`O
`(`^SetClampedToScreen",`0)
f.`;=f`$`P
f.`;`.
`Cf.`;`A07`A05`A04,1)
`Q`3,`F,`0)
`Q"`8`R`1",`0)
`Q`3,"`8")
`Q`F,"`1")
`5f
`-
`!`" `X()
`!f=M.window("ForeverGuideTracker")
`(`^SetMovable",`0)
`(`^SetResizable",`0)
`Yf.SetResizeBounds`/
f:SetResizeBounds(250,200,560,640)
else
`(`^SetMinResize",250,200)
`(`^SetMaxResize",560,640)
`-
`(`^SetDontSavePosition",`0)
`!`J=`*Frame"`G,f)
`J`%`3)
`J`%`F)
`!`;=`J`$`P
`;`.
`C`;`A36`A08`A08`A9)
`(`J,`<
`J`#OnDragStart`BdragStart"))
`J`#OnDragStop`BdragStop"))
f.`J=`J
f.title=words(`J)
f.title`%`3,10,-6)
`(f.title`=1`A91`A64)
f.step=words(`J)
f.step`%`3,f.title,"`8",0,-2)
`(f.step`=0.77`A71`A59)
`!x=`2(`J,"x`Rhide`RHide the guide. /fg`Mthe minimap `2 brings it `;.")
x`>24,20)
x`%`F,-8,-5)
`!body=`*ScrollFrame"`G,f)
f.body,f.child=body,`*Frame"`G,body)
body:SetScrollChild(f.child)
`(body,"EnableMouseWheel",`0)
body`#OnMouseWheel",`"(_,delta)`)scrollBy(-40*delta)`-)
`!more=`2(`^"`G,"The mouse wheel scrolls too.")
more`%"`8",10,36)
more`%"`1",-10,36)
more:SetHeight(18)
more`#OnClick",`"()`)scrollBy(`)scroll<`)far`7150 or-`)far)`-)
more`O
f.more=more
`!bar={
`2(`^Back`Rundo`RTakes the last change `;."),
`2(`^Done`Rdone`RTicks this task by hand."),
`2(`^Skip`Rskip`RLeaves this task for later. It waits under Behind you."),
`2(`^List`Rpage`RThe whole guide, step by step.`Rsteps"),
(`2(`^Menu`Rpage`RGuides, options`7help.`Rmenu")),
}
f.bar=bar
`!`?=`*Button"`G,f)
`?`>10,10)
`?`%"`1")
`(`?`[(`(`^GetFrameLevel")or 1)+10)
`!corner=`?`$OVERLAY")
corner`.
corner:`W(`9\\media\\`?")
`?.tip="Drag to make the window bigger`Msmaller."
`?`#OnMouseDown`BsizeStart"))
`?`#OnMouseUp`BsizeStop"))
hover(`?)
f.`?=`?
`)`&=f
`)light=f`$OVERLAY")
`C`)light`A88`A72`A35`A25)
`)light`O
`-
`!`" mini()
`,`E`'
`!b=`*Button`RForeverGuide`EButton",`E)
b`>31,31)
`(b,"SetFrameStrata`RMEDIUM")
`(b`[8)
`!icon=b`$ARTWORK")
icon`.
icon:`W(`9\\media\\minimap")
`(b,"RegisterForClicks`RLeftButtonUp`RRightButtonUp")
`(b,`<
b`#OnClick",`"(_,which)`]safe(`)act,which=="RightButton"and"menu"or"toggle")`-)
b`#OnDragStart`BminiDrag"))
b`#OnDragStop",`"(self)self`#OnUpdate"`G)`-)
hover(b)
b.tip="mini"
`)mini=b
`-
`"`Zsave(f,key)
`!point,_,to,x,y=f:GetPoint(1)
`Ytype(point`@num(x,0,0)and num(y,0,0)`a
`+[key]={point,type(to`@to`Mpoint,x,y}
`-
`-
`!POINTS=" TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT `8 BOTTOM `1 "
`!`"`V)`5type(p`@POINTS:find(" ".. p .." ",1,`0)`-
`"`Zput(f,key)
`!p=`+[key]
`Ytype(p)~="table"or not`V[1])or not`V[2])`a `5false `-
`!x,y=num(p[3],-9000,9000),num(p[4],-9000,9000)
`,x`M`_y`/ `5false `-
f`:
f`%p[1],UIParent,p[2],x,y)
`5`0
`-
`"`ZdragStart()
`Y`]db.lock~=`0`/ `(`)`&,"StartMoving")`-
`-
`"`ZdragStop()
`(`)`&`N
M.save(`)`&,"at")
`-
`"`ZsizeStart()
`!f=`)`&
f`#OnSizeChanged`Bsized"))
`(`^StartSizing`R`1")
`-
`"`Zsized()
`!s,f=`+,`)`&
s.w,s.h=floor(f:GetWidth()+0.5),floor(f:GetHeight()+0.5)
s.w,s.h=`)size()
`)`D()
`-
`"`ZsizeStop()
`!f=`)`&
`(f`N
f`#OnSizeChanged"`G)
M.sized()
M.save(`^at")
f`>`)size())
`-
`"`Zfade(now)
`)`&:SetAlpha(`)`4`7State.combat()and 0.3`M1)
`,now`7`)`4`/ after(0.1,`"()`)fade(`0)`-)`-
`-
`!`" fading(on)
`Yon`7`_`)`4`/
`)`4=run("fade")
`]on`K`)`4)
`]on`L`)`4)
else`,on`7`)`4`/
`]off`K`)`4)
`]off`L`)`4)
`)`4=nil
`-
M.fade(`0)
`-
`"`Zapply()
`!db=`]db
`U=num(`U`A8,1.4,1)
`!free,`&=db.lock~=`0,`)`&
`,`&`'
`&:SetScale(`U)
`&`>`)size())
`,M.put(`&,"at")`a
`&`:
`&`%`3,UIParent,`3,20,-150)
`-
`(`&.`;,"SetAlpha",num(db.opacity,0,1`A9))
`(`&`T
`(`&.`J`T;
(free`7`&.`?.Show`M`&.`?.Hide)(`&.`?)
fading(db.fade==`0`7`)shown==`0)
`Y`)list`/ `)list:SetScale(`U)`-
`-
`"`Zplace()
`!b,map=`)mini,`E
`,b`'
`!a=num(`Iangle,-720,720,200)*math.pi/180
`!r=num(map:GetWidth(),50,500,140)/2+10
b`:
b`%`S,map,`S,r*math.cos(a),r*math.sin(a));
(`Ihide==`0`7b.Hide`Mb.Show)(b)
`-
`!`" miniMoved()
`!x,y=GetCursorPosition()
`!s,cx,cy=`E:GetEffectiveScale(),`E:GetCenter()
`,x`M`_cx`M`_s`Ms<=0`'
`Iangle=floor(math.atan2(y/s-cy,x/s-cx)*180/math.pi+0.5)%360
M.place()
`-
`"`ZminiDrag(b)b`#OnUpdate",miniMoved)`-
`"`Zshow(on)
`!`&=`)`&
`+.hide=`_on
`,on`/
`,`)shown`'
`)shown,`)told,`)spot,`)card=nil`G`G`G
State.listen(nil)
`Y`H`/
`H.sleep()
`6onMove("`X")
`6show(false)
`-
`Y`)list`/ `)list`O`-
for _,r in ipairs(`)pool)do r.word,r.arg,r.tip=nil`G`G `-
fading(false)
`&`O
return
`-
`,`&`/
`X()
`&=`)`&
`-
`)shown=`0
`,`H`/ `]Loader.part("Planner")`-
`!L=`H
`YL`/
`,`)listens`/
`)listens=`0
L.listen(`)heard)
`-
`)seen=L.change
`6show(`0)
`6onMove("`X",8,`)moved)
`Ytype(`+.arrow)=="table"`a
`6anchor("TOP",0,-120)
M.put(`6`&,"arrow")
`-
L.start()
`-
State.listen(`)`D)
`&:Show()
M.apply()
`)`D()
`,`]Progress.current()`a
after(3,`)`D)
after(12,`)`D)
`-
`-
`"`Zstart()
`Y`)began`'
`)began=`0
`]Progress.onChange(`)`D)
mini()
M.apply()
M.place()
`Y`+.hide~=`0`/`Zshow(`0)`-
`-
]==]
