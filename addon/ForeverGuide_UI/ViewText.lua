-- Generated from View.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.viewText = [==[
local 
","button","
add("
 the
 and 
function
items
end
ForeverGuide
","title")
if 
route
 in ipairs(
return 
or 
edit:SetScript("
,nil,
guide
","
text
:gsub("
,0.
UI.
edit
not 
title
here
row
State.
column
steps
and
word
then
:SetSize(w
line
NS.
 ".. 
 .." 
later
spots
style
width
Reload
add(
:SetPoint("
link
"):format(
:SetWidth(
Choose
meters
pool
 you
 screen
[1]
call(
content
floor
height(
meta[
or"")
plain
 is 
:SetText(
={0.
TOPLEFT",
page
s.kind=="
 to 
nil
`
`!NS=`)NS
`+`EviewText`%loadstring`%`9`Ecompiling`$n `.`(
`!UI,P,State,T=`EUI,`EProgress,`EState,`ERoute.T
`!call,`Z,max=`7call,math.`Z,math.max
`!M={}
`EUIView.UI=M
`!MUTED="|cffc4b496"
`!STYLES={
`:={1`691`664},`4`b95`692`684},small`b77`671`659},head`b88`672`635},
`;`b36,1`642`608`62`61},card={1`691`664`63`607`607},`O`b49`67`688},
goal`b95`692`684},button`b95`692`684`624`616`606},`<`b95`692`684`615`611`608},
}
`!`& colour(t,r,g,b,a)(t.SetColorTexture `/t.SetTexture)(t,r,g,b,a)`(
`!`& `O()
`!`8=CreateFrame("EditBox"`1`7frame)
`7`8=`8
`X`8,"SetAutoFocus",false)
`7font(`8)
`!back=`8:CreateTexture(`g,"BACKGROUND")
back:SetAllPoints()
colour(back`615`62`626,1)
`!all=`&(e)`Xe,"HighlightText")`(
`0OnTextChanged",`&(e)
`+e:GetText()~=e.url`$n e`ae.url)`(
`()
`0OnEscapePressed",`&(e)e:ClearFocus()`()
`0OnEditFocusGained",all)
`0OnMouseUp",all)
`(
`!`& `J(r,`J,`A)
`!s=STYLES[`J]
`Xr.`4,"SetTextColor",s`W,s[2],s[3])
`Xr.`4,"SetJustifyH",`J=="button"`@"CENTER"or"LEFT")
`Xr,"EnableMouse",`A~=`g `/r.tip~=`g)
colour(r.back,s[4]`/0,s[5]`/0,s[6]`/0,s[4]`@ 0.95 `/0)
`+`J=="`O"`B
`+`9`7`8`$n `O()`(
`!`8=`7`8
`8.url=P.h`@offURL()
`8:SetParent(r)
`8:SetAllPoints(r)
`8`a`8.url)
`X`8,"SetCursorPosition",0)
`8:Show()
r.`O=true
else`+r.`O`$n
r.`O=`g
`7`8:Hide()
`(
`(
`!`& upper(s)return(s`5^%l",string.upper))`(
`!`& `^(s)
return(s`5\226\134\146`3>")`5\226\154\161%s*`3")
`5`%catalog verified:false`3")`5Catalog has no role tips%. `3"))
`(
M.`^=`^
`& M.left(`<)
`.`^(`<.name)..(`<.ab`@oned `@" (ab`@oned)"`/`<.back `@" (fits`U now)"`].. MUTED`G`F`<.`?
..(`<.`?==1 `@" step"or" `?")..(`<.yards `@("  %d yd`P`<.yards)`]
..(`<.minutes `@("  about %d min`P`<.minutes)`]..(`<.`2 `@"  in`F`<.`2 `].."|r"
`(
`!HERE={"turnin`3H`@ in `;: `3`;`3accept`3Take `;: `3`;`3`H`3Later in`$ `2 (now`_fine too): `3small",
"other`3Not on`$ `,: `3small"}
`!`& view()
`!L=`EPlanner
`!`'={`:="`)",step="Horde 1-"..(`Edata`%`Edata.top `/50)}
`!`& `M`4,`J,`A,arg,n,tip,g)`'[#`'+1]={`4,`J or"`4",`A,arg,n,tip,g}`(
`!`,,s=P.`,(),`=suggestion()
`!t,held,why
`+L`$n t,held,why=L.current()`(
`!coming,fight=P.loading()
`+fight`$n t=`g `(
`!meta=`Edata.packs
`!trip=t`%`9`=off`%L.trip()`/`g
`!mark=`EMarks`%`EMarks.set(`9`=off`%`9held`%t,`,,add,trip)
`+`7told`$n
`M`7told`W,"card")
`+`7told[2]`@ L`%L.change`$n `#Undo`"undo")`(
`(
`!away=`ELoader.reloadFor
`+away`$n
`M(`\away]`@ `\away]`Wor"That `2").." was put away`fsave memory. `L`$`V`fopen it.`3card")
`#`L`"reload"`12)
`#Not now`"noreload"`12)
`(
`!`& h`@off()
`#Level`F`Edata.top,"`:")
`#The `, `(s `;. The website: click`$ `D below, press Ctrl+C`%paste it into`Ur b`<ser:")
`#`3`O")
`#On`$ website, Sync (with`$ addon AdventureLog) ticks off what`U have already done.`3small")
`#`R a `2`fplay `;`"`d`3`2s")
`(
`+s`%`=seen`%`9`=off`$n
`Mupper(`^(s.`4)`5 %-> `3: ")),"card")
f`/_,`D`-not(`enext"`@ t`%s.task==t)`@ s.`Ds or{})do `M`^(`D))`(
`+s.url`$n `#`3`O")`(
`!moves=s.act`%s.act.`2
`+`efirst"`/`eguess"`B
`#Follow this`"yes"`1moves`%3 `/2)
`+moves`$n `#Not now`"no"`13)`(
`#`R another`"`d`3`2s",moves`%3 `/2)
else`+s.act`$n
`#Yes`"yes"`1s.choose`%3 `/2)
`#No`"no"`1s.choose`%3 `/2)
`+s.choose`$n `#`R another`"`d`3`2s",3)`(
else
`#OK`"yes")
`(
`(
`+`=off=="none"`B
`#No `, yet`*
`#`) has a `, for`$ Horde only. T`;`_none for`$ Alliance yet.")
`.`'
else`+`=off`$n
h`@off()
`.`'
else`+`9L`$n
`#A part`_missing`*
`#`)`_`9installed completely. Install it again, `/tick every `) `D in`$ AddOns list of`$ character`V.")
`.`'
`(
`+`9`Echar.tracker.known`$n
`#Follow`$ ar`<`%do what`_written `;. It moves on by itself.`3card")
`#Got it`"known")
`(
`+`Elearned or(`Echar.trained`%`Echar.trained.next)`B `ETrainer.card(add,t)`(
`!stops=0
`+`,`$n
`!G,shown,_,_,_,n=L.at()
`+G`%shown`%why~="catchup"`B stops=n `(
`'.`:=`,.`:`G`F`\`,.id][2].."-".. `\`,.id][3]
`!`?,`;,last=0`1`g
f`/_,`<`-`,.tasks)do
`+`<[T.STEP]~=last`$n `?,last=`?+1,`<[T.STEP]`(
`+t`%last==t[T.STEP]`B `;=`? `(
`(
`'.step=`; `@("Step %d / %d`P`;,`?)`/`?`G`?"
`(
`+`9t`$n
`+coming`$n
`#One moment`*
`Mfight`%`\coming]`W.." opens when`$ fight`_over."or"Opening`F`\coming]`W..".")
else`+`9P.ready`$n
`#One moment`*
`#Reading`Ur quests.")
else`+P.isWaiting()`B
`M`,.`:`Gis done`*
`#`L`$`V`fopen`$ next `2.")
`#`L`"reload")
else`+P.finished()`B
h`@off()
else`+`,`$n
`#Nothing left`fdo `;`*
`#What`_left in`F`,.`:`Gneeds a quest`U skipped. Catch up below, `/go on.")
`#Go on with`$ next `2`"skip")
else`+next(`ELoader.inner.failed)`B
`#A `2`_missing`*
`#Its part of `) could `9be opened. `L`$`V once. If that does `9help, install `) again.")
`#`L`"reload")
else
`#W`; did`U start?`*
`#`R`Ur starting zone, `@`$ `2 begins.")
`#`R`"`d`3zones")
`(
else
`!talk=L.talk()
`!any=`9talk
`!said={}
f`/k=1,talk `@#HERE `/0,3 do
`!list={}
f`/_,name`-talk[HERE[k]])do
`+`9said[name]`B list[#list+1],said[name]=name,true `(
`(
if#list>0`$n
any=true
`MHERE[k+1].. table.concat(list,", "),HERE[k+2])
`(
`(
`+`9any`$n `#The `2 wants nothing `;.`3small")`(
`7body(`',add,t,held,trip,`,,mark,stops)
`(
`!cu=L.catchup()
`+cu`$n
`#Catching up`3head")
f`/k=1,math.min(4,#cu)do `MM.left(cu[k]),"`<`3go",cu[k]`1"Go`$re now.")`(
if#cu>4`$n `#+"..#cu-4`Gmore`3`<`3`d`3behind")`(
`+t`$n `#Skip quest`"skip"`12)`(
`#Stop catching up`"stop"`1t`%2 `/1)
else`+`,`$n
`!`<s,all=L.behind(3)
`+all>0`$n `#Behind`U`3head")`(
f`/_,`<`-`<s)do `MM.left(`<),"`<`3go",`<`1"Go back f`/it,`$n for`$ rest`U skipped.")`(
`+all>#`<s`$n `#+".. all-#`<s`Golder`3`<`3`d`3behind")`(
`(
`!`H=L.postponed()
`+`H`W`B
`#Later, at level`F`H`W.level ..":`F`H`W.name ..(`H[2]`@"`%"..#`H-1`Gmore"`],
"`<`3`d`3`H"`1"Too hard f`/you now. It comes back by itself. Click`fsee`$m, `/to do one now.")
`(
`.`'
`(
`!`& `[`4,`K)
`!h=`Esafe(`4.GetStringHeight,`4)
`+type(h)=="number"`@ h>0`$n `.`Z(h)+1 `(
`!`Ds=0
f`/`D in((`4.said `].."\n"):gmatch("(.-)\n")do
`D=`D`5|c%x%x%x%x%x%x%x%x`3")`5|r`3")
`Ds=`Ds+max(1,`Z((#`D*8+`K-1)/`K))
`(
`.`Ds*16
`(
`!`& say(`4,`As)
`4.said=`As
`4`a`As)
`(
M.say=say
`!`& share(k,n,`K)
`!x=`Z(k*(`K+4)/n)
`.x,`Z((k+1)*(`K+4)/n)-4-x
`(
`!`& fill(`',`K)
`!`T,child=`7`T,`7frame.child
`!y,`>,tall,`S=0,0,0,0
`+`7`S`W`B `7ungauge()`(
f`/i=1,#`' do
`!it=`'[i]
`!r,n,`A=`T[i]`/`7`<(),it[5]`/1,it[3]
`!x,w=share(`>,n,`K)
`!inner=w-(`A`%16 `/4)
r.`A,r.arg,r.tip=`A,it[4],it[6]
`J(r,it[2],`A)
`+it[7]`B
`S=`S+1
inner=`7gauge(r,it[7],`S,w)
`(
r.`4`Qinner)
say(r.`4,it`W)
`!h=it[2]=="`O"`@ 26 `/`[r.`4,inner)+(it[7]`@ 16 `/`A`%10 `/4)
tall=`>==0`%h `/max(tall,h)
r:ClearAllPoints()
r`N`cchild,"`cx,-y)
r`C,tall)
f`/k=i-`>,i-1 do `T[k]:SetHeight(tall)`(
r:Show()
`>=`>+1
`+`>==n `/`9`'[i+1]or(`'[i+1][5]`/1)~=n`$n
y,`>=y+tall+4,0
`(
`(
f`/i=#`'+1,#`T do
`!r=`T[i]
r.`A,r.arg,r.tip=`g`1`g
r:Hide()
`(
`.y
`(
`& M.r`(er()
`+`EPlanner`%`EPlanner.change~=`7seen`$n `7news()`(
`!`',f,`T=view(),`7frame,`7`T
`!w,h=`7size()
say(f.`:,`'.`:)
say(f.step,`'.step)
f.`:`Qw-50)
f.step`Qw-50)
`!top=`[f.`:,w-50)+`[f.step,w-50)+14
f.head:SetHeight(top)
f`/k,b`-f.bar)do
`!x,wide=share(k-1,5,w-20)
b`NBOTTOMLEFT",10+x,8)
b`Cide,24)
`(
`!`Y,room=fill(`',w-20),h-top-44
`+`'.goals `/`7goals`$n `7watch(`'.goals)`(
`!much=`Y>room
`+much`$n room=room-20 `(
f.child`C-20,max(1,`Y))
f.body`N`c10,-top-4)
f.body`C-20,room);
(much`%f.more.Show `/f.more.Hide)(f.more)
`+`'.from~=`7from`$n `7scroll,`7from=0,`'.from `(
`7far=max(0,`Y-room)
`7scrollBy(0)
`!`I=`'.places
f`/_,spot`-`I or{})do
spot`W=`T[spot`W]
say(spot`W.`4,spot[2])
`(
`7`I=`I`%`I`W`@ `I`W`W.`4.SetFormattedText`%`I `/`g
`+`7`I`$n `7moved(`=position())`(
`+`7open`$n `7`d()`(
`(
]==]
