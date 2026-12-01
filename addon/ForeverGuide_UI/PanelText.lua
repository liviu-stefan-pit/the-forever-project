-- Generated from Panel.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.panelText = [==[
function does.
local 
function
 and 
end
return 
then 
NS.db.
UI.offset
planner()
 the 
: ".. onOff(
ForeverGuide
arrow
UI.
","page","
 in ipairs(
:SetPoint("TOPLEFT",
NS.
call(
ready(L)and L.
State.ask("
,nil,
level
,"command","
if 
guide
minimap
f:SetScript("
,"EnableMouse
toast(
or 
and
 pages.
dungeons
steps
true
not 
".. 
Arrow
out
UISpecialFrames
word
"},
Planner
opacity
"There is 
Marks.plates()
MenuUtil.CreateContextMenu
open
shown
 markers over people need
"Talk to somebody first
(arg)
:SetSize(
close
scale
","
,r.arg,r.tip
.title
apply()
button
char.tracker
colour
skipped
window
r.text:SetText(short(
 nameplates
"Put off until later
)or{})do
="table"
false
list
math.floor(
type(
page
"Choose a 
 then
State
"or"
nil
Marks
later
db.
 is 
:SetPoint("
ready
return
does
.frame
.show(
`
`"NS=`-NS
`:`3panelText`$loadstring`$`F`3compiling `'`&`%
`"UI,P,`p,T=`3UI,`3Progress,`3`p,`3R`Ie.T
`"call,num=`/call,`/num
`"M={}
`3UIPanel.UI=M
`"ROWS,WIDTH,TALL=14,350,32
`"TITLES={`D="The `;",menu="Menu",`;s=`n`;",zones="Your starting zone",`8s="Start at a `8",
behind="Behind you",`t=`f",help="Chat comm`As"}
`"`# `*
`:`F`3`M `'`3Loader.part("`M")`%
`&`3`M
`%
`"`# short(s,n)
s=`/plain(s):gsub("\n`Z ")
`"`S=s:gsub("|c%x%x%x%x%x%x%x%x`Z"):gsub("|r`Z")
if#`S<=n `'`&s `%
s=`S:sub(1,n-3)
s=s:match("^(.+)%s%S*$")`@s
`&s:gsub("[\128-\255]+$`Z").."..."
`%
`"`# onOff(v)`&v `A"on`qoff"`%
`"`# percent(v,default)`&`knum(v,0,2,default)*100+0.5).."%"`%
`"`ms={}
`#`Bmenu()
`"db=`3db
`y{
{"What should I play now?`Zsuggest`L
{`n`;`0`;s`L
{`nstarting zone`0zones`L
{"Start at a `8`0`8s`L
{"Dungeon `D`,`3char.`C),"`C"`7"Dungeon quests in`+`;.`L
{"Behind you`0behind`ZWhat you `b.`L
{`f`0`t`ZWhat was too hard,`$when it comes back.`L
{"What to do at this person?`Zhere"`7`U.`L
{"Show`+nearest task`Znext`L
{"`H`,`u`.),"`.`L
{"Mark NPCs`,`umarks~=`i),"marks"`7"A small marker over`+people`$monsters of`+step. Where`+game draws a nameplate, `Fin `C.`L
`3`s`$`3`P~=`r `A{"Fri`%ly`e`,`3`P),"plates",`F`3`P,"The game's setting. The`T it."}
or{"Fri`%ly`e: see`+game's options"`7`r,"The`T them.`L
{`/`.Free `A"Drag`+`., `'click here`qMove`+`.`Zmove`.`L
{"Lock`+`c: "..(`ulock `A"yes`qno"),"lock"`7"Locked, it can`Fbe moved `@resized.`L
{"Window size: `Gpercent(`u`Y,1),"`Y`L
{"Background: `Gpercent(`u`N,0.9),"`N`L
{"Fade in a fight`,`ufade==`E),"fade`L
{"Put new ranks on my action bars`,`uranks~=`i),"ranks"`7"At a trainer, a higher rank takes`+place of`+old one.`L
{"Minimap `^: "..(`u`<.hide==`E `A"hidden`q`S"),"`<"`7"/fg shows`$hides`+`c too.`L
{"Put everything back in its place`Zreset"`7"Place`$size of`+`c,`+`.`$the `< `^.`L
{"Undo`+last change`Zundo`L
{"Say`+current task in chat"`9status`L
{"Say memory`$speed in chat"`9perf`L
{"Measure speed`,`3Perf`$`3Perf.on),"measure`L
{"Chat comm`As`0help`L
{"Hide`+`;`Zhide`L
}
`%
`#`B`;s()
`"`I={}
f`@k,o`1`6options"`g
`I[k]={o`\ .."  `Go.`8s[1].."-`Go.`8s[2]..(o.current `A"  (you are here)"`@o.best `A"  (fits you)`q"),
"`;",o.`;}
`%
`&`I
`%
`#`Bzones()
`"`I={{"Let `- find `I"`9start auto"}}
f`@_,id`1`3data.order)do
`:`3data.chains[id]`'`I[#`I+1]={`3data.packs[id][1]`9start `Gid:match("^%a+")}`%
`%
`&`I
`%
`#`B`8s()
`"`I={}
f`@`8=1,(`3data.top `@40)-1 do `I[`8]={"Level `G`8`9`8 `G`8}`%
`&`I
`%
`#`Bbehind()
`"L,`I=`*,{}
f`@k,row`1L`$L.behind(40`g
`I[k]={`/left(row),"go",row,"Go back f`@it, `'for`+rest you `b."}
`%
`I[1]=`I[1]or{"Nothing`vbehind you."}
`&`I
`%
`#`B`t()
`"L,`I=`*,{}
f`@k,p`1L`$L.postponed(`g
`I[k]={"Level `Gp.`8 ..": `Gp.name,"go",p.quest,"It comes back by itself. Click to do it now anyway."}
`%
`I[1]=`I[1]or{"Nothing`vput off."}
`&`I
`%
`#`Bhelp()
`"`I={}
f`@k,c`1`3Comm`As.`j`$`3Comm`As.`j(`g
`I[k]={c[1].."  |cffc4b496`Gc[2].."|r"`7`r,c[1].."\n`Gc[2]}
`%
`&`I
`%
`"STATES={now="now",can="can be done now",done="done",na="`Fneeded",passed="no longer needed",`b="`b",
blocked="needs a quest first",`R=""}
`"COLOURS={now={1,0.91,0.64},can={0.95,0.92,0.84},done={0.36,0.75,0.45},`b={0.88,0.58,0.23},
`t={0.49,0.7,0.88}}
`"`# make()
`"f=`/`c("`-List")
`4f,"SetFrameStrata`ZHIGH")
`4f`>",`E)
`4f`>Wheel",`E)
f`WWIDTH,ROWS*TALL+74)
f:SetScale(`(`Y)
`=OnMouseWheel",`#(_,delta)`3safe(`/act,"scroll",-3*delta)`%)
`=OnHide",`#()`/`R=`r `%)
f`\=`/`Ks(f)
f`\`210,-10)
f`\:SetWidth(WIDTH-20)
f.rows={}
f`@k=1,ROWS do
`"y= -38-(k-1)*TALL
`"r=`/`^(f,"")
r`236,y)
r`WWIDTH-46,TALL-2)
r.text:SetWidth(WIDTH-56)
`4r.text,"SetJustifyH`ZLEFT")
`"c,mark=`/`^(f`7"tick")
c`210,y-4)
c`W22,22)
r.check,r.mark,f.rows[k]=c,mark,r
`%
`"x=10
f`@_,b`1{{"Up`Zscroll",-ROWS,48},{"Down`Zscroll",ROWS,52},{"Where I am`0`D",94},{"Menu`0menu",56},
{"Close`Z`X"`760}})do
`"e=`/`^(f,b[1],b[2]`7b[3])
e`Wb[4],24)
e`wBOTTOMLEFT",x,8)
x=x+b[4]+5
`%
`:`l`J)=`h`'`J[#`J+1]="`-List"`%
`/`j=f
`&f
`%
`"`# anchor(f)
f:ClearAllPoints()
`"right,wide=`4`/frame,"GetRight"),`4UIParent,"GetWidth")
`:`lright)=="number"`A `lwide)=="number"`A wide/`(`Y-right<WIDTH+10`o
f`wTOPRIGHT",`/frame,"TOPLEFT",-6,0)
else
f`2`/frame,"TOPRIGHT",6,0)
`%
`%
`# M.`m(name)
`"f,L=`/`j `@make(),`*
`"`D=(name `@`/`R)=="`D"
`:name`o
`/`R,`)=name,0
`:`D`$L`o
`"_,`S=L.at()
`)=(`S `@1)-4
`%
anchor(f)
f:Show()
`4f,"Raise")
`%
name=`/`R
`"`j=`F`D`$`ms[name]()`@`r
`"n=`j `A#`j `@L`$L.count()`@0
`)=math.max(0,math.min(`),n-ROWS))
`"to=math.min(ROWS,n-`))
`"got=`D`$to>0`$L.rows(`)+1,`)+to,{})
`:got`$`Fgot[to*3-2]`'to=0 `%
f`\:SetText((`D`$P.r`Ie()`A P.r`Ie()`\ `@TITLES[name])
..(n>ROWS `A("  %d-%d of %d"):format(`)+1,`)+to,n)or""))
f`@k=1,ROWS do
`"r,`a=f.rows[k],COLOURS.can
`"c=r.check
r.`K`[,c.arg=`r`7`r,`r;
(k<=to`$r.Show `@r.Hide)(r);
(k<=to`$`D`$c.Show `@c.Hide)(c)
`:k<=to`$`D`o
`"t,st,x=got[k*3-2],got[k*3-1],got[k*3]
`"`K=st=="`t"`A"`8 `Gx `@STATES[st]
`"m=st=="blocked"`A P.inner.meta(x)
`:m`$m[3]`'`K="needs `Gm[3]`%
`dt[T.TEXT],72-#`K).."  |cffc4b496`G`K .."|r")
r.`K`[="go",t,t
c.arg=t
r.mark:SetTexture("Interface\\AddOns\\`-\\media\\"..(st=="done"`A"here`qbox"))
`a=COLOURS[st]`@`a
else`:k<=to`o
`"it=`j[`)+k]
`dit[1],76))
r.`K`[=it[2],it[3],it[4]
`%
`4r.text,"SetTextColor",`a[1],`a[2],`a[3])
`%
`%
`# M.menu(owner)
`:`lMenuUtil)~`h`@`l`Q)~="`#"`'`&`/act("`m`Zmenu")`%
`"lines,act=`ms.menu(),`/clicked
`Q(owner `@UIParent,`#(_,root)
`4root,"CreateTitle`Z`-")
f`@_,it`1lines)do
`"what={`K=it[2],arg=it[3]}
`4root,"CreateButton",it[1],`#()act(what)`%)
`%
`%)
`%
`# M.hint(t)
`:`lt)=`h`'`&`/plain(t[T.TEXT]).."\nClick: go there. The box: tick `@untick it by h`A."`%
`"L=`3`M
`"t=L`$`/`S`$L.current()
`y"`-"..(t `A"\n`G`/plain(L.name(t))or"").."\nLeft click: show `@hide`+`;\nRight click: menu\nDrag: move this `^"
`%
`"`z={}
`"`# `x(L)`&L`$P.`x`$P.r`Ie()`%
`"`# `R()
`:`F`/`S `'`/show(`E)`%
`%
`"`# `X()
`:`/`j `'`/`j:Hide()`%
`%
`!toggle()`/show(`F`/`S)`%
`!hide()`/show(`i)`%
`!`m`V
`R()
M.`m`V
`%
`z.`X=`X
`!scroll(by)`)=`)+by `%
`!menu()M.menu(`/mini)`%
`!done()
`"L=`*
`:not(`5tick())`'`/`?`Ono task to tick.")`%
`%
`!skip()
`"L=`*
`:`5skip()`'`&`%
`"held=L`$select(2,L.current())
`/`?held `A"This one`vdone. Close`+`c `@walk on."or`Onothing to skip.")
`%
`!undo()
`"L=`*
`/told=`r
`:not(`5undo())`'`/`?`Onothing to take back.")`%
`%
`!stop()
`"L=`*
`:L `'L.stop()`%
`%
`!go`V
`"L=`*
`:not(`5go`V)`'`/`?"That one`vdone al`x.")`%
`%
`!tick`V
`"L=`*
`:arg`$`x(L)`'L.tick(arg,P.status`V~="done")`%
`%
`!next()
`R()
`(`.=`E
`:`3`M `'`3`M.start()`%
`:`3`H `'`3`H`|)`%
`X()
`%
`!here()
`"L=`*
`R()
`/`?`5talk()`A"It`vwritten in`+`c."or`U.")
`%
`!yes()`6accept")`%
`!no()`6decline")`%
`!suggest()
`R()
`:`p.off `'`&`%
`"s=`6check",`E)
`:`Fs `'`&`/`?"You are where you should be.")`%
`p.seen=`E
`6fill",s)
`X()
`%
`!`;(id)
`:`6choose",id)`'`X()else `/`?"This character can`Ffollow that `;.")`%
`%
`!comm`A(line)
`3runComm`A(line)
`X()
`%
`!`C()`3runComm`A("`C "..(`3char.`C `A"off`qon"))`%
`!measure()`3runComm`A("perf "..(`3Perf`$`3Perf.on `A"off`qon"))`%
`!known()`3`_.known=`E `%
`!reload()
`:ReloadUI `'ReloadUI()`%
`%
`!noreload()`3Loader.reloadFor=`r `%
`!ranks()`(ranks=`(ranks==`i `%
`!notrain()`3char.trained.hid=`p.`8()`%
`!`.()
`(`.=`F`(`.
`:`3`H `'`3`H`|)`%
`%
`!move`.()
`R()
`"A=`3`H
`:A `'A`|)`%
`"f=A`$`(`.`$A`{
`:`Ff `'`&`/`?`Ono `. on`+screen now.")`%
`/`.Free=`F`/`.Free
`4f,"SetMovable",`E)
`4f,"SetClampedToScreen",`E)
`4f,"SetDontSavePosition",`E)
`4f`>",`/`.Free)
`4f,"RegisterForDrag`ZLeftButton")
`=OnDragStart",`#(self)`4self,"StartMoving")`%)
`=OnDragStop",`#(self)
`4self,"StopMovingOrSizing")
`/save(self,"`.")
`%)
`%
`!lock()
`(lock=`(lock~=`E
`/`]
`%
`!`Y()
`"was,at=num(`(`Y,0.8,1.4,1),`3`_.at
`"to=`kwas*10+1.5)/10
`:to>1.4 `'to=0.8 `%
`(`Y=to
`:`lat)=`h`A num(at[3],0,0)`A num(at[4],0,0)`'at[3],at[4]=at[3]*was/to,at[4]*was/to `%
`/`]
`%
`!`N()
`"to=`knum(`(`N,0,1,0.9)*10+0.5)-2
`(`N=to<0`$1 `@to/10
`/`]
`%
`!fade()
`(fade=`(fade~=`E
`/`]
`%
`!marks()`(marks=`(marks==`i `%
`!mark()
`:`3`s `'`3`s.mute()`%
`%
`!plates(on)
`(platesAsked=`E
`:`F`3`s `'`&`%
`3`s.turn(on)
`:on`$`p.combat()`'`/`?"The`e come when`+fight`vover.")`%
`%
`!`<()
`(`<.hide=`(`<.hide~=`E
`/place()
`%
`!reset()
`"s,db=`3`_,`3db
s.at,s.w,s.h,s.`.=`r`7`r,`r
`u`Y,`u`N,`u`<.angle,`u`<.hide,`/`.Free=1`7200,`i,`r
`R()
`/`]
`/place()
`:`3`H`$`3`H`{`o
`3`H.anchor("TOP",0,-120)
`4`3`H`{`>",`i)
`%
`%
`# M.act(`K,arg)
`:`K=="bars"then
`3Trainer.`z`V
else`:`z[`K]then
`z[`K]`V
else
`y
`%
`/refresh()
`:`/`R`$`K~="`m"`'M.`m()`%
`%
]==]
