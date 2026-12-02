-- Generated from View.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.viewText = [==[
local 
","button","
add("
 and 
 then
function
items
end
ForeverGuide
 or 
","title")
 in ipairs(
if 
 the 
route
return 
,nil,
edit:SetScript("
guide
","
not 
text
:gsub("
UI.
edit
here
row
title
for 
,0.
State.
column
steps
and
word
NS.
then
:SetSize(w
line
 ".. 
 .." 
later
spots
style
width
Reload
content
add(
:SetHeight(
:SetPoint("
link
"):format(
:SetWidth(
Choose
f.body
meters
pool
[1]
call(
floor
height(
meta[
or"")
plain
 is 
:SetText(
TOPLEFT",
from
page
s.kind=="
 you 
nil
 to 
or 
 in
`
`!NS=`)NS
`-`DviewText`$loadstring`$`5`Dcompiling`% `0`(
`!UI,P,State,T=`DUI,`DProgress,`DState,`DRoute.T
`!call,`\,max=`8call,math.`\,math.max
`!M={}
`DUIView.UI=M
`!MUTED="|cffc4b496"
`!STYLES={
`<={1`>82,0},`6={0.92`>92`>92},small={0.7`>7`>7},head={1`>82,0},
`:={0.36,1`>42`>08`>2`>1},card={1`>91`>64`>3`>07`>07},`S={0.49`>7`>88},
goal={0.82`>82`>82},button={0.95`>92`>84`>24`>16`>06},`;={0.82`>82`>82},
}
`!`& colour(t,r,g,b,a)(t.SetColorTexture`*t.SetTexture)(t,r,g,b,a)`(
`!`& `S()
`!`9=CreateFrame("EditBox"`1`8frame)
`8`9=`9
`[`9,"SetAutoFocus",false)
`8font(`9)
`!back=`9:CreateTexture(`i,"BACKGROUND")
back:SetAllPoints()
colour(back`>15`>2`>26,1)
`!all=`&(e)`[e,"HighlightText")`(
`2OnTextChanged",`&(e)
`-e:GetText()~=e.url`% e`ce.url)`(
`()
`2OnEscapePressed",`&(e)e:ClearFocus()`()
`2OnEditFocusGained",all)
`2OnMouseUp",all)
`(
`!`& `L(r,`L,`C)
`!s=STYLES[`L]
`[r.`6,"SetTextColor",s`Z,s[2],s[3])
`[r.`6,"SetJustifyH",`L=="button"`B"CENTER"or"LEFT")
`[r,"EnableMouse",`C~=`i`*r.tip~=`i)
colour(r.back,s[4]`k0,s[5]`k0,s[6]`k0,s[4]`B 0.8`*0)
`-`L=="`S"`E
`-`5`8`9`% `S()`(
`!`9=`8`9
`9.url=P.h`BoffURL()
`9:SetParent(r)
`9:SetAllPoints(r)
`9`c`9.url)
`[`9,"SetCursorPosition",0)
`9:Show()
r.`S=true
else`-r.`S`%
r.`S=`i
`8`9:Hide()
`(
`(
`!`& upper(s)return(s`7^%l",string.upper))`(
`!`& `a(s)
return(s`7\226\134\146`4>")`7\226\154\161%s*`4")
`7`$catalog verified:false`4")`7Catalog has no role tips%. `4"))
`(
M.`a=`a
`& M.left(`;)
`0`a(`;.name)..(`;.ab`Boned `B" (ab`Boned)"`k`;.back `B" (fits`hnow)"`_.. MUTED`I`H`;.`A
..(`;.`A==1 `B" step"or" `A")..(`;.yards `B("  %d yd`T`;.yards)`_
..(`;.minutes `B("  about %d min`T`;.minutes)`_..(`;.`3 `B" `l`H`;.`3 `_.."|r"
`(
`!HERE={"turnin`4H`B`l `:: `4`:`4accept`4Take `:: `4`:`4`J`4Later`l`.`3 (now`bfine too): `4small",
"other`4Not on`.`/: `4small"}
`!`& view()
`!L=`DPlanner
`!`'={`<="`)",step="Horde 1-"..(`Ddata`$`Ddata.top`*50)}
`!`& `P`6,`L,`C,arg,n,tip,g)`'[#`'+1]={`6,`L or"`6",`C,arg,n,tip,g}`(
`!`/,s=P.`/(),`?suggestion()
`!t,held,why
`-L`% t,held,why=L.current()`(
`!coming,fight=P.loading()
`-fight`% t=`i `(
`!meta=`Ddata.packs
`!trip=t`$`5`?off`$L.trip()`k`i
`!mark=`DMarks`$`DMarks.set(`5`?off`$`5held`$t,`/,add,trip)
`-`8told`%
`P`8told`Z,"card")
`-`8told[2]`B L`$L.change`% `#Undo`"undo")`(
`(
`!away=`DLoader.reloadFor
`-away`%
`P(`^away]`B `^away]`Zor"That `3").." was put away`jsave memory. `N`.screen`jopen it.`4card")
`#`N`"reload"`12)
`#Not now`"noreload"`12)
`(
`!`& h`Boff()
`#Level`H`Ddata.top,"`<")
`#The `/ `(s `:. The website: click`.`G below, press Ctrl+C`$paste it`lto your b`;ser:")
`#`4`S")
`#On`.website, Sync (with`.addon AdventureLog) ticks off what`hhave already done.`4small")
`#`V a `3`jplay `:`"`f`4`3s")
`(
`-s`$`?seen`$`5`?off`%
`Pupper(`a(s.`6)`7 %-> `4: ")),"card")
`=_,`G`,not(`gnext"`B t`$s.task==t)`B s.`Gs or{})do `P`a(`G))`(
`-s.url`% `#`4`S")`(
`!moves=s.act`$s.act.`3
`-`gfirst"`k`gguess"`E
`#Follow this`"yes"`1moves`$3`*2)
`-moves`% `#Not now`"no"`13)`(
`#`V another`"`f`4`3s",moves`$3`*2)
else`-s.act`%
`#Yes`"yes"`1s.choose`$3`*2)
`#No`"no"`1s.choose`$3`*2)
`-s.choose`% `#`V another`"`f`4`3s",3)`(
else
`#OK`"yes")
`(
`(
`-`?off=="none"`E
`#No `/ yet`+
`#`) has a `/ for`.Horde only. T`:`bnone for`.Alliance yet.")
`0`'
else`-`?off`%
h`Boff()
`0`'
else`-`5L`%
`#A part`bmissing`+
`#`)`b`5installed completely. Install it again,`*tick every `) `G`l`.AddOns list of`.character screen.")
`0`'
`(
`-`5`Dchar.tracker.known`%
`#Follow`.ar`;`$do what`bwritten `:. It moves on by itself.`4card")
`#Got it`"known")
`(
`-`Dlearned`*`Dshort or(`Dchar.trained`$`Dchar.trained.next)`E `DTrainer.card(add,t)`(
`!stops=0
`-`/`%
`!G,shown,_,_,_,n=L.at()
`-G`$shown`$why~="catchup"`E stops=n `(
`'.`<=`/.`<`I`H`^`/.id][2].."-".. `^`/.id][3]
`!`A,`:,last=0`1`i
`=_,`;`,`/.tasks)do
`-`;[T.STEP]~=last`% `A,last=`A+1,`;[T.STEP]`(
`-t`$last==t[T.STEP]`E `:=`A `(
`(
`'.step=`: `B("Step %d / %d`T`:,`A)`k`A`I`A"
`(
`-`5t`%
`-coming`%
`#One moment`+
`Pfight`$`^coming]`Z.." opens when`.fight`bover."or"Opening`H`^coming]`Z..".")
else`-`5P.ready`%
`#One moment`+
`#Reading your quests.")
else`-P.isWaiting()`E
`P`/.`<`Iis done`+
`#`N`.screen`jopen`.next `3.")
`#`N`"reload")
else`-P.finished()`E
h`Boff()
else`-`/`%
`#Nothing left`jdo `:`+
`#What`bleft`l`H`/.`<`Ineeds a quest`hskipped. Catch up below,`*go on.")
`#Go on with`.next `3`"skip")
else`-next(`DLoader.inner.failed)`E
`#A `3`bmissing`+
`#Its part of `) could `5be opened. `N`.screen once. If that does `5help,`lstall `) again.")
`#`N`"reload")
else
`#W`: did`hstart?`+
`#`V your starting zone,`$the `3 begins.")
`#`V`"`f`4zones")
`(
else
`!talk=L.talk()
`!any=`5talk
`!said={}
`=k=1,talk `B#HERE`*0,3 do
`!list={}
`=_,name`,talk[HERE[k]])do
`-`5said[name]`E list[#list+1],said[name]=name,true `(
`(
if#list>0`%
any=true
`PHERE[k+1].. table.concat(list,", "),HERE[k+2])
`(
`(
`-`5any`% `#The `3 wants nothing `:.`4small")`(
`8body(`',add,t,held,trip,`/,mark,stops)
`(
`!cu=L.catchup()
`-cu`%
`#Catching up`4head")
`=k=1,math.min(4,#cu)do `PM.left(cu[k]),"`;`4go",cu[k]`1"Go t`: now.")`(
if#cu>4`% `#+"..#cu-4`Imore`4`;`4`f`4behind")`(
`-t`% `#Skip quest`"skip"`12)`(
`#Stop catching up`"stop"`1t`$2`*1)
else`-`/`%
`!`;s,all=L.behind(3)
`-all>0`% `#Behind you`4head")`(
`=_,`;`,`;s)do `PM.left(`;),"`;`4go",`;`1"Go back `=it,`% for`.rest`hskipped.")`(
`-all>#`;s`% `#+".. all-#`;s`Iolder`4`;`4`f`4behind")`(
`(
`!`J=L.postponed()
`-`J`Z`E
`#Later, at level`H`J`Z.level ..":`H`J`Z.name ..(`J[2]`B"`$"..#`J-1`Imore"`_,
"`;`4`f`4`J"`1"Too hard `=you now. It comes back by itself. Click`jsee them,`*to do one now.")
`(
`0`'
`(
`!`& `]`6,`M)
`!h=`Dsafe(`6.GetStringHeight,`6)
`-type(h)=="number"`B h>0`% `0`\(h)+1 `(
`!`Gs=0
`=`G`l((`6.said `_.."\n"):gmatch("(.-)\n")do
`G=`G`7|c%x%x%x%x%x%x%x%x`4")`7|r`4")
`Gs=`Gs+max(1,`\((#`G*8+`M-1)/`M))
`(
`0`Gs*16
`(
`!`& say(`6,`Cs)
`6.said=`Cs
`6`c`Cs)
`(
M.say=say
`!`& share(k,n,`M)
`!x=`\(k*(`M+4)/n)
`0x,`\((k+1)*(`M+4)/n)-4-x
`(
`!`& fill(`',`M)
`!`Y,child=`8`Y,`8frame.child
`!y,`@,tall,`X=0,0,0,0
`-`8`X`Z`E `8ungauge()`(
`=i=1,#`' do
`!it=`'[i]
`!r,n,`C=`Y[i]`k`8`;(),it[5]`k1,it[3]
`!x,w=share(`@,n,`M)
`!inner=w-(`C`$16`*4)
r.`C,r.arg,r.tip=`C,it[4],it[6]
`L(r,it[2],`C)
`-it[7]`E
`X=`X+1
inner=`8gauge(r,it[7],`X,w)
`(
r.`6`Uinner)
say(r.`6,it`Z)
`!h=it[2]=="`S"`B 26`*`]r.`6,inner)+(it[7]`B 6`*`C`$it[2]~="`;"`B 10`*4)
tall=`@==0`$h`*max(tall,h)
r:ClearAllPoints()
r`R`dchild,"`dx,-y)
r`F,tall)
`=k=i-`@,i-1 do `Y[k]`Qtall)`(
r:Show()
`@=`@+1
`-`@==n`*`5`'[i+1]or(`'[i+1][5]`k1)~=n`%
y,`@=y+tall+4,0
`(
`(
`=i=#`'+1,#`Y do
`!r=`Y[i]
r.`C,r.arg,r.tip=`i`1`i
r:Hide()
`(
`0y
`(
`& M.r`(er()
`-`DPlanner`$`DPlanner.change~=`8seen`% `8news()`(
`!`',f,`Y=view(),`8frame,`8`Y
`!w,h=`8size()
say(f.`<,`'.`<)
say(f.step,`'.step)
f.`<`Uw-50)
f.step`Uw-50)
`!top=`]f.`<,w-50)+`]f.step,w-50)+14
f.head`Qtop)
`=k,b`,f.bar)do
`!x,wide=share(k-1,5,w-20)
b`RBOTTOMLEFT",10+x,8)
b`Fide,24)
`(
`!fold=`Dchar.tracker.fold==true
`-fold`% `',`'.goals,`'.places,`'.`e={`e=`'.`e}`1`i,`'.`e `(
`!`O,most=fill(`',w-20),h-top-44
`-`'.goals`*`8goals`% `8watch(`'.goals)`(
`!much=`O>most
`!room=much`$most-20`*`8sizing`$most`*max(20,`O)
f.child`F-20,max(1,`O))
`W`R`d10,-top-4)
`W`F-20,room)
`-`5`8sizing`% f`Qfold`$top+2`*top+44+room+(much`$20`*0))`(
`=_,b`,f.bar)do(fold`$b.Hide`*b.Show)(b)`(;
(fold`$`W.Hide`*`W.Show)(`W);
(much`$`5fold`$f.more.Show`*f.more.Hide)(f.more)
`-`'.`e~=`8`e`% `8scroll,`8`e=0,`'.`e `(
`8far=max(0,`O-room)
`8scrollBy(0)
`!`K=`'.places
`=_,spot`,`K or{})do
spot`Z=`Y[spot`Z]
say(spot`Z.`6,spot[2])
`(
`8`K=`K`$`K`Z`B `K`Z`Z.`6.SetFormattedText`$`K`*`i
`-`8`K`% `8moved(`?position())`(
`-`8open`% `8`f()`(
`(
]==]
