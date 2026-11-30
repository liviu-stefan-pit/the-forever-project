-- Generated from View.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.viewText = [==[
local 
","button","
 the
add("
function
 and 
end
items
","title")
if 
route
ForeverGuide
:gsub("
 in ipairs(
return
or 
","
edit:SetScript("
text
,nil,
guide
UI.
name
then
 .."
not 
and
title
steps
edit
t[T.
word
,0.
row
later
here
head
add(
change
column
card
arrival
or"")..
M.toast(
NS.Planner
State
plain
line
".. 
 you
:SetSize(
NS.Route.
small
style
 It waits under Behind
Reload
 is 
:SetPoint("
[1]
link
spot
 now
"):format(
:SetWidth(
Choose
back
page
pool
 screen
call(
content
floor
height(
meta[
:SetText(
=="
TOPLEFT",
 to 
NS.
nil
`
`!NS=`,NS
`*`pviewText`&loadstring`&`:`pcompiling`#n `/ `'
`!UI,P,`N,T=`pUI,`pProgress,`p`N,`TT
`!call,`i,max=`6call,math.`i,math.max
`!M={}
`pUIView.UI=M
`!GOLD,GREEN,BLUE,MUTED,BRONZE="|cffffd24a`1|cff5dff6a`1|cff7eb3e0`1|cffc4b496`1|cffe0b85a"
`!STYLES={
`<={1`A91`A64},`3={0.95`A92`A84},`U={0.77`A71`A59},`E={0.88`A72`A35},
`D={0.36,1`A42`A08`A2`A1},`I={1`A91`A64`A3`A07`A07},`\={0.49`A7`A88},
button={0.95`A92`A84`A24`A16`A06},`B={0.95`A92`A84`A15`A11`A08},
}
`!`% colour(t,r,g,b,a)(t.SetColorTexture `0t.SetTexture)(t,r,g,b,a)`'
`!`% `\()
`!`>=CreateFrame("EditBox"`4`6frame)
`6`>=`>
`g`>,"SetAutoFocus",false)
`6font(`>)
`!`c=`>:CreateTexture(`q,"BACKGROUND")
`c:SetAllPoints()
colour(`c`A15`A2`A26,1)
`!all=`%(e)`ge,"HighlightText")`'
`2OnTextChanged",`%(e)
`*e:GetText()~=e.url`#n e`le.url)`'
`')
`2OnEscapePressed",`%(e)e:ClearFocus()`')
`2OnEditFocusGained",all)
`2OnMouseUp",all)
`'
`!`% `V(r,`V,`@)
`!s=STYLES[`V]
`gr.`3,"SetTextColor",s`[,s[2],s[3])
`gr.`3,"SetJustifyH",`V`mbutton"`;"CENTER"or"LEFT")
`gr,"EnableMouse",`@~=`q `0r.tip~=`q)
colour(r.`c,s[4]`00,s[5]`00,s[6]`00,s[4]`; 0.95 `00)
`*`V`m`\"`8
`*`:`6`>`#n `\()`'
`!`>=`6`>
`>.url=P.h`;offURL()
`>:SetParent(r)
`>:SetAllPoints(r)
`>`l`>.url)
`g`>,"SetCursorPosition",0)
`>:Show()
r.`\=true
else`*r.`\`#n
r.`\=`q
`6`>:Hide()
`'
`'
`!`% upper(s)`/(s`-^%l",string.upper))`'
`!`% `O(s)
`/(s`-\226\134\146`1>")`-\226\154\161%s*`1")
`-`&catalog verified:false`1")`-Catalog has no role tips%. `1"))
`'
M.`O=`O
`!`% coloured(t,quests,`J)
`!s,`7s=`O(`?TEXT]),{}
`!first=`?ACTIONS]`[
`*`J`#n
s=("\n`Qs)`-\n(%u[%a ]+:)`1\n`QBRONZE`9%1|r"):sub(2)
else`*first `;(first`[`mA"`0first`[`mT")`8
s=s`-^([^%(:\n]+)",GREEN`9%1|r",1)
`'
f`0_,a`.`?ACTIONS])do
`!m=quests[a`[`mI"`; a[4]`0a`[:find("[ATC]")`; a[2]`00]
`*m`&m[3]`8 `7s[#`7s+1]=m[3]`'
`'
table.sort(`7s,`%(a,b)`/#a>#b `')
`!used="|"
f`0_,`7`.`7s)do
`*`:used:find(`7,1,true)`8
used=used .. `7`9|"
`!`E,rest=s:match("^(|c.-|r)(.*)$")
s=(`E `K(rest `0s):gsub(`7`-%p`1%%%0"),GOLD`9%0|r")
`'
`'
`/(s`-%(%d+%.?%d*, ?%d+%.?%d*%)",BLUE`9%0|r"))
`'
`% M.left(`B)
`/ `O(`B.`7)..(`B.ab`;oned `;" (ab`;oned)"`0`B.`c `;" (fits`R`^)"`K MUTED`9  `Q`B.`=
..(`B.`===1 `;" step"or" `=")..(`B.yards `;("  %d yd`_`B.yards)or"")
..(`B.minutes `;("  about %d min`_`B.minutes)`K(`B.`5 `;"  in `Q`B.`5 `K"|r"
`'
`!HERE={"turnin`1H`; in `D: `1`D`1accept`1Take `D: `1`D`1`C`1Later in`# `5: `1`U",
"other`1Not on`# `+: `1`U"}
`!`% view()
`!L=`M
`!`(={`<="`,",step="Horde 1-40"}
`!`% `F`3,`V,`@,arg,n,tip)`([#`(+1]={`3,`V or"`3",`@,arg,n,tip}`'
`!`+,s=P.`+(),`N.suggestion()
`!t,held,why
`*L`#n t,held,why=L.current()`'
`!coming,fight=P.loading()
`*fight`#n t=`q `'
`!meta=`pdata.packs
`*`6told`#n
`F`6told`[,"`I")
`*`6told[2]`; L`&L.`G`#n `$Undo`"undo")`'
`'
`!away=`pLoader.reloadFor
`*away`#n
`F(`kaway]`; `kaway]`[or"That `5").." was put away`osave memory. `X`#`f`oopen it.`1`I")
`$`X`"reload"`42)
`$Not`^`"noreload"`42)
`'
`!`% h`;off()
`$Levels 40`&up`)
`$The `+ from level 40 on`Yon`# website f`0now. Click`# `P below, press Ctrl+C`&paste it into`Rr b`Bser:")
`$`1`\")
`$On`# website, Sync (with`# addon GuideWebExport) ticks off what`R have already done.`1`U")
`$`b a `5`oplay `D`"`d`1`5s")
`'
`*s`&`N.seen`&`:`N.off`#n
`Fupper(`O(s.`3)`- %-> `1: ")),"`I")
f`0_,`P`.not(s.kind`mnext"`; t`&s.task==t)`; s.`Ps or{})do `F`O(`P))`'
`*s.url`#n `$`1`\")`'
`!moves=s.act`&s.act.`5
`*s.kind`mfirst"`0s.kind`mguess"`8
`$Follow this`"yes"`4moves`&3 `02)
`*moves`#n `$Not`^`"no"`43)`'
`$`b another`"`d`1`5s",moves`&3 `02)
else`*s.act`#n
`$Yes`"yes"`4s.choose`&3 `02)
`$No`"no"`4s.choose`&3 `02)
`*s.choose`#n `$`b another`"`d`1`5s",3)`'
else
`$OK`"yes")
`'
`'
`*`N.off`mnone"`8
`$No `+ yet`)
`$`, has a `+ for`# Horde only. T`D`Ynone for`# Alliance yet.")
`/ `(
else`*`N.off`#n
h`;off()
`/ `(
else`*`:L`#n
`$A part`Ymissing`)
`$`,`Y`:installed completely. Install it again, `0tick every `, `P in`# AddOns list of`# character`f.")
`/ `(
`'
`*`:`pchar.tracker.known`#n
`$Follow`# ar`B`&do what`Ywritten `D. It moves on by itself.`1`I")
`$Got it`"known")
`'
`!stops=0
`*`+`#n
`!G,shown,_,_,_,n=L.at()
`*G`&shown`&why~="catchup"`8 stops=n `'
`(.`<=`+.`<`9  `Q`k`+.id][2].."-`Q`k`+.id][3]
`!`=,`D,last=0`4`q
f`0_,`B`.`+.tasks)do
`*`B[T.STEP]~=last`#n `=,last=`=+1,`B[T.STEP]`'
`*t`&last==`?STEP]`8 `D=`= `'
`'
`(.step=`D `;("Step %d / %d`_`D,`=)`0`=`9 `="
`'
`*`:t`#n
`*coming`#n
`$One moment`)
`Ffight`&`kcoming]`[.." opens when`# fight`Yover."or"Opening `Q`kcoming]`[..".")
else`*`:P.ready`#n
`$One moment`)
`$Reading`Rr quests.")
else`*P.isWaiting()`8
`F`+.`<`9`Ydone`)
`$`X`#`f`oopen`# next `5.")
`$`X`"reload")
else`*P.finished()`8
h`;off()
else`*`+`#n
`$Nothing left`odo `D`)
`$What`Yleft in `Q`+.`<`9 needs a quest`R skipped. Catch up below, `0go on.")
`$Go on with`# next `5`"skip")
else`*next(`pLoader.inner.failed)`8
`$A `5`Ymissing`)
`$Its part of `, could `:be opened. `X`#`f once. If that does `:help, install `, again.")
`$`X`"reload")
else
`$W`D did`R start?`)
`$`b`Rr starting zone, `;`# `5 begins.")
`$`b`"`d`1zones")
`'
else
`!`E=`+`&`+.`=[`?STEP]]
`!`J=`Tflag(`E,"A")
`(.from=`?STEP].. `?IDX]
`!`I=`6`I
`*`:`I `0`I`[~=t`#n
`I={t,L.`7(t),`?MAP]`; `?X]`; `pAr`B.place({`?MAP],`?X],`?Y]})}
`6`I=`I
`'
`!talk=L.talk()
`!any=`:talk
`!said={}
f`0k=1,talk `;#HERE `00,3 do
`!list={}
f`0_,`7`.talk[HERE[k]])do
`*`:said[`7]`8 list[#list+1],said[`7]=`7,true `'
`'
if#list>0`#n
any=true
`FHERE[k+1].. table.concat(list,", "),HERE[k+2])
`'
`'
`*`:any`#n `$The `5 wants nothing `D.`1`U")`'
`F(held `;"Done: "`K(`J `;"Go`o`Q`+.`< `0`O(`I[2])),"`<")
`*held`#n `$Close`# window `0walk on, `;`# next task comes.`1`D")`'
`!`% `EText(v)
`*type(v)`mtable"`8 v=`T`3(v,`Tcharacter())`'
`*v`&`:`J`#n `F`O(v),"`U")`'
`'
`EText(`E`&`E.`Eing)
`Fcoloured(t,`+`&`+.quests or{},`J))
`*`?MAP]`; `?X]`8
`!`@s=BLUE .. `I[3].."|r"
`F`@s`9  00000 yd`1`U")
`(.place={#`(,`@s,`?MAP],`?X],`?Y]}
`'
`EText(`E`&`E.notes)
`*stops>1`&`:held`#n `Fstops`9 places can be done`^, this is`# nearest.`1`U`1`d`1`=")`'
`'
`!cu=L.catchup()
`*cu`#n
`$Catching up`1`E")
f`0k=1,math.min(4,#cu)do `FM.left(cu[k]),"`B`1go",cu[k]`4"Go`#re`^.")`'
if#cu>4`#n `$+"..#cu-4`9 more`1`B`1`d`1behind")`'
`*t`#n `$Skip quest`"skip"`42)`'
`$Stop catching up`"stop"`4t`&2 `01)
else`*`+`#n
`!`Bs,all=L.behind(3)
`*all>0`#n `$Behind`R`1`E")`'
f`0_,`B`.`Bs)do `FM.left(`B),"`B`1go",`B`4"Go `c f`0it,`#n for`# rest`R skipped.")`'
`*all>#`Bs`#n `$+`Qall-#`Bs`9 older`1`B`1`d`1behind")`'
`'
`!`C=L.postponed()
`*`C`[`8
`$Later, at level `Q`C`[.level`9: `Q`C`[.`7 ..(`C[2]`;"`&"..#`C-1`9 more"or""),
"`B`1`d`1`C"`4"Too hard f`0you`^. It comes `c by itself. Click`osee`#m, `0to do one`^.")
`'
`/ `(
`'
`!`% `j`3,width)
`!h=`psafe(`3.GetStringHeight,`3)
`*type(h)`mnumber"`; h>0`#n `/ `i(h)+1 `'
`!`Ps=0
f`0`P in((`3.said `K"\n"):gmatch("(.-)\n")do
`P=`P`-|c%x%x%x%x%x%x%x%x`1")`-|r`1")
`Ps=`Ps+max(1,`i((#`P*8+width-1)/width))
`'
`/ `Ps*16
`'
`!`% say(`3,`@s)
`3.said=`@s
`3`l`@s)
`'
M.say=say
`!`% fill(`(,width)
`!`e,child=`6`e,`6frame.child
`!y,`H,tall=0,0,0
f`0i=1,#`( do
`!it=`([i]
`!r,n,`@=`e[i]`0`6`B(),it[5]`01,it[3]
`!w=`i((width-4*(n-1))/n)
`!inner=w-(`@`&16 `04)
r.`@,r.arg,r.tip=`@,it[4],it[6]
`V(r,it[2],`@)
r.`3`ainner)
say(r.`3,it`[)
`!h=it[2]`m`\"`; 26 `0`jr.`3,inner)+(`@`&10 `04)
tall=`H==0`&h `0max(tall,h)
r:ClearAllPoints()
r`Z`nchild,"`n`H*(w+4),-y)
f`0k=i-`H,i do `e[k]`Sw,tall)`'
r:Show()
`H=`H+1
`*`H==n `0`:`([i+1]or(`([i+1][5]`01)~=n`#n
y,`H=y+tall+4,0
`'
`'
f`0i=#`(+1,#`e do
`!r=`e[i]
r.`@,r.arg,r.tip=`q`4`q
r:Hide()
`'
`/ y
`'
`% M.r`'er()
`*`M`&`M.`G~=`6seen`#n `6news()`'
`!`(,f,`e=view(),`6frame,`6`e
`!w,h=`6size()
say(f.`<,`(.`<)
say(f.step,`(.step)
f.`<`aw-50)
f.step`aw-50)
`!top=`jf.`<,w-50)+`jf.step,w-50)+14
f.`E:SetHeight(top)
`!each=`i((w-36)/5)
f`0k,b`.f.bar)do
b`ZBOTTOMLEFT",10+(k-1)*(each+4),8)
b`Seach,24)
`'
`!`h,room=fill(`(,w-20),h-top-44
`!much=`h>room
`*much`#n room=room-20 `'
f.child`Sw-20,max(1,`h))
f.body`Z`n10,-top-4)
f.body`Sw-20,room);
(much`&f.more.Show `0f.more.Hide)(f.more)
`*`(.from~=`6from`#n `6scroll,`6from=0,`(.from `'
`6far=max(0,`h-room)
`6scrollBy(0)
`!`]=`(.place
`6`]=`]
`*`]`#n
`]`[=`e[`]`[]
say(`]`[.`3,`][2])
`*`]`[.`3.SetFormattedText`#n `6moved(`N.position())else `6`]=`q `'
`'
`*`6open`#n `6`d()`'
`'
`% `L`3,undo)
`!toast={`3,undo}
`6told=toast
`6refresh()
`N.after(undo`&5 `08,`%()
`*`6told~=toast`#n `/ `'
`6told=`q
`6refresh()
`')
`'
`!WORDS={skip="Skipped.`W`R.",go="Moved`#re.",catchup="Catching up.",skipquest="Left f`0`C."}
`% M.news(what,`7)
`!`G=`M.`G
`*`G~=`6seen`#n
`6seen=`G
`*`G`#n `LWORDS[`G.kind]or"Done.",true)`'
`'
`*what`m`C"`8
`L`7`9`Ytoo hard f`0you`^. It comes `c `C.")
else`*what`m`c"`8
`L`7`9 fits`Rr level`^.`W`R.")
else`*what`mcaughtup"`8
`L"All caught up. Back on`# `+.")
`'
`'
]==]
