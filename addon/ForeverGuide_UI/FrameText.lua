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
end
"BOTTOMRIGHT"
 then
:SetAllPoints()
"BOTTOMLEFT"
"TOPLEFT"
true
button
return 
fought
:SetSize(
NS.Arrow.
 and 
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
",run("
refresh
Minimap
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
,nil
"CENTER"
,"EnableMouse",free)
db.scale
words
","
if 
 M.
 isPoint(p
tracker
NS.
f,"
not 
then
`
`!NS=ForeverGuideNS
`Y`]`&Text`9loadstring`9`_`]compiling`'
`!UI,State=`]UI,`]State
`!call,num,run,after,floor=`*call,`*num,`*run,State.after,math.floor
`!M={}
`]UIFrame.UI=M
`!`" `?t,r,g,b,a)(t.SetColorTexture`Nt.SetTexture)(t,r,g,b,a)`-
`!`" font(o)
`YGameFontHighlight`9o.SetFontObject`/
o:SetFontObject(GameFontHighlight)
else
`(o,"SetFont",STANDARD_TEXT_FONT or"Fonts\\FRIZQT__.TTF",12,"")
`-
`-
M.font=font
`!`" `W(parent,justify)
`!fs=parent:CreateFontString(nil,"OVERLAY")
font(fs)
`(fs,"SetJustifyH",justify or"LEFT")
`(fs,"SetWordWrap",`3)
`(fs,"SetNonSpaceWrap",`3)
`(fs`E`<95`<92`<84)
`5fs
`-
M.`W=`W
`!`" hover(b)
b`$OnEnter",`*enter)
b`$OnLeave",`*leave)
`-
`!`" `4(parent,text,word,tip,arg)
`!b=`)Button"`S,parent)
`!`>=b`#`Q
`>`0
`Ytext`/
`?`>`<24`<16`<06`<95)
b.text=`W(b,`T)
b.text`%`T)
b.text:SetText(text)
`-
b.word,b.tip,b.arg=word,tip,arg
b`$OnClick",`*clicked)
hover(b)
`5b,`>
`-
M.`4=`4
`"`Zrow()
`!r,`>=`4(`*`&.child,"")
r.`>=`>
`*pool[#`*pool+1]=r
`5r
`-
`"`ZnewMeter(k)
`!m=`)`C`*`&.child)
`!track=m`#BORDER")
track`%`1,22,2)
track`%`.,-4,2)
track`B4)
`?track`<2`<16`<12,1)
m.bar=m`#ARTWORK")
m.bar`%`1,22,2)
m.bar`B4)
m.box=m`#ARTWORK")
m.box`%`2,3,-4)
m.box`714,14)
m.count=`W(m,"RIGHT")
m.count`%`:,-4,-3)
`*meters[k]=m
`5m
`-
`!`" `Rat,to,wide)
`!t=f`#BORDER")
`?t`<42`<33`<18,1)
t`%at)
t`%to)
`Ywide`/ t`B1)else t:SetWidth(1)`-
`-
`"`Zwindow(name)
`!f=`)Frame",name,UIParent)
f`P
`(`^SetClampedToScreen",`3)
f.`>=f`#`Q
f.`>`0
`?f.`>`<07`<05`<04,1)
`R`2,`:,`3)
`R`1,`.,`3)
`R`2,`1)
`R`:,`.)
`5f
`-
`!`" `\()
`!f=M.window("ForeverGuideTracker")
`(`^SetMovable",`3)
`(`^SetResizable",`3)
`Yf.SetResizeBounds`/
f:SetResizeBounds(250,200,560,640)
else
`(`^SetMinResize",250,200)
`(`^SetMaxResize",560,640)
`-
`(`^SetDontSavePosition",`3)
`!`K=`)`Cf)
`K`%`2)
`K`%`:)
`!`>=`K`#`Q
`>`0
`?`>`<36`<08`<08`<9)
`(`K,`@
`K`$OnDragStart`FdragStart"))
`K`$OnDragStop`FdragStop"))
f.`K=`K
f.title=`W(`K)
f.title`%`2,10,-6)
`(f.title`E,1`<91`<64)
f.step=`W(`K)
f.step`%`2,f.title,`1,0,-2)
`(f.step`E`<77`<71`<59)
`!x=`4(`K,"x`Xhide`XHide the guide. /fg`Nthe minimap `4 brings it `>.")
x`724,20)
x`%`:,-8,-5)
`!body=`)Scroll`Cf)
f.body,f.child=body,`)`Cbody)
body:SetScrollChild(f.child)
`(body,"EnableMouseWheel",`3)
body`$OnMouseWheel",`"(_,delta)`*scrollBy(-40*delta)`-)
`!more=`4(`^"`S,"The mouse wheel scrolls too.")
more`%`1,10,36)
more`%`.,-10,36)
more`B18)
more`$OnClick",`"()`*scrollBy(`*scroll<`*far`9150 or-`*far)`-)
more`P
f.more=more
`!bar={
`4(`^Back`Xundo`XTakes the last change `>."),
`4(`^Done`Xdone`XTicks this task by hand."),
`4(`^Skip`Xskip`XLeaves this task for later. It waits under Behind you."),
`4(`^List`Xpage`XThe whole guide, step by step.`Xsteps"),
(`4(`^Menu`Xpage`XGuides, options`9help.`Xmenu")),
}
f.bar=bar
`!`A=`)Button"`S,f)
`A`710,10)
`A`%`.)
`(`A,"SetFrameLevel",(`(`^GetFrameLevel")or 1)+10)
`!corner=`A`#OVERLAY")
corner`0
corner:SetTexture(`;\\media\\`A")
`A.tip="Drag to make the window bigger`Nsmaller."
`A`$OnMouseDown`FsizeStart"))
`A`$OnMouseUp`FsizeStop"))
hover(`A)
f.`A=`A
`*`&=f
`*light=f`#OVERLAY")
`?`*light`<88`<72`<35`<25)
`*light`P
`-
`!`" mini()
`,`H`'
`!b=`)Button`XForeverGuide`HButton",`H)
b`731,31)
`(b,"SetFrameStrata`XMEDIUM")
`(b,"SetFrameLevel",8)
`!icon=b`#ARTWORK")
icon`0
icon:SetTexture(`;\\media\\icon")
`(b,"RegisterForClicks`XLeftButtonUp`XRightButtonUp")
`(b,`@
b`$OnClick",`"(_,which)`]safe(`*act,which=="RightButton"and"menu"or"toggle")`-)
b`$OnDragStart`FminiDrag"))
b`$OnDragStop",`"(self)self`$OnUpdate"`S)`-)
hover(b)
b.tip="mini"
`*mini=b
`-
`"`Zsave(f,key)
`!point,_,to,x,y=f:GetPoint(1)
`Ytype(point`Dnum(x,0,0)and num(y,0,0)`a
`+[key]={point,type(to`Dto`Npoint,x,y}
`-
`-
`!POINTS=" TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT BOTTOMLEFT BOTTOM BOTTOMRIGHT "
`!`"`[)`5type(p`DPOINTS:find(" ".. p .." ",1,`3)`-
`"`Zput(f,key)
`!p=`+[key]
`Ytype(p)~="table"or not`[[1])or not`[[2])`a `5false `-
`!x,y=num(p[3],-9000,9000),num(p[4],-9000,9000)
`,x`N`_y`/ `5false `-
f`=
f`%p[1],UIParent,p[2],x,y)
`5`3
`-
`"`ZdragStart()
`Y`]db.lock~=`3`/ `(`*`&,"StartMoving")`-
`-
`"`ZdragStop()
`(`*`&`O
M.save(`*`&,"at")
`-
`"`ZsizeStart()
`!f=`*`&
f`$OnSizeChanged`Fsized"))
`(`^StartSizing",`.)
`-
`"`Zsized()
`!s,f=`+,`*`&
s.w,s.h=floor(f:GetWidth()+0.5),floor(f:GetHeight()+0.5)
s.w,s.h=`*size()
`*`G()
`-
`"`ZsizeStop()
`!f=`*`&
`(f`O
f`$OnSizeChanged"`S)
M.sized()
M.save(`^at")
f`7`*size())
`-
`"`Zfade(now)
`*`&:SetAlpha(`*`6`9State.combat()and 0.3`N1)
`,now`9`*`6`/ after(0.1,`"()`*fade(`3)`-)`-
`-
`!`" fading(on)
`Yon`9`_`*`6`/
`*`6=run("fade")
`]on`L`*`6)
`]on`M`*`6)
else`,on`9`*`6`/
`]off`L`*`6)
`]off`M`*`6)
`*`6=nil
`-
M.fade(`3)
`-
`"`Zapply()
`!db=`]db
`V=num(`V`<8,1.4,1)
`!free,`&=db.lock~=`3,`*`&
`,`&`'
`&:SetScale(`V)
`&`7`*size())
`,M.put(`&,"at")`a
`&`=
`&`%`2,UIParent,`2,20,-150)
`-
`(`&.`>,"SetAlpha",num(db.opacity,0,1`<9))
`(`&`U
`(`&.`K`U;
(free`9`&.`A.Show`N`&.`A.Hide)(`&.`A)
fading(db.fade==`3`9`*shown==`3)
`Y`*list`/ `*list:SetScale(`V)`-
`-
`"`Zplace()
`!b,map=`*mini,`H
`,b`'
`!a=num(`Jangle,-720,720,200)*math.pi/180
`!r=num(map:GetWidth(),50,500,140)/2+10
b`=
b`%`T,map,`T,r*math.cos(a),r*math.sin(a));
(`Jhide==`3`9b.Hide`Nb.Show)(b)
`-
`!`" miniMoved()
`!x,y=GetCursorPosition()
`!s,cx,cy=`H:GetEffectiveScale(),`H:GetCenter()
`,x`N`_cx`N`_s`Ns<=0`'
`Jangle=floor(math.atan2(y/s-cy,x/s-cx)*180/math.pi+0.5)%360
M.place()
`-
`"`ZminiDrag(b)b`$OnUpdate",miniMoved)`-
`"`Zshow(on)
`!`&=`*`&
`+.hide=`_on
`,on`/
`,`*shown`'
`*shown,`*told,`*spot,`*card=nil`S`S`S
`Y`*goals`/ `*watch(nil)`-
State.listen(nil)
`Y`I`/
`I.sleep()
`8onMove("`\")
`8show(false)
`-
`Y`*list`/ `*list`P`-
for _,r in ipairs(`*pool)do r.word,r.arg,r.tip=nil`S`S `-
fading(false)
`&`P
return
`-
`,`&`/
`\()
`&=`*`&
`-
`*shown=`3
`,`I`/ `]Loader.part("Planner")`-
`!L=`I
`YL`/
`,`*listens`/
`*listens=`3
L.listen(`*heard)
`-
`*seen=L.change
`8show(`3)
`8onMove("`\",8,`*moved)
`Ytype(`+.arrow)=="table"`a
`8anchor("TOP",0,-120)
M.put(`8`&,"arrow")
`-
L.start()
`-
State.listen(`*`G)
`&:Show()
M.apply()
`*`G()
`,`]Progress.current()`a
after(3,`*`G)
after(12,`*`G)
`-
`-
`"`Zstart()
`Y`*began`'
`*began=`3
`]Progress.onChange(`*`G)
mini()
M.apply()
M.place()
`Y`+.hide~=`3`/`Zshow(`3)`-
`-
]==]
