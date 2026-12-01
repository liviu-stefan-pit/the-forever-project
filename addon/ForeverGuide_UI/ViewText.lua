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
UI.
name
then
and
 .."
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
card
arrival
or"")..
M.toast(
NS.Planner
State
plain
:SetSize(w
line
".. 
 you
NS.Route.
small
style
width
 is 
 It waits under Behind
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
 to 
NS.
nil
`
`!NS=`,NS
`*`qviewText`&loadstring`&`;`qcompiling`#n `- `'
`!UI,P,`N,T=`qUI,`qProgress,`q`N,`TT
`!call,`j,max=`6call,math.`j,math.max
`!M={}
`qUIView.UI=M
`!GOLD,GREEN,BLUE,MUTED,BRONZE="|cffffd24a`1|cff5dff6a`1|cff7eb3e0`1|cffc4b496`1|cffe0b85a"
`!STYLES={
`<={1`B91`B64},`3={0.95`B92`B84},`U={0.77`B71`B59},`F={0.88`B72`B35},
`E={0.36,1`B42`B08`B2`B1},`I={1`B91`B64`B3`B07`B07},`]={0.49`B7`B88},
button={0.95`B92`B84`B24`B16`B06},`C={0.95`B92`B84`B15`B11`B08},
}
`!`% colour(t,r,g,b,a)(t.SetColorTexture `0t.SetTexture)(t,r,g,b,a)`'
`!`% `]()
`!`>=CreateFrame("EditBox"`4`6frame)
`6`>=`>
`h`>,"SetAutoFocus",false)
`6font(`>)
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
`!`% `V(r,`V,`A)
`!s=STYLES[`V]
`hr.`3,"SetTextColor",s`\,s[2],s[3])
`hr.`3,"SetJustifyH",`V`nbutton"`9"CENTER"or"LEFT")
`hr,"EnableMouse",`A~=`r `0r.tip~=`r)
colour(r.`d,s[4]`00,s[5]`00,s[6]`00,s[4]`9 0.95 `00)
`*`V`n`]"`8
`*`;`6`>`#n `]()`'
`!`>=`6`>
`>.url=P.h`9offURL()
`>:SetParent(r)
`>:SetAllPoints(r)
`>`m`>.url)
`h`>,"SetCursorPosition",0)
`>:Show()
r.`]=true
else`*r.`]`#n
r.`]=`r
`6`>:Hide()
`'
`'
`!`% upper(s)`-(s`.^%l",string.upper))`'
`!`% `O(s)
`-(s`.\226\134\146`1>")`.\226\154\161%s*`1")
`.`&catalog verified:false`1")`.Catalog has no role tips%. `1"))
`'
M.`O=`O
`!`% coloured(t,quests,`J)
`!s,`7s=`O(`@TEXT]),{}
`!first=`@ACTIONS]`\
`*`J`#n
s=("\n`Rs)`.\n(%u[%a ]+:)`1\n`RBRONZE`:%1|r"):sub(2)
else`*first `9(first`\`nA"`0first`\`nT")`8
s=s`.^([^%(:\n]+)",GREEN`:%1|r",1)
`'
f`0_,a`/`@ACTIONS])do
`!m=quests[a`\`nI"`9 a[4]`0a`\:find("[ATC]")`9 a[2]`00]
`*m`&m[3]`8 `7s[#`7s+1]=m[3]`'
`'
table.sort(`7s,`%(a,b)`-#a>#b `')
`!used="|"
f`0_,`7`/`7s)do
`*`;used:find(`7,1,true)`8
used=used .. `7`:|"
`!`F,rest=s:match("^(|c.-|r)(.*)$")
s=(`F `K(rest `0s):gsub(`7`.%p`1%%%0"),GOLD`:%0|r")
`'
`'
`-(s`.%(%d+%.?%d*, ?%d+%.?%d*%)",BLUE`:%0|r"))
`'
`% M.left(`C)
`- `O(`C.`7)..(`C.ab`9oned `9" (ab`9oned)"`0`C.`d `9" (fits`S`_)"`K MUTED`:  `R`C.`=
..(`C.`===1 `9" step"or" `=")..(`C.yards `9("  %d yd`a`C.yards)or"")
..(`C.minutes `9("  about %d min`a`C.minutes)`K(`C.`5 `9"  in `R`C.`5 `K"|r"
`'
`!HERE={"turnin`1H`9 in `E: `1`E`1accept`1Take `E: `1`E`1`D`1Later in`# `5 (now`Xfine too): `1`U",
"other`1Not on`# `+: `1`U"}
`!`% view()
`!L=`M
`!`(={`<="`,",step="Horde 1-40"}
`!`% `G`3,`V,`A,arg,n,tip)`([#`(+1]={`3,`V or"`3",`A,arg,n,tip}`'
`!`+,s=P.`+(),`N.suggestion()
`!t,held,why
`*L`#n t,held,why=L.current()`'
`!coming,fight=P.loading()
`*fight`#n t=`r `'
`!meta=`qdata.packs
`*`6told`#n
`G`6told`\,"`I")
`*`6told[2]`9 L`&L.`?`#n `$Undo`"undo")`'
`'
`!away=`qLoader.reloadFor
`*away`#n
`G(`laway]`9 `laway]`\or"That `5").." was put away`psave memory. `Z`#`g`popen it.`1`I")
`$`Z`"reload"`42)
`$Not`_`"noreload"`42)
`'
`!`% h`9off()
`$Levels 40`&up`)
`$The `+ from level 40 on`Xon`# website f`0now. Click`# `Q below, press Ctrl+C`&paste it into`Sr b`Cser:")
`$`1`]")
`$On`# website, Sync (with`# addon AdventureLog) ticks off what`S have already done.`1`U")
`$`c a `5`pplay `E`"`e`1`5s")
`'
`*s`&`N.seen`&`;`N.off`#n
`Gupper(`O(s.`3)`. %-> `1: ")),"`I")
f`0_,`Q`/not(s.kind`nnext"`9 t`&s.task==t)`9 s.`Qs or{})do `G`O(`Q))`'
`*s.url`#n `$`1`]")`'
`!moves=s.act`&s.act.`5
`*s.kind`nfirst"`0s.kind`nguess"`8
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
`*`N.off`nnone"`8
`$No `+ yet`)
`$`, has a `+ for`# Horde only. T`E`Xnone for`# Alliance yet.")
`- `(
else`*`N.off`#n
h`9off()
`- `(
else`*`;L`#n
`$A part`Xmissing`)
`$`,`X`;installed completely. Install it again, `0tick every `, `Q in`# AddOns list of`# character`g.")
`- `(
`'
`*`;`qchar.tracker.known`#n
`$Follow`# ar`C`&do what`Xwritten `E. It moves on by itself.`1`I")
`$Got it`"known")
`'
`!stops=0
`*`+`#n
`!G,shown,_,_,_,n=L.at()
`*G`&shown`&why~="catchup"`8 stops=n `'
`(.`<=`+.`<`:  `R`l`+.id][2].."-`R`l`+.id][3]
`!`=,`E,last=0`4`r
f`0_,`C`/`+.tasks)do
`*`C[T.STEP]~=last`#n `=,last=`=+1,`C[T.STEP]`'
`*t`&last==`@STEP]`8 `E=`= `'
`'
`(.step=`E `9("Step %d / %d`a`E,`=)`0`=`: `="
`'
`*`;t`#n
`*coming`#n
`$One moment`)
`Gfight`&`lcoming]`\.." opens when`# fight`Xover."or"Opening `R`lcoming]`\..".")
else`*`;P.ready`#n
`$One moment`)
`$Reading`Sr quests.")
else`*P.isWaiting()`8
`G`+.`<`:`Xdone`)
`$`Z`#`g`popen`# next `5.")
`$`Z`"reload")
else`*P.finished()`8
h`9off()
else`*`+`#n
`$Nothing left`pdo `E`)
`$What`Xleft in `R`+.`<`: needs a quest`S skipped. Catch up below, `0go on.")
`$Go on with`# next `5`"skip")
else`*next(`qLoader.inner.failed)`8
`$A `5`Xmissing`)
`$Its part of `, could `;be opened. `Z`#`g once. If that does `;help, install `, again.")
`$`Z`"reload")
else
`$W`E did`S start?`)
`$`c`Sr starting zone, `9`# `5 begins.")
`$`c`"`e`1zones")
`'
else
`!`F=`+`&`+.`=[`@STEP]]
`!`J=`Tflag(`F,"A")
`(.from=`@STEP].. `@IDX]
`!`I=`6`I
`*`;`I `0`I`\~=t`#n
`I={t,L.`7(t),`@MAP]`9 `@X]`9 `qAr`C.place({`@MAP],`@X],`@Y]})}
`6`I=`I
`'
`!talk=L.talk()
`!any=`;talk
`!said={}
f`0k=1,talk `9#HERE `00,3 do
`!list={}
f`0_,`7`/talk[HERE[k]])do
`*`;said[`7]`8 list[#list+1],said[`7]=`7,true `'
`'
if#list>0`#n
any=true
`GHERE[k+1].. table.concat(list,", "),HERE[k+2])
`'
`'
`*`;any`#n `$The `5 wants nothing `E.`1`U")`'
`G(held `9"Done: "`K(`J `9"Go`p`R`+.`< `0`O(`I[2])),"`<")
`*held`#n `$Close`# window `0walk on, `9`# next task comes.`1`E")`'
`!`% `FText(v)
`*type(v)`ntable"`8 v=`T`3(v,`Tcharacter())`'
`*v`&`;`J`#n `G`O(v),"`U")`'
`'
`FText(`F`&`F.`Fing)
`Gcoloured(t,`+`&`+.quests or{},`J))
`*`@MAP]`9 `@X]`8
`!`As=BLUE .. `I[3].."|r"
`G`As`:  00000 yd`1`U")
`(.place={#`(,`As,`@MAP],`@X],`@Y]}
`'
`FText(`F`&`F.notes)
`*stops>1`&`;held`#n `Gstops`: places can be done`_, this is`# nearest.`1`U`1`e`1`=")`'
`'
`!cu=L.catchup()
`*cu`#n
`$Catching up`1`F")
f`0k=1,math.min(4,#cu)do `GM.left(cu[k]),"`C`1go",cu[k]`4"Go`#re`_.")`'
if#cu>4`#n `$+"..#cu-4`: more`1`C`1`e`1behind")`'
`*t`#n `$Skip quest`"skip"`42)`'
`$Stop catching up`"stop"`4t`&2 `01)
else`*`+`#n
`!`Cs,all=L.behind(3)
`*all>0`#n `$Behind`S`1`F")`'
f`0_,`C`/`Cs)do `GM.left(`C),"`C`1go",`C`4"Go `d f`0it,`#n for`# rest`S skipped.")`'
`*all>#`Cs`#n `$+`Rall-#`Cs`: older`1`C`1`e`1behind")`'
`'
`!`D=L.postponed()
`*`D`\`8
`$Later, at level `R`D`\.level`:: `R`D`\.`7 ..(`D[2]`9"`&"..#`D-1`: more"or""),
"`C`1`e`1`D"`4"Too hard f`0you`_. It comes `d by itself. Click`psee`#m, `0to do one`_.")
`'
`- `(
`'
`!`% `k`3,`W)
`!h=`qsafe(`3.GetStringHeight,`3)
`*type(h)`nnumber"`9 h>0`#n `- `j(h)+1 `'
`!`Qs=0
f`0`Q in((`3.said `K"\n"):gmatch("(.-)\n")do
`Q=`Q`.|c%x%x%x%x%x%x%x%x`1")`.|r`1")
`Qs=`Qs+max(1,`j((#`Q*8+`W-1)/`W))
`'
`- `Qs*16
`'
`!`% say(`3,`As)
`3.said=`As
`3`m`As)
`'
M.say=say
`!`% share(k,n,`W)
`!x=`j(k*(`W+4)/n)
`- x,`j((k+1)*(`W+4)/n)-4-x
`'
`!`% fill(`(,`W)
`!`f,child=`6`f,`6frame.child
`!y,`H,tall=0,0,0
f`0i=1,#`( do
`!it=`([i]
`!r,n,`A=`f[i]`0`6`C(),it[5]`01,it[3]
`!x,w=share(`H,n,`W)
`!inner=w-(`A`&16 `04)
r.`A,r.arg,r.tip=`A,it[4],it[6]
`V(r,it[2],`A)
r.`3`binner)
say(r.`3,it`\)
`!h=it[2]`n`]"`9 26 `0`kr.`3,inner)+(`A`&10 `04)
tall=`H==0`&h `0max(tall,h)
r:ClearAllPoints()
r`[`ochild,"`ox,-y)
r`P,tall)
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
`*`M`&`M.`?~=`6seen`#n `6news()`'
`!`(,f,`f=view(),`6frame,`6`f
`!w,h=`6size()
say(f.`<,`(.`<)
say(f.step,`(.step)
f.`<`bw-50)
f.step`bw-50)
`!top=`kf.`<,w-50)+`kf.step,w-50)+14
f.`F:SetHeight(top)
f`0k,b`/f.bar)do
`!x,wide=share(k-1,5,w-20)
b`[BOTTOMLEFT",10+x,8)
b`Pide,24)
`'
`!`i,room=fill(`(,w-20),h-top-44
`!much=`i>room
`*much`#n room=room-20 `'
f.child`P-20,max(1,`i))
f.body`[`o10,-top-4)
f.body`P-20,room);
(much`&f.more.Show `0f.more.Hide)(f.more)
`*`(.from~=`6from`#n `6scroll,`6from=0,`(.from `'
`6far=max(0,`i-room)
`6scrollBy(0)
`!`^=`(.place
`6`^=`^
`*`^`#n
`^`\=`f[`^`\]
say(`^`\.`3,`^[2])
`*`^`\.`3.SetFormattedText`#n `6moved(`N.position())else `6`^=`r `'
`'
`*`6open`#n `6`e()`'
`'
`% `L`3,undo)
`!toast={`3,undo}
`6told=toast
`6refresh()
`N.after(undo`&5 `08,`%()
`*`6told~=toast`#n `- `'
`6told=`r
`6refresh()
`')
`'
`!WORDS={skip="Skipped.`Y`S.",go="Moved`#re.",catchup="Catching up.",skipquest="Left f`0`D."}
`% M.news(what,`7)
`!`?=`M.`?
`*`?~=`6seen`#n
`6seen=`?
`*`?`#n `L`?.travel `9"Skipped."`0WORDS[`?.kind]or"Done.",true)`'
`'
`*what`n`D"`8
`L`7`:`Xtoo hard f`0you`_. It comes `d `D.")
else`*what`n`d"`8
`L`7`: fits`Sr level`_.`Y`S.")
else`*what`ncaughtup"`8
`L"All caught up. Back on`# `+.")
`'
`'
]==]
