-- Generated from View.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.viewText = [==[
local 
","button","
 the
add("
 and 
function
end
items
route
,"title")
if 
ForeverGuide
:gsub("
 in ipairs(
or 
return
","
,nil,
edit:SetScript("
not 
guide
text
and
t[T.
UI.
then
,0.
steps
edit
.title
here
word
row
 .."
arrival
head
name
add(
NS.
card
column
or"")..
small"
 ".. 
State
plain
:SetSize(w
[1]
 you
later
style
width
Reload
 is 
:SetPoint("
ACTIONS]
link
spot
"):format(
:SetWidth(
Choose
meters
page
pool
quests
 screen
call(
content
floor
height(
meta[
 to 
.goals
nil
.. 
`
`!NS=`,NS
`+`GviewText`%loadstring`%`4`Gcompiling`#n `0 `'
`!UI,P,`M,T=`GUI,`GProgress,`G`M,`GRoute.T
`!call,`f,max=`9call,math.`f,math.max
`!M={}
`GUIView.UI=M
`!GOLD,GREEN,BLUE,MUTED,BRONZE="|cffffd24a`1|cff5dff6a`1|cff7eb3e0`1|cffc4b496`1|cffe0b85a"
`!STYLES={
title={1`;91`;64},`6={0.95`;92`;84},small={0.77`;71`;59},`D={0.88`;72`;35},
`?={0.36,1`;42`;08`;2`;1},`H={1`;91`;64`;3`;07`;07},`Y={0.49`;7`;88},
goal={0.95`;92`;84},button={0.95`;92`;84`;24`;16`;06},`A={0.95`;92`;84`;15`;11`;08},
}
`!`& colour(t,r,g,b,a)(t.SetColorTexture `/t.SetTexture)(t,r,g,b,a)`'
`!`& `Y()
`!`==CreateFrame("EditBox"`2`9frame)
`9`==`=
`d`=,"SetAutoFocus",false)
`9font(`=)
`!back=`=:CreateTexture(`k,"BACKGROUND")
back:SetAllPoints()
colour(back`;15`;2`;26,1)
`!all=`&(e)`de,"HighlightText")`'
`3OnTextChanged",`&(e)
`+e:GetText()~=e.url`#n e:SetText(e.url)`'
`')
`3OnEscapePressed",`&(e)e:ClearFocus()`')
`3OnEditFocusGained",all)
`3OnMouseUp",all)
`'
`!`& `S(r,`S,`@)
`!s=STYLES[`S]
`dr.`6,"SetTextColor",s`P,s[2],s[3])
`dr.`6,"SetJustifyH",`S=="button"`7"CENTER"or"LEFT")
`dr,"EnableMouse",`@~=`k `/r.tip~=`k)
colour(r.back,s[4]`/0,s[5]`/0,s[6]`/0,s[4]`7 0.95 `/0)
`+`S=="`Y"`:
`+`4`9`=`#n `Y()`'
`!`==`9`=
`=.url=P.h`7offURL()
`=:SetParent(r)
`=:SetAllPoints(r)
`=:SetText(`=.url)
`d`=,"SetCursorPosition",0)
`=:Show()
r.`Y=true
else`+r.`Y`#n
r.`Y=`k
`9`=:Hide()
`'
`'
`!`& upper(s)`0(s`-^%l",string.upper))`'
`!`& `N(s)
`0(s`-\226\134\146`1>")`-\226\154\161%s*`1")
`-`%catalog verified:false`1")`-Catalog has no role tips%. `1"))
`'
M.`N=`N
`!`& coloured(t,`b,`C)
`!s,`Es=`N(`8TEXT]),{}
`!first=`8`X`P
`+`C`#n
s=("\n"`ls)`-\n(%u[%a ]+:)`1\n"`lBRONZE`B%1|r"):sub(2)
else`+first `7(first`P=="A"`/first`P=="T")`:
s=s`-^([^%(:\n]+)",GREEN`B%1|r",1)
`'
f`/_,a`.`8`X)do
`!m=`b[a`P=="I"`7 a[4]`/a`P:find("[ATC]")`7 a[2]`/0]
`+m`%m[3]`: `Es[#`Es+1]=m[3]`'
`'
table.sort(`Es,`&(a,b)`0#a>#b `')
`!used="|"
f`/_,`E`.`Es)do
`+`4used:find(`E,1,true)`:
used=used `l`E`B|"
`!`D,rest=s:match("^(|c.-|r)(.*)$")
s=(`D `J(rest `/s):gsub(`E`-%p`1%%%0"),GOLD`B%0|r")
`'
`'
`0(s`-%(%d+%.?%d*, ?%d+%.?%d*%)",BLUE`B%0|r"))
`'
`& M.left(`A)
`0 `N(`A.`E)..(`A.ab`7oned `7" (ab`7oned)"`/`A.back `7" (fits`Q now)"`J MUTED`B `L`A.`<
..(`A.`<==1 `7" step"or" `<")..(`A.yards `7("  %d yd`[`A.yards)or"")
..(`A.minutes `7("  about %d min`[`A.minutes)`J(`A.`5 `7"  in`L`A.`5 `J"|r"
`'
`!HERE={"turnin`1H`7 in `?: `1`?`1accept`1Take `?: `1`?`1`R`1Later in`# `5 (now`Vfine too): `1`K,
"other`1Not on`# `): `1`K}
`!`& view()
`!L=`GPlanner
`!`(={title="`,",step="Horde 1-"..(`Gdata`%`Gdata.top `/50)}
`!`& `F`6,`S,`@,arg,n,tip,g)`([#`(+1]={`6,`S or"`6",`@,arg,n,tip,g}`'
`!`),s=P.`)(),`M.suggestion()
`!t,held,why
`+L`#n t,held,why=L.current()`'
`!coming,fight=P.loading()
`+fight`#n t=`k `'
`!meta=`Gdata.packs
`!mark=`GMarks`%`GMarks.set(`4`M.off`%`4held`%t,`),add)
`+`9told`#n
`F`9told`P,"`H")
`+`9told[2]`7 L`%L.change`#n `$Undo`"undo")`'
`'
`!away=`GLoader.reloadFor
`+away`#n
`F(`haway]`7 `haway]`Por"That `5").." was put away`isave memory. `U`#`c`iopen it.`1`H")
`$`U`"reload"`22)
`$Not now`"noreload"`22)
`'
`!`& h`7off()
`$Level`L`Gdata.top`*
`$The `) `'s `?. The website: click`# line below, press Ctrl+C`%paste it into`Qr b`Aser:")
`$`1`Y")
`$On`# website, Sync (with`# addon AdventureLog) ticks off what`Q have already done.`1`K)
`$`] a `5`iplay `?`"`_`1`5s")
`'
`+s`%`M.seen`%`4`M.off`#n
`Fupper(`N(s.`6)`- %-> `1: ")),"`H")
f`/_,line`.not(s.kind=="next"`7 t`%s.task==t)`7 s.lines or{})do `F`N(line))`'
`+s.url`#n `$`1`Y")`'
`!moves=s.act`%s.act.`5
`+s.kind=="first"`/s.kind=="guess"`:
`$Follow this`"yes"`2moves`%3 `/2)
`+moves`#n `$Not now`"no"`23)`'
`$`] another`"`_`1`5s",moves`%3 `/2)
else`+s.act`#n
`$Yes`"yes"`2s.choose`%3 `/2)
`$No`"no"`2s.choose`%3 `/2)
`+s.choose`#n `$`] another`"`_`1`5s",3)`'
else
`$OK`"yes")
`'
`'
`+`M.off=="none"`:
`$No `) yet"`*
`$`, has a `) for`# Horde only. T`?`Vnone for`# Alliance yet.")
`0 `(
else`+`M.off`#n
h`7off()
`0 `(
else`+`4L`#n
`$A part`Vmissing"`*
`$`,`V`4installed completely. Install it again, `/tick every `, line in`# AddOns list of`# character`c.")
`0 `(
`'
`+`4`Gchar.tracker.known`#n
`$Follow`# ar`A`%do what`Vwritten `?. It moves on by itself.`1`H")
`$Got it`"known")
`'
`+`Glearned or(`Gchar.trained`%`Gchar.trained.next)`: `GTrainer.`H(add,t)`'
`!stops=0
`+`)`#n
`!G,shown,_,_,_,n=L.at()
`+G`%shown`%why~="catchup"`: stops=n `'
`(`>=`)`>`B `L`h`).id][2].."-"`l`h`).id][3]
`!`<,`?,last=0`2`k
f`/_,`A`.`).tasks)do
`+`A[T.STEP]~=last`#n `<,last=`<+1,`A[T.STEP]`'
`+t`%last==`8STEP]`: `?=`< `'
`'
`(.step=`? `7("Step %d / %d`[`?,`<)`/`<`B `<"
`'
`+`4t`#n
`+coming`#n
`$One moment"`*
`Ffight`%`hcoming]`P.." opens when`# fight`Vover."or"Opening`L`hcoming]`P..".")
else`+`4P.ready`#n
`$One moment"`*
`$Reading`Qr `b.")
else`+P.isWaiting()`:
`F`)`>`B`Vdone"`*
`$`U`#`c`iopen`# next `5.")
`$`U`"reload")
else`+P.finished()`:
h`7off()
else`+`)`#n
`$Nothing left`ido `?"`*
`$What`Vleft in`L`)`>`B needs a quest`Q skipped. Catch up below, `/go on.")
`$Go on with`# next `5`"skip")
else`+next(`GLoader.inner.failed)`:
`$A `5`Vmissing"`*
`$Its part of `, could `4be opened. `U`#`c once. If that does `4help, install `, again.")
`$`U`"reload")
else
`$W`? did`Q start?"`*
`$`]`Qr starting zone, `7`# `5 begins.")
`$`]`"`_`1zones")
`'
else
`!`D=`)`%`).`<[`8STEP]]
`!`C=`GRoute.flag(`D,"A")
`(.from=`8STEP]`l`8IDX]
`!`H=`9`H
`+`4`H `/`H`P~=t`#n
`H={t,L.`E(t),`8MAP]`7 `8X]`7 `GAr`A.place({`8MAP],`8X],`8Y]})}
`9`H=`H
`'
`!talk=L.talk()
`!any=`4talk
`!said={}
f`/k=1,talk `7#HERE `/0,3 do
`!list={}
f`/_,`E`.talk[HERE[k]])do
`+`4said[`E]`: list[#list+1],said[`E]=`E,true `'
`'
if#list>0`#n
any=true
`FHERE[k+1]`ltable.concat(list,", "),HERE[k+2])
`'
`'
`+`4any`#n `$The `5 wants nothing `?.`1`K)`'
`!learn=`8`X`P`7 `8`X`P`P=="L"
`F(held `7"Done: "`J(learn `7"Train`Qr abilities"`/`C `7"Go to`L`)`> `/`N(`H[2]))`*
`+held`#n `$Close`# window `/walk on, `7`# next task comes.`1`?")`'
`!`& `DText(v)
`+type(v)=="table"`: v=`GRoute.`6(v,`GRoute.character())`'
`+v`%`4`C`#n `F`N(v),"`K)`'
`'
`(`j=`4held`%`4`C`%`9goalsOf(t,`)`%`).`b or{},add)`/`k
`DText(`D`%`D.`Ding)
`Fcoloured(t,`)`%`).`b or{},`C),`(`j `7"`K`/`k,mark`2`k,mark`%`GMarks.tip)
`+learn`#n `$Open`# training list`%buy what`Q want`iuse. Looking`Venough: this ticks when`Q close it.")`'
`+`8MAP]`7 `8X]`:
`!`@s=BLUE `l`H[3].."|r"
`F`@s`B  00000 yd`1`K)
`(.place={#`(,`@s,`8MAP],`8X],`8Y]}
`'
`DText(`D`%`D.notes)
`+stops>1`%`4held`#n `Fstops`B places can be done now, this is`# nearest.`1small`1`_`1`<")`'
`'
`!cu=L.catchup()
`+cu`#n
`$Catching up`1`D")
f`/k=1,math.min(4,#cu)do `FM.left(cu[k]),"`A`1go",cu[k]`2"Go`#re now.")`'
if#cu>4`#n `$+"..#cu-4`B more`1`A`1`_`1behind")`'
`+t`#n `$Skip quest`"skip"`22)`'
`$Stop catching up`"stop"`2t`%2 `/1)
else`+`)`#n
`!`As,all=L.behind(3)
`+all>0`#n `$Behind`Q`1`D")`'
f`/_,`A`.`As)do `FM.left(`A),"`A`1go",`A`2"Go back f`/it,`#n for`# rest`Q skipped.")`'
`+all>#`As`#n `$+"`lall-#`As`B older`1`A`1`_`1behind")`'
`'
`!`R=L.postponed()
`+`R`P`:
`$Later, at level`L`R`P.level`B:`L`R`P.`E ..(`R[2]`7"`%"..#`R-1`B more"or""),
"`A`1`_`1`R"`2"Too hard f`/you now. It comes back by itself. Click`isee`#m, `/to do one now.")
`'
`0 `(
`'
`!`& `g`6,`T)
`!h=`Gsafe(`6.GetStringHeight,`6)
`+type(h)=="number"`7 h>0`#n `0 `f(h)+1 `'
`!lines=0
f`/line in((`6.said `J"\n"):gmatch("(.-)\n")do
line=line`-|c%x%x%x%x%x%x%x%x`1")`-|r`1")
lines=lines+max(1,`f((#line*8+`T-1)/`T))
`'
`0 lines*16
`'
`!`& say(`6,`@s)
`6.said=`@s
`6:SetText(`@s)
`'
M.say=say
`!`& share(k,n,`T)
`!x=`f(k*(`T+4)/n)
`0 x,`f((k+1)*(`T+4)/n)-4-x
`'
`!`& fill(`(,`T)
`!`a,child=`9`a,`9frame.child
`!y,`I,tall,`^=0,0,0,0
`+`9`^`P`: `9ungauge()`'
f`/i=1,#`( do
`!it=`([i]
`!r,n,`@=`a[i]`/`9`A(),it[5]`/1,it[3]
`!x,w=share(`I,n,`T)
`!inner=w-(`@`%16 `/4)
r.`@,r.arg,r.tip=`@,it[4],it[6]
`S(r,it[2],`@)
`+it[7]`:
`^=`^+1
inner=`9gauge(r,it[7],`^,w)
`'
r.`6`\inner)
say(r.`6,it`P)
`!h=it[2]=="`Y"`7 26 `/`gr.`6,inner)+(it[7]`7 16 `/`@`%10 `/4)
tall=`I==0`%h `/max(tall,h)
r:ClearAllPoints()
r`WTOPLEFT",child,"TOPLEFT",x,-y)
r`O,tall)
f`/k=i-`I,i-1 do `a[k]:SetHeight(tall)`'
r:Show()
`I=`I+1
`+`I==n `/`4`([i+1]or(`([i+1][5]`/1)~=n`#n
y,`I=y+tall+4,0
`'
`'
f`/i=#`(+1,#`a do
`!r=`a[i]
r.`@,r.arg,r.tip=`k`2`k
r:Hide()
`'
`0 y
`'
`& M.r`'er()
`+`GPlanner`%`GPlanner.change~=`9seen`#n `9news()`'
`!`(,f,`a=view(),`9frame,`9`a
`!w,h=`9size()
say(f`>,`(`>)
say(f.step,`(.step)
f`>`\w-50)
f.step`\w-50)
`!top=`gf`>,w-50)+`gf.step,w-50)+14
f.`D:SetHeight(top)
f`/k,b`.f.bar)do
`!x,wide=share(k-1,5,w-20)
b`WBOTTOMLEFT",10+x,8)
b`Oide,24)
`'
`!`e,room=fill(`(,w-20),h-top-44
`+`(`j `/`9goals`#n `9watch(`(`j)`'
`!much=`e>room
`+much`#n room=room-20 `'
f.child`O-20,max(1,`e))
f.body`WTOPLEFT",10,-top-4)
f.body`O-20,room);
(much`%f.more.Show `/f.more.Hide)(f.more)
`+`(.from~=`9from`#n `9scroll,`9from=0,`(.from `'
`9far=max(0,`e-room)
`9scrollBy(0)
`!`Z=`(.place
`9`Z=`Z
`+`Z`#n
`Z`P=`a[`Z`P]
say(`Z`P.`6,`Z[2])
`+`Z`P.`6.SetFormattedText`#n `9moved(`M.position())else `9`Z=`k `'
`'
`+`9open`#n `9`_()`'
`'
]==]
