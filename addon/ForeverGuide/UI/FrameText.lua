-- Generated from Frame.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.frameText = [==[
:CreateTexture(nil,"
function
local 
:SetPoint(
:SetScript("
call(
then return end
frame
"TOPLEFT"
CreateFrame("
NS.char.tracker
UI.
if not 
:SetAllPoints()
end
,"SetAlpha",opacity
 then
"BOTTOMRIGHT"
true
 and 
"BOTTOMLEFT"
head
"RegisterForDrag","LeftButton")
back
colour(
return 
 in ipairs(
:ClearAllPoints()
:SetHeight(
,0.
NS.Arrow
,"StopMovingOrSizing")
track
",nil,
fought
",run("
:SetSize(
ARTWORK")
"RegisterForClicks","LeftButtonUp",
 or 
"TOPRIGHT"
BACKGROUND
"Interface\\AddOns\\ForeverGuide
,"SetFrameLevel",
:Hide()
edges
refresh
OVERLAY")
S.RegisterCanvasLayoutCategory
grip
)=="string"and 
,"EnableMouse",
,"SetTextColor"
NS.
:SetWidth(
button
if 
not 
nil
then
opacity
`
`#NS=ForeverGuideNS
`Y`V`(Text`4loadstring`4`Z`Vcompiling `'
`#UI,State=`VUI,`VState
`#call,num,run,after,floor=`,call,`,num,`,run,State.after,math.floor
`#M={}
`VUIFrame.UI=M
`#`" `9t,r,g,b,a)(t.SetColorTexture`Ht.SetTexture)(t,r,g,b,a)`/
`#`" font(o)
`YGameFontHighlight`4o.SetFontObject`1
o:SetFontObject(GameFontHighlight)
else
`&o,"SetFont",STANDARD_TEXT_FONT or"Fonts\\FRIZQT__.TTF",12,"")
`/
`/
M.font=font
`#`" words(parent,justify)
`#fs=parent:CreateFontString(`[,"`P
font(fs)
`&fs,"SetJustifyH",justify or"LEFT")
`&fs,"SetWordWrap",`3)
`&fs,"SetNonSpaceWrap",`3)
`&fs`U`>95`>92`>84)
`:fs
`/
M.words=words
`#SIDES={{`),`I,`3},{`5,`2,`3},{`),`5},{`I,`2}}
`#`" `N(f,r,g,b,a)
`-f.`N`1
f.`N={}
for k,p`;SIDES)do
`#t=f`!BORDER")
t`$p[1])
t`$p[2])
`Yp[3]`\ t`=1)else t`W1)`/
f.`N[k]=t
`/
`/
for _,t`;f.`N)do
`9t,r,g,b,a`H1)
t:Show()
`/
`/
M.`N=`N
`#`" rim(f,on)
`-f.rim`4`Zon `'
`-f.rim`1
f.rim=f`!`J`B-8)
f.rim`.
`9f.rim`>55`>43`>22`>9)
`#`8=f.`8
`Y`8`1
`8`<
`8`$`),1,-1)
`8`$`2,-1,1)
`/
`/
(on`4f.rim.Show`Hf.rim.Hide)(f.rim)
`/
M.rim=rim
`#`" hover(b)
b`%OnEnter",`,enter)
b`%OnLeave",`,leave)
`/
`#`" `X(parent,text,word,tip,arg)
`#b=`*Button`Bparent)
`#`8=b`!`J")
`8`.
b.`8=`8
`Ytext`1
b.text=words(b,"CENTER")
b.text`$"CENTER")
b.text:SetText(text)
`Ytext~=""`\
`9`8`>16`>11`>07,1)
rim(b,`3)
`/
`/
b.word,b.tip,b.arg=word,tip,arg
b`%OnClick",`,clicked)
hover(b)
`:b,`8
`/
M.`X=`X
`" M.row()
`#r,`8=`X(`,`(.child,"")
r.`8=`8
r.sign=r`!`F
r.sign`E16,16)
r.sign`$`),2,-1)
r.sign`M
`,pool[#`,pool+1]=r
`:r
`/
`" M.newMeter(k)
`#m=`*Frame`B`,`(.child)
m.count=words(m,"LEFT")
m.count`$`),8,-3)
m.`A=m`!`F
`9m.`A`>24`>18`>11,1)
m.`A`=3)
m.fill=m`!`P
m.fill`=3)
m.fill`$`),m.`A,`))
`,meters[k]=m
`:m
`/
`" M.panel(k)
`#child=`,`(.child
`#p=`*Frame`Bchild)
`&p`L`&child,"GetFrameLevel")or 1)
p.`8=p`!`J")
p.`8`.
rim(p,`3)
p.rail=p`!`F
p.rail`$`),1,-1)
p.rail`$`5,1,1)
p.rail`W3)
`,panels[k]=p
`:p
`/
`" M.window(name)
`#f=`*Frame",name,UIParent)
f`M
`&f,"SetClampedToScreen",`3)
f.`8=f`!`J")
f.`8`.
`9f.`8`>07`>05`>04`>96)
`N(f`>42`>33`>18,1)
`:f
`/
`#`" `Aer()
`#f=M.window("ForeverGuideTracker")
`&f,"SetMovable",`3)
`&f,"SetResizable",`3)
`Yf.SetResizeBounds`1
f:SetResizeBounds(250,200,560,640)
else
`&f,"SetMinResize",250,200)
`&f,"SetMaxResize",560,640)
`/
`&f,"SetDontSavePosition",`3)
`#`6=`*Button`Bf)
`6`$`))
`6`$`I)
`6.`8=`6`!`J")
`6.`8`.
`9`6.`8`>09`>065`>05`>94)
`N(`6`>42`>33`>18,1)
`#rail=`6`!`F
rail`$`),1,-1)
rail`$`5,1,1)
rail`W3)
`9rail`>77`>24`>2,1)
`6.rail=rail
f.`A=`6`!`F
f.`A`$`5,12,6)
f.`A`$`2,-10,6)
f.`A`=3)
`9f.`A`>24`>18`>11,1)
f.done=`6`!`P
f.done`$`),f.`A,`))
f.done`=3)
`9f.done`>88`>72`>35,1)
`&`6,`G"RightButtonUp")
`6`%OnClick",`"(_,which)`Vsafe(`,act,which=="RightButton"and"menu"or"fold")`/)
`6.tip="Drag: move the guide\nRight click: menu`4options"
hover(`6)
`&`6,`7
`6`%OnDragStart`DdragStart"))
`6`%OnDragStop`DdragStop"))
f.`6=`6
f.title=words(`6)
f.title`$`),12,-7)
`&f.title`U,1`>82,0)
f.step=words(`6)
f.step`$`),f.title,`5,0,-2)
`&f.step`U`>77`>71`>59)
`#fold,under=`X(`6,"-","fold","Fold the guide away,`Hopen it again.")
fold`E16,18)
fold`$`I,-8,-4)
fold.`8,f.fold=under,fold
`#bar={}
for k,b`;{{"Skip","skip","Leaves this task for later. It waits under Behind you.`B34,-64},
{"List","page","The whole guide, step by step.","steps",32,-28}})do
`#one,`8=`X(`6,b[1],b[2],b[3],b[4])
one`Eb[5],18)
one`$`I,b[6],-4)
one.`8,bar[k]=`8,one
`/
f.bar=bar
`#body=`*ScrollFrame`Bf)
f.body,f.child=body,`*Frame`Bbody)
body:SetScrollChild(f.child)
`&body,"EnableMouseWheel",`3)
body`%OnMouseWheel",`"(_,delta)`,scrollBy(-40*delta)`/)
`#more=`X(f,"`B"The mouse wheel scrolls too.")
more`$`5,10,6)
more`$`2,-10,6)
more`=18)
more`%OnClick",`"()`,scrollBy(`,scroll<`,far`4150 or-`,far)`/)
more`M
f.more=more
`#`R=`*Button`Bf)
`R`E10,10)
`R`$`2)
`&`R`L(`&f,"GetFrameLevel")or 1)+10)
`#corner=`R`!`P
corner`.
corner:SetTexture(`K\\media\\`R")
`R.tip="Drag to make the window bigger`Hsmaller."
`R`%OnMouseDown`DsizeStart"))
`R`%OnMouseUp`DsizeStop"))
hover(`R)
f.`R=`R
`,`(=f
`,light=f`!`P
`9`,light`>88`>72`>35`>25)
`,light`M
`/
`#`" mini()
`-Minimap `'
`#b=`*Button","ForeverGuideMinimapButton",Minimap)
b`E24,24)
`&b,"SetFrameStrata","MEDIUM")
`&b`L8)
`#icon=b`!`F
icon`.
icon:SetTexture(`K\\media\\icon")
`&b,`G"RightButtonUp")
`&b,`7
b`%OnClick",`"(_,which)`Vsafe(`,act,which=="RightButton"and"menu"or"toggle")`/)
b`%OnDragStart`DminiDrag"))
b`%OnDragStop",`"(self)self`%OnUpdate",`[)`/)
hover(b)
b.tip="mini"
`,mini=b
`/
`" M.save(f,key)
`#point,_,to,x,y=f:GetPoint(1)
`Ytype(point`Snum(x,0,0)and num(y,0,0)`\
`+[key]={point,type(to`Sto`Hpoint,x,y}
`/
`/
`#POINTS=" TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT BOTTOMLEFT BOTTOM BOTTOMRIGHT "
`#`" isPoint(p)`:type(p`SPOINTS:find(" ".. p .." ",1,`3)`/
`" M.put(f,key)
`#p=`+[key]
`Ytype(p)~="table"or `ZisPoint(p[1])or `ZisPoint(p[2])`\ `:false `/
`#x,y=num(p[3],-9000,9000),num(p[4],-9000,9000)
`-x`H`Zy`1 `:false `/
f`<
f`$p[1],UIParent,p[2],x,y)
`:`3
`/
`" M.dragStart()
`Y`Vdb.lock~=`3`1 `&`,`(,"StartMoving")`/
`/
`" M.dragStop()
`&`,`(`@
M.save(`,`(,"at")
`/
`" M.sizeStart()
`#f=`,`(
`,sizing=floor(f:GetHeight()+0.5)
f`%OnSizeChanged`Dsized"))
`&f,"StartSizing",`2)
`/
`" M.sized()
`#s,f=`+,`,`(
`#h=floor(f:GetHeight()+0.5)
s.w=floor(f:GetWidth()+0.5)
`Y`,sizing==`3 or(`,sizing`4math.abs(h-`,sizing)>2)`\ s.h,`,sizing=h,`3 `/
s.w,s.h=`,size()
`,`O()
`/
`" M.sizeStop()
`#f=`,`(
`&f`@
f`%OnSizeChanged",`[)
M.sized()
`,sizing=`[
M.save(f,"at")
f`W(`,size()))
`/
`" M.arrowDragStart(f)`&f,"StartMoving")`/
`" M.arrowDragStop(f)
`&f`@
M.save(f,"arrow")
`/
`#`" arrow()
`#f=`?`4`?.`(
`-f `'
`-f.dragged`1
f.dragged=`3
`&f,"SetMovable",`3)
`&f,"SetClampedToScreen",`3)
`&f,"SetDontSavePosition",`3)
`&f,`7
f`%OnDragStart`DarrowDragStart"))
f`%OnDragStop`DarrowDragStop"))
`/
`&f`T`Vdb.arrowLock~=`3)
`/
`" M.fold()
`+.fold=`Z`+.fold`H`[
`,`O()
`/
`" M.fade(now)
`,`(:SetAlpha(`,`C`4State.combat()and 0.3`H1)
`-now`4`,`C`1 after(0.1,`"()`,fade(`3)`/)`/
`/
`#`" fading(on)
`Yon`4`Z`,`C`1
`,`C=run("fade")
`Von("PLAYER_REGEN_DISABLED",`,`C)
`Von("PLAYER_REGEN_ENABLED",`,`C)
else`-on`4`,`C`1
`Voff("PLAYER_REGEN_DISABLED",`,`C)
`Voff("PLAYER_REGEN_ENABLED",`,`C)
`,`C=`[
`/
M.fade(`3)
`/
`" M.apply()
`#db=`Vdb
db.scale=num(db.scale`>8,1.4,1)
`#free,`(=db.lock~=`3,`,`(
arrow()
`-`( `'
`(:SetScale(db.scale)
`(`E`,size())
`-M.put(`(,"at")`\
`(`<
`(`$`),UIParent,`),20,-150)
`/
`#`]=num(db.`],0,1,0)
`&`(.`8`0)
for _,e`;`(.`N)do `&e`0)`/
`#`6=`(.`6
`&`6.`8`0>0`41`H0)
`&`6.rail`0>0`41`H0)
for _,e`;`6.`N)do `&e`0>0`41`H0)`/
`&`(`Tfree`4`]>0)
`&`(.`6`Tfree);
(free`4`(.`R.Show`H`(.`R.Hide)(`(.`R)
fading(db.fade==`3`4`,shown==`3)
`Y`,list`1 `,list:SetScale(db.scale)`/
`/
`" M.place()
`#b,map=`,mini,Minimap
`-b `'
`#a=num(`Vdb.minimap.angle,-720,720,200)*math.pi/180
`#r=num(map:GetWidth(),50,500,140)/2+10
b`<
b`$"CENTER",map,"CENTER",r*math.cos(a),r*math.sin(a));
(`Vdb.minimap.hide==`3`4b.Hide`Hb.Show)(b)
`/
`#`" miniMoved()
`#x,y=GetCursorPosition()
`#s,cx,cy=Minimap:GetEffectiveScale(),Minimap:GetCenter()
`-x`H`Zcx`H`Zs`Hs<=0 `'
`Vdb.minimap.angle=floor(math.atan2(y/s-cy,x/s-cx)*180/math.pi+0.5)%360
M.place()
`/
`" M.miniDrag(b)b`%OnUpdate",miniMoved)`/
`" M.show(on)
`#`(=`,`(
`+.hide=`Zon
`-on`1
`-`,shown `'
`,shown,`,told,`,spots,`,card=`[,`[,`[,`[
`Y`,goals`1 `,watch(`[)`/
`Y`VMarks`1 `VMarks.set(`[)`/
State.listen(`[)
`Y`VPlanner`1
`VPlanner.sleep()
`?.onMove("`Aer")
`?.show(false)
`/
`Y`,list`1 `,list`M`/
for _,r`;`,pool)do r.word,r.arg,r.tip=`[,`[,`[ `/
fading(false)
`(`M
return
`/
`-`(`1
`Aer()
`(=`,`(
`/
`,shown=`3
`#L=`VPlanner
`YL`1
`-`,listens`1
`,listens=`3
L.listen(`,heard)
`/
`,seen=L.change
`?.show(`3)
`?.onMove("`Aer",8,`,moved)
`Ytype(`+.arrow)=="table"`\
`?.anchor("TOP",0,-120)
M.put(`?.`(,"arrow")
`/
L.start()
`/
State.listen(`,`O)
`(:Show()
M.apply()
`,`O()
`-`VProgress.current()`\
after(3,`,`O)
after(12,`,`O)
`/
`/
`#`" settings()
`#S=Settings
`Ytype(S)~="table"or type(`Q)~="`""or type(S.RegisterAddOnCategory)~="`""`'
`#f=`*Frame")
f`M
f`%OnShow",`"()`Vsafe(`,options)`/)
`#ok,category=p`&`Q,f,"ForeverGuide")
`Yok`4category`1
p`&S.RegisterAddOnCategory,category)
`,canvas,`,category=f,category
`/
`/
`" M.start()
`Y`,began `'
`,began=`3
settings()
`VProgress.onChange(`,`O)
mini()
M.apply()
M.place()
`Y`+.hide~=`3`1 M.show(`3)`/
`/
]==]
