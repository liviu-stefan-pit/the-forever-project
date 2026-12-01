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
return
:gsub("
 in ipairs(
or 
","
edit:SetScript("
text
,nil,
guide
 .."
UI.
name
then
and
not 
title
steps
edit
change
t[T.
word
,0.
row
later
here
head
add(
column
 ".. 
card
arrival
or"")..
M.toast(
NS.Planner
State
plain
:SetSize(w
 you
NS.Route.
small
style
width
 is 
 It waits under Behind
NS.data
Reload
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
NS.
 to 
nil
.. 
`
`!NS=`,NS
`*`pviewText`&loadstring`&`;`pcompiling`#n `- `'
`!UI,P,`O,T=`pUI,`pProgress,`p`O,`ST
`!call,`j,max=`7call,math.`j,math.max
`!M={}
`pUIView.UI=M
`!GOLD,GREEN,BLUE,MUTED,BRONZE="|cffffd24a`1|cff5dff6a`1|cff7eb3e0`1|cffc4b496`1|cffe0b85a"
`!STYLES={
`<={1`B91`B64},`3={0.95`B92`B84},`T={0.77`B71`B59},`F={0.88`B72`B35},
`E={0.36,1`B42`B08`B2`B1},`J={1`B91`B64`B3`B07`B07},`]={0.49`B7`B88},
button={0.95`B92`B84`B24`B16`B06},`C={0.95`B92`B84`B15`B11`B08},
}
`!`% colour(t,r,g,b,a)(t.SetColorTexture `0t.SetTexture)(t,r,g,b,a)`'
`!`% `]()
`!`>=CreateFrame("EditBox"`4`7frame)
`7`>=`>
`h`>,"SetAutoFocus",false)
`7font(`>)
`!`d=`>:CreateTexture(`r,"BACKGROUND")
`d:SetAllPoints()
colour(`d`B15`B2`B26,1)
`!all=`%(e)`he,"HighlightText")`'
`2OnTextChanged",`%(e)
`*e:GetText()~=e.url`#n e`me.url)`'
`')
`2OnEscapePressed",`%(e)e:ClearFocus()`')
`2OnEditFocusGained",all)
`2OnMouseUp",all)
`'
`!`% `U(r,`U,`A)
`!s=STYLES[`U]
`hr.`3,"SetTextColor",s`\,s[2],s[3])
`hr.`3,"SetJustifyH",`U`nbutton"`:"CENTER"or"LEFT")
`hr,"EnableMouse",`A~=`r `0r.tip~=`r)
colour(r.`d,s[4]`00,s[5]`00,s[6]`00,s[4]`: 0.95 `00)
`*`U`n`]"`9
`*`;`7`>`#n `]()`'
`!`>=`7`>
`>.url=P.h`:offURL()
`>:SetParent(r)
`>:SetAllPoints(r)
`>`m`>.url)
`h`>,"SetCursorPosition",0)
`>:Show()
r.`]=true
else`*r.`]`#n
r.`]=`r
`7`>:Hide()
`'
`'
`!`% upper(s)`-(s`.^%l",string.upper))`'
`!`% `P(s)
`-(s`.\226\134\146`1>")`.\226\154\161%s*`1")
`.`&catalog verified:false`1")`.Catalog has no role tips%. `1"))
`'
M.`P=`P
`!`% coloured(t,quests,`K)
`!s,`8s=`P(`@TEXT]),{}
`!first=`@ACTIONS]`\
`*`K`#n
s=("\n"`ss)`.\n(%u[%a ]+:)`1\n"`sBRONZE`6%1|r"):sub(2)
else`*first `:(first`\`nA"`0first`\`nT")`9
s=s`.^([^%(:\n]+)",GREEN`6%1|r",1)
`'
f`0_,a`/`@ACTIONS])do
`!m=quests[a`\`nI"`: a[4]`0a`\:find("[ATC]")`: a[2]`00]
`*m`&m[3]`9 `8s[#`8s+1]=m[3]`'
`'
table.sort(`8s,`%(a,b)`-#a>#b `')
`!used="|"
f`0_,`8`/`8s)do
`*`;used:find(`8,1,true)`9
used=used `s`8`6|"
`!`F,rest=s:match("^(|c.-|r)(.*)$")
s=(`F `L(rest `0s):gsub(`8`.%p`1%%%0"),GOLD`6%0|r")
`'
`'
`-(s`.%(%d+%.?%d*, ?%d+%.?%d*%)",BLUE`6%0|r"))
`'
`% M.left(`C)
`- `P(`C.`8)..(`C.ab`:oned `:" (ab`:oned)"`0`C.`d `:" (fits`R`_)"`L MUTED`6 `I`C.`=
..(`C.`===1 `:" step"or" `=")..(`C.yards `:("  %d yd`a`C.yards)or"")
..(`C.minutes `:("  about %d min`a`C.minutes)`L(`C.`5 `:"  in`I`C.`5 `L"|r"
`'
`!HERE={"turnin`1H`: in `E: `1`E`1accept`1Take `E: `1`E`1`D`1Later in`# `5 (now`Wfine too): `1`T",
"other`1Not on`# `+: `1`T"}
`!`% view()
`!L=`N
`!`(={`<="`,",step="Horde 1-"..(`Y`&`Y.top `050)}
`!`% `G`3,`U,`A,arg,n,tip)`([#`(+1]={`3,`U or"`3",`A,arg,n,tip}`'
`!`+,s=P.`+(),`O.suggestion()
`!t,held,why
`*L`#n t,held,why=L.current()`'
`!coming,fight=P.loading()
`*fight`#n t=`r `'
`!meta=`Y.packs
`*`7told`#n
`G`7told`\,"`J")
`*`7told[2]`: L`&L.`?`#n `$Undo`"undo")`'
`'
`!away=`pLoader.reloadFor
`*away`#n
`G(`laway]`: `laway]`\or"That `5").." was put away`qsave memory. `Z`#`g`qopen it.`1`J")
`$`Z`"reload"`42)
`$Not`_`"noreload"`42)
`'
`!`% h`:off()
`$Levels`I`Y.top`6`&up`)
`$The `+ from level`I`Y.top`6 on`Won`# website f`0now. Click`# line below, press Ctrl+C`&paste it into`Rr b`Cser:")
`$`1`]")
`$On`# website, Sync (with`# addon AdventureLog) ticks off what`R have already done.`1`T")
`$`c a `5`qplay `E`"`e`1`5s")
`'
`*s`&`O.seen`&`;`O.off`#n
`Gupper(`P(s.`3)`. %-> `1: ")),"`J")
f`0_,line`/not(s.kind`nnext"`: t`&s.task==t)`: s.lines or{})do `G`P(line))`'
`*s.url`#n `$`1`]")`'
`!moves=s.act`&s.act.`5
`*s.kind`nfirst"`0s.kind`nguess"`9
`$Follow this`"yes"`4moves`&3 `02)
`*moves`#n `$Not`_`"no"`43)`'
`$`c another`"`e`1`5s",moves`&3 `02)
else`*s.act`#n
`$Yes`"yes"`4s.choose`&3 `02)
`$No`"no"`4s.choose`&3 `02)
`*s.choose`#n `$`c another`"`e`1`5s",3)`'
else
`$OK`"yes")
`'
`'
`*`O.off`nnone"`9
`$No `+ yet`)
`$`, has a `+ for`# Horde only. T`E`Wnone for`# Alliance yet.")
`- `(
else`*`O.off`#n
h`:off()
`- `(
else`*`;L`#n
`$A part`Wmissing`)
`$`,`W`;installed completely. Install it again, `0tick every `, line in`# AddOns list of`# character`g.")
`- `(
`'
`*`;`pchar.tracker.known`#n
`$Follow`# ar`C`&do what`Wwritten `E. It moves on by itself.`1`J")
`$Got it`"known")
`'
`!stops=0
`*`+`#n
`!G,shown,_,_,_,n=L.at()
`*G`&shown`&why~="catchup"`9 stops=n `'
`(.`<=`+.`<`6 `I`l`+.id][2].."-"`s`l`+.id][3]
`!`=,`E,last=0`4`r
f`0_,`C`/`+.tasks)do
`*`C[T.STEP]~=last`#n `=,last=`=+1,`C[T.STEP]`'
`*t`&last==`@STEP]`9 `E=`= `'
`'
`(.step=`E `:("Step %d / %d`a`E,`=)`0`=`6 `="
`'
`*`;t`#n
`*coming`#n
`$One moment`)
`Gfight`&`lcoming]`\.." opens when`# fight`Wover."or"Opening`I`lcoming]`\..".")
else`*`;P.ready`#n
`$One moment`)
`$Reading`Rr quests.")
else`*P.isWaiting()`9
`G`+.`<`6`Wdone`)
`$`Z`#`g`qopen`# next `5.")
`$`Z`"reload")
else`*P.finished()`9
h`:off()
else`*`+`#n
`$Nothing left`qdo `E`)
`$What`Wleft in`I`+.`<`6 needs a quest`R skipped. Catch up below, `0go on.")
`$Go on with`# next `5`"skip")
else`*next(`pLoader.inner.failed)`9
`$A `5`Wmissing`)
`$Its part of `, could `;be opened. `Z`#`g once. If that does `;help, install `, again.")
`$`Z`"reload")
else
`$W`E did`R start?`)
`$`c`Rr starting zone, `:`# `5 begins.")
`$`c`"`e`1zones")
`'
else
`!`F=`+`&`+.`=[`@STEP]]
`!`K=`Sflag(`F,"A")
`(.from=`@STEP]`s`@IDX]
`!`J=`7`J
`*`;`J `0`J`\~=t`#n
`J={t,L.`8(t),`@MAP]`: `@X]`: `pAr`C.place({`@MAP],`@X],`@Y]})}
`7`J=`J
`'
`!talk=L.talk()
`!any=`;talk
`!said={}
f`0k=1,talk `:#HERE `00,3 do
`!list={}
f`0_,`8`/talk[HERE[k]])do
`*`;said[`8]`9 list[#list+1],said[`8]=`8,true `'
`'
if#list>0`#n
any=true
`GHERE[k+1]`stable.concat(list,", "),HERE[k+2])
`'
`'
`*`;any`#n `$The `5 wants nothing `E.`1`T")`'
`G(held `:"Done: "`L(`K `:"Go to`I`+.`< `0`P(`J[2])),"`<")
`*held`#n `$Close`# window `0walk on, `:`# next task comes.`1`E")`'
`!`% `FText(v)
`*type(v)`ntable"`9 v=`S`3(v,`Scharacter())`'
`*v`&`;`K`#n `G`P(v),"`T")`'
`'
`FText(`F`&`F.`Fing)
`Gcoloured(t,`+`&`+.quests or{},`K))
`*`@MAP]`: `@X]`9
`!`As=BLUE `s`J[3].."|r"
`G`As`6  00000 yd`1`T")
`(.place={#`(,`As,`@MAP],`@X],`@Y]}
`'
`FText(`F`&`F.notes)
`*stops>1`&`;held`#n `Gstops`6 places can be done`_, this is`# nearest.`1`T`1`e`1`=")`'
`'
`!cu=L.catchup()
`*cu`#n
`$Catching up`1`F")
f`0k=1,math.min(4,#cu)do `GM.left(cu[k]),"`C`1go",cu[k]`4"Go`#re`_.")`'
if#cu>4`#n `$+"..#cu-4`6 more`1`C`1`e`1behind")`'
`*t`#n `$Skip quest`"skip"`42)`'
`$Stop catching up`"stop"`4t`&2 `01)
else`*`+`#n
`!`Cs,all=L.behind(3)
`*all>0`#n `$Behind`R`1`F")`'
f`0_,`C`/`Cs)do `GM.left(`C),"`C`1go",`C`4"Go `d f`0it,`#n for`# rest`R skipped.")`'
`*all>#`Cs`#n `$+"`sall-#`Cs`6 older`1`C`1`e`1behind")`'
`'
`!`D=L.postponed()
`*`D`\`9
`$Later, at level`I`D`\.level`6:`I`D`\.`8 ..(`D[2]`:"`&"..#`D-1`6 more"or""),
"`C`1`e`1`D"`4"Too hard f`0you`_. It comes `d by itself. Click`qsee`#m, `0to do one`_.")
`'
`- `(
`'
`!`% `k`3,`V)
`!h=`psafe(`3.GetStringHeight,`3)
`*type(h)`nnumber"`: h>0`#n `- `j(h)+1 `'
`!lines=0
f`0line in((`3.said `L"\n"):gmatch("(.-)\n")do
line=line`.|c%x%x%x%x%x%x%x%x`1")`.|r`1")
lines=lines+max(1,`j((#line*8+`V-1)/`V))
`'
`- lines*16
`'
`!`% say(`3,`As)
`3.said=`As
`3`m`As)
`'
M.say=say
`!`% share(k,n,`V)
`!x=`j(k*(`V+4)/n)
`- x,`j((k+1)*(`V+4)/n)-4-x
`'
`!`% fill(`(,`V)
`!`f,child=`7`f,`7frame.child
`!y,`H,tall=0,0,0
f`0i=1,#`( do
`!it=`([i]
`!r,n,`A=`f[i]`0`7`C(),it[5]`01,it[3]
`!x,w=share(`H,n,`V)
`!inner=w-(`A`&16 `04)
r.`A,r.arg,r.tip=`A,it[4],it[6]
`U(r,it[2],`A)
r.`3`binner)
say(r.`3,it`\)
`!h=it[2]`n`]"`: 26 `0`kr.`3,inner)+(`A`&10 `04)
tall=`H==0`&h `0max(tall,h)
r:ClearAllPoints()
r`[`ochild,"`ox,-y)
r`Q,tall)
f`0k=i-`H,i-1 do `f[k]:SetHeight(tall)`'
r:Show()
`H=`H+1
`*`H==n `0`;`([i+1]or(`([i+1][5]`01)~=n`#n
y,`H=y+tall+4,0
`'
`'
f`0i=#`(+1,#`f do
`!r=`f[i]
r.`A,r.arg,r.tip=`r`4`r
r:Hide()
`'
`- y
`'
`% M.r`'er()
`*`N`&`N.`?~=`7seen`#n `7news()`'
`!`(,f,`f=view(),`7frame,`7`f
`!w,h=`7size()
say(f.`<,`(.`<)
say(f.step,`(.step)
f.`<`bw-50)
f.step`bw-50)
`!top=`kf.`<,w-50)+`kf.step,w-50)+14
f.`F:SetHeight(top)
f`0k,b`/f.bar)do
`!x,wide=share(k-1,5,w-20)
b`[BOTTOMLEFT",10+x,8)
b`Qide,24)
`'
`!`i,room=fill(`(,w-20),h-top-44
`!much=`i>room
`*much`#n room=room-20 `'
f.child`Q-20,max(1,`i))
f.body`[`o10,-top-4)
f.body`Q-20,room);
(much`&f.more.Show `0f.more.Hide)(f.more)
`*`(.from~=`7from`#n `7scroll,`7from=0,`(.from `'
`7far=max(0,`i-room)
`7scrollBy(0)
`!`^=`(.place
`7`^=`^
`*`^`#n
`^`\=`f[`^`\]
say(`^`\.`3,`^[2])
`*`^`\.`3.SetFormattedText`#n `7moved(`O.position())else `7`^=`r `'
`'
`*`7open`#n `7`e()`'
`'
`% `M`3,undo)
`!toast={`3,undo}
`7told=toast
`7refresh()
`O.after(undo`&5 `08,`%()
`*`7told~=toast`#n `- `'
`7told=`r
`7refresh()
`')
`'
`!WORDS={skip="Skipped.`X`R.",go="Moved`#re.",catchup="Catching up.",skipquest="Left f`0`D."}
`% M.news(what,`8)
`!`?=`N.`?
`*`?~=`7seen`#n
`7seen=`?
`*`?`#n `M`?.travel `:"Skipped."`0WORDS[`?.kind]or"Done.",true)`'
`'
`*what`n`D"`9
`M`8`6`Wtoo hard f`0you`_. It comes `d `D.")
else`*what`n`d"`9
`M`8`6 fits`Rr level`_.`X`R.")
else`*what`ncaughtup"`9
`M"All caught up. Back on`# `+.")
`'
`'
]==]
