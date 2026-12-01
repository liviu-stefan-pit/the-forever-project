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
","title")
route
if 
ForeverGuide
:gsub("
or 
 in ipairs(
return
","
edit:SetScript("
,nil,
guide
not 
text
and
t[T.
UI.
then
 .."
title
,0.
steps
edit
word
row
arrival
here
head
name
add(
card
column
 ".. 
NS.
or"")..
small"
plain
:SetSize(w
[1]
 you
State
later
style
width
 is 
Reload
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
 now
nil
.. 
`
`!NS=`,NS
`+`JviewText`%loadstring`%`5`Jcompiling`#n `0 `'
`!UI,P,`Q,T=`JUI,`JProgress,`J`Q,`JRoute.T
`!call,`f,max=`9call,math.`f,math.max
`!M={}
`JUIView.UI=M
`!GOLD,GREEN,BLUE,MUTED,BRONZE="|cffffd24a`1|cff5dff6a`1|cff7eb3e0`1|cffc4b496`1|cffe0b85a"
`!STYLES={
`<={1`=91`=64},`6={0.95`=92`=84},small={0.77`=71`=59},`D={0.88`=72`=35},
`C={0.36,1`=42`=08`=2`=1},`G={1`=91`=64`=3`=07`=07},`Y={0.49`=7`=88},
goal={0.95`=92`=84},button={0.95`=92`=84`=24`=16`=06},`A={0.95`=92`=84`=15`=11`=08},
}
`!`& colour(t,r,g,b,a)(t.SetColorTexture `.t.SetTexture)(t,r,g,b,a)`'
`!`& `Y()
`!`?=CreateFrame("EditBox"`3`9frame)
`9`?=`?
`d`?,"SetAutoFocus",false)
`9font(`?)
`!back=`?:CreateTexture(`l,"BACKGROUND")
back:SetAllPoints()
colour(back`=15`=2`=26,1)
`!all=`&(e)`de,"HighlightText")`'
`2OnTextChanged",`&(e)
`+e:GetText()~=e.url`#n e:SetText(e.url)`'
`')
`2OnEscapePressed",`&(e)e:ClearFocus()`')
`2OnEditFocusGained",all)
`2OnMouseUp",all)
`'
`!`& `S(r,`S,`@)
`!s=STYLES[`S]
`dr.`6,"SetTextColor",s`O,s[2],s[3])
`dr.`6,"SetJustifyH",`S=="button"`7"CENTER"or"LEFT")
`dr,"EnableMouse",`@~=`l `.r.tip~=`l)
colour(r.back,s[4]`.0,s[5]`.0,s[6]`.0,s[4]`7 0.95 `.0)
`+`S=="`Y"`:
`+`5`9`?`#n `Y()`'
`!`?=`9`?
`?.url=P.h`7offURL()
`?:SetParent(r)
`?:SetAllPoints(r)
`?:SetText(`?.url)
`d`?,"SetCursorPosition",0)
`?:Show()
r.`Y=true
else`+r.`Y`#n
r.`Y=`l
`9`?:Hide()
`'
`'
`!`& upper(s)`0(s`-^%l",string.upper))`'
`!`& `M(s)
`0(s`-\226\134\146`1>")`-\226\154\161%s*`1")
`-`%catalog verified:false`1")`-Catalog has no role tips%. `1"))
`'
M.`M=`M
`!`& coloured(t,`b,`B)
`!s,`Es=`M(`8TEXT]),{}
`!first=`8`X`O
`+`B`#n
s=("\n"`ms)`-\n(%u[%a ]+:)`1\n"`mBRONZE`;%1|r"):sub(2)
else`+first `7(first`O=="A"`.first`O=="T")`:
s=s`-^([^%(:\n]+)",GREEN`;%1|r",1)
`'
f`._,a`/`8`X)do
`!m=`b[a`O=="I"`7 a[4]`.a`O:find("[ATC]")`7 a[2]`.0]
`+m`%m[3]`: `Es[#`Es+1]=m[3]`'
`'
table.sort(`Es,`&(a,b)`0#a>#b `')
`!used="|"
f`._,`E`/`Es)do
`+`5used:find(`E,1,true)`:
used=used `m`E`;|"
`!`D,rest=s:match("^(|c.-|r)(.*)$")
s=(`D `K(rest `.s):gsub(`E`-%p`1%%%0"),GOLD`;%0|r")
`'
`'
`0(s`-%(%d+%.?%d*, ?%d+%.?%d*%)",BLUE`;%0|r"))
`'
`& M.left(`A)
`0 `M(`A.`E)..(`A.ab`7oned `7" (ab`7oned)"`.`A.back `7" (fits`P`k)"`K MUTED`; `I`A.`>
..(`A.`>==1 `7" step"or" `>")..(`A.yards `7("  %d yd`[`A.yards)or"")
..(`A.minutes `7("  about %d min`[`A.minutes)`K(`A.`4 `7"  in`I`A.`4 `K"|r"
`'
`!HERE={"turnin`1H`7 in `C: `1`C`1accept`1Take `C: `1`C`1`R`1Later in`# `4 (now`Ufine too): `1`L,
"other`1Not on`# `*: `1`L}
`!`& view()
`!L=`JPlanner
`!`(={`<="`,",step="Horde 1-"..(`Jdata`%`Jdata.top `.50)}
`!`& `F`6,`S,`@,arg,n,tip,g)`([#`(+1]={`6,`S or"`6",`@,arg,n,tip,g}`'
`!`*,s=P.`*(),`Q.suggestion()
`!t,held,why
`+L`#n t,held,why=L.current()`'
`!coming,fight=P.loading()
`+fight`#n t=`l `'
`!meta=`Jdata.packs
`+`9told`#n
`F`9told`O,"`G")
`+`9told[2]`7 L`%L.change`#n `$Undo`"undo")`'
`'
`!away=`JLoader.reloadFor
`+away`#n
`F(`haway]`7 `haway]`Oor"That `4").." was put away`isave memory. `V`#`c`iopen it.`1`G")
`$`V`"reload"`32)
`$Not`k`"noreload"`32)
`'
`!`& h`7off()
`$Levels`I`Jdata.top`;`%up`)
`$The `* from level`I`Jdata.top`; on`Uon`# website f`.now. Click`# line below, press Ctrl+C`%paste it into`Pr b`Aser:")
`$`1`Y")
`$On`# website, Sync (with`# addon AdventureLog) ticks off what`P have already done.`1`L)
`$`] a `4`iplay `C`"`_`1`4s")
`'
`+s`%`Q.seen`%`5`Q.off`#n
`Fupper(`M(s.`6)`- %-> `1: ")),"`G")
f`._,line`/not(s.kind=="next"`7 t`%s.task==t)`7 s.lines or{})do `F`M(line))`'
`+s.url`#n `$`1`Y")`'
`!moves=s.act`%s.act.`4
`+s.kind=="first"`.s.kind=="guess"`:
`$Follow this`"yes"`3moves`%3 `.2)
`+moves`#n `$Not`k`"no"`33)`'
`$`] another`"`_`1`4s",moves`%3 `.2)
else`+s.act`#n
`$Yes`"yes"`3s.choose`%3 `.2)
`$No`"no"`3s.choose`%3 `.2)
`+s.choose`#n `$`] another`"`_`1`4s",3)`'
else
`$OK`"yes")
`'
`'
`+`Q.off=="none"`:
`$No `* yet`)
`$`, has a `* for`# Horde only. T`C`Unone for`# Alliance yet.")
`0 `(
else`+`Q.off`#n
h`7off()
`0 `(
else`+`5L`#n
`$A part`Umissing`)
`$`,`U`5installed completely. Install it again, `.tick every `, line in`# AddOns list of`# character`c.")
`0 `(
`'
`+`5`Jchar.tracker.known`#n
`$Follow`# ar`A`%do what`Uwritten `C. It moves on by itself.`1`G")
`$Got it`"known")
`'
`+`Jlearned or(`Jchar.trained`%`Jchar.trained.next)`: `JTrainer.`G(add,t)`'
`!stops=0
`+`*`#n
`!G,shown,_,_,_,n=L.at()
`+G`%shown`%why~="catchup"`: stops=n `'
`(.`<=`*.`<`; `I`h`*.id][2].."-"`m`h`*.id][3]
`!`>,`C,last=0`3`l
f`._,`A`/`*.tasks)do
`+`A[T.STEP]~=last`#n `>,last=`>+1,`A[T.STEP]`'
`+t`%last==`8STEP]`: `C=`> `'
`'
`(.step=`C `7("Step %d / %d`[`C,`>)`.`>`; `>"
`'
`+`5t`#n
`+coming`#n
`$One moment`)
`Ffight`%`hcoming]`O.." opens when`# fight`Uover."or"Opening`I`hcoming]`O..".")
else`+`5P.ready`#n
`$One moment`)
`$Reading`Pr `b.")
else`+P.isWaiting()`:
`F`*.`<`;`Udone`)
`$`V`#`c`iopen`# next `4.")
`$`V`"reload")
else`+P.finished()`:
h`7off()
else`+`*`#n
`$Nothing left`ido `C`)
`$What`Uleft in`I`*.`<`; needs a quest`P skipped. Catch up below, `.go on.")
`$Go on with`# next `4`"skip")
else`+next(`JLoader.inner.failed)`:
`$A `4`Umissing`)
`$Its part of `, could `5be opened. `V`#`c once. If that does `5help, install `, again.")
`$`V`"reload")
else
`$W`C did`P start?`)
`$`]`Pr starting zone, `7`# `4 begins.")
`$`]`"`_`1zones")
`'
else
`!`D=`*`%`*.`>[`8STEP]]
`!`B=`JRoute.flag(`D,"A")
`(.from=`8STEP]`m`8IDX]
`!`G=`9`G
`+`5`G `.`G`O~=t`#n
`G={t,L.`E(t),`8MAP]`7 `8X]`7 `JAr`A.place({`8MAP],`8X],`8Y]})}
`9`G=`G
`'
`!talk=L.talk()
`!any=`5talk
`!said={}
f`.k=1,talk `7#HERE `.0,3 do
`!list={}
f`._,`E`/talk[HERE[k]])do
`+`5said[`E]`: list[#list+1],said[`E]=`E,true `'
`'
if#list>0`#n
any=true
`FHERE[k+1]`mtable.concat(list,", "),HERE[k+2])
`'
`'
`+`5any`#n `$The `4 wants nothing `C.`1`L)`'
`!learn=`8`X`O`7 `8`X`O`O=="L"
`F(held `7"Done: "`K(learn `7"Train`Pr abilities"`.`B `7"Go to`I`*.`< `.`M(`G[2])),"`<")
`+held`#n `$Close`# window `.walk on, `7`# next task comes.`1`C")`'
`!`& `DText(v)
`+type(v)=="table"`: v=`JRoute.`6(v,`JRoute.character())`'
`+v`%`5`B`#n `F`M(v),"`L)`'
`'
`(`j=`5held`%`5`B`%`9goalsOf(t,`*`%`*.`b or{},add)`.`l
`DText(`D`%`D.`Ding)
`Fcoloured(t,`*`%`*.`b or{},`B),`(`j `7"`L`.`l)
`+learn`#n `$Open`# training list`%buy what`P want`iuse. Looking`Uenough: this ticks when`P close it.")`'
`+`8MAP]`7 `8X]`:
`!`@s=BLUE `m`G[3].."|r"
`F`@s`;  00000 yd`1`L)
`(.place={#`(,`@s,`8MAP],`8X],`8Y]}
`'
`DText(`D`%`D.notes)
`+stops>1`%`5held`#n `Fstops`; places can be done`k, this is`# nearest.`1small`1`_`1`>")`'
`'
`!cu=L.catchup()
`+cu`#n
`$Catching up`1`D")
f`.k=1,math.min(4,#cu)do `FM.left(cu[k]),"`A`1go",cu[k]`3"Go`#re`k.")`'
if#cu>4`#n `$+"..#cu-4`; more`1`A`1`_`1behind")`'
`+t`#n `$Skip quest`"skip"`32)`'
`$Stop catching up`"stop"`3t`%2 `.1)
else`+`*`#n
`!`As,all=L.behind(3)
`+all>0`#n `$Behind`P`1`D")`'
f`._,`A`/`As)do `FM.left(`A),"`A`1go",`A`3"Go back f`.it,`#n for`# rest`P skipped.")`'
`+all>#`As`#n `$+"`mall-#`As`; older`1`A`1`_`1behind")`'
`'
`!`R=L.postponed()
`+`R`O`:
`$Later, at level`I`R`O.level`;:`I`R`O.`E ..(`R[2]`7"`%"..#`R-1`; more"or""),
"`A`1`_`1`R"`3"Too hard f`.you`k. It comes back by itself. Click`isee`#m, `.to do one`k.")
`'
`0 `(
`'
`!`& `g`6,`T)
`!h=`Jsafe(`6.GetStringHeight,`6)
`+type(h)=="number"`7 h>0`#n `0 `f(h)+1 `'
`!lines=0
f`.line in((`6.said `K"\n"):gmatch("(.-)\n")do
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
`!y,`H,tall,`^=0,0,0,0
`+`9`^`O`: `9ungauge()`'
f`.i=1,#`( do
`!it=`([i]
`!r,n,`@=`a[i]`.`9`A(),it[5]`.1,it[3]
`!x,w=share(`H,n,`T)
`!inner=w-(`@`%16 `.4)
r.`@,r.arg,r.tip=`@,it[4],it[6]
`S(r,it[2],`@)
`+it[7]`:
`^=`^+1
inner=`9gauge(r,it[7],`^,w)
`'
r.`6`\inner)
say(r.`6,it`O)
`!h=it[2]=="`Y"`7 26 `.`gr.`6,inner)+(it[7]`7 16 `.`@`%10 `.4)
tall=`H==0`%h `.max(tall,h)
r:ClearAllPoints()
r`WTOPLEFT",child,"TOPLEFT",x,-y)
r`N,tall)
f`.k=i-`H,i-1 do `a[k]:SetHeight(tall)`'
r:Show()
`H=`H+1
`+`H==n `.`5`([i+1]or(`([i+1][5]`.1)~=n`#n
y,`H=y+tall+4,0
`'
`'
f`.i=#`(+1,#`a do
`!r=`a[i]
r.`@,r.arg,r.tip=`l`3`l
r:Hide()
`'
`0 y
`'
`& M.r`'er()
`+`JPlanner`%`JPlanner.change~=`9seen`#n `9news()`'
`!`(,f,`a=view(),`9frame,`9`a
`!w,h=`9size()
say(f.`<,`(.`<)
say(f.step,`(.step)
f.`<`\w-50)
f.step`\w-50)
`!top=`gf.`<,w-50)+`gf.step,w-50)+14
f.`D:SetHeight(top)
f`.k,b`/f.bar)do
`!x,wide=share(k-1,5,w-20)
b`WBOTTOMLEFT",10+x,8)
b`Nide,24)
`'
`!`e,room=fill(`(,w-20),h-top-44
`+`(`j `.`9goals`#n `9watch(`(`j)`'
`!much=`e>room
`+much`#n room=room-20 `'
f.child`N-20,max(1,`e))
f.body`WTOPLEFT",10,-top-4)
f.body`N-20,room);
(much`%f.more.Show `.f.more.Hide)(f.more)
`+`(.from~=`9from`#n `9scroll,`9from=0,`(.from `'
`9far=max(0,`e-room)
`9scrollBy(0)
`!`Z=`(.place
`9`Z=`Z
`+`Z`#n
`Z`O=`a[`Z`O]
say(`Z`O.`6,`Z[2])
`+`Z`O.`6.SetFormattedText`#n `9moved(`Q.position())else `9`Z=`l `'
`'
`+`9open`#n `9`_()`'
`'
]==]
