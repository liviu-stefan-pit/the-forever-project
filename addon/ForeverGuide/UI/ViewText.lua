-- Generated from View.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.viewText = [==[
local 
items.group=
","button","
 then
 and 
add("
items
function 
end
route
 or 
,0.
if 
","title")
return
:SetPoint("
ForeverGuide
text
,nil,
 in ipairs(
:ClearAllPoints()
not 
here
 the 
TOPLEFT",
it[2]=="
UI.
then
","
column
guide
:gsub("
},{0.
card
r.rule
word
title
for 
steps
State.
:SetHeight(
style
total
width
and 
NS.
colour(
:SetWidth(
later
nil
:SetSize(
=true
[1]
spots
"alert"
:Hide()
:Show()
Reload
content
done
edit
sign
 .." 
={0.
[T.STEP]
floor
numbered
add(
".. 
Choose
f.body
fold
link
meters
panels
pool
small"
 is 
button
or 
it[
.from
[2]
and
=="
`
`!NS=`1NS
`-`NviewText`%loadstring`%`6`Ncompiling`$ `/ `)
`!UI,P,State,T=`NUI,`NProgress,`NState,`NRoute.T
`!call,`c,max=`;call,math.`c,math.max
`!M={}
`NUIView.UI=M
`!STYLES={
`E={1`,82,0},quest={1`,82,0},line`a77`,71`,59},`2`a95`,92`,84},small`a77`,71`,59},
head={1`,82,0},`7`a36,1`,42},`B={1`,91`,64},`j`a49`,7`,88},lead`a49`,7`,88},
goal`a95`,92`,84},`p`a95`,92`,84`,16`,11`,07},row`a95`,92`,84},w`7`a49`,7`,88},
}
`!CARDS={
now={{0.09`,065`,05`,94`A42`,33`,18`A77`,24`,2}},
step={{0.07`,055`,045`,88`A3`,24`,14`A42`,33`,18}},
tip={{0.05`,08`,11`,92`A2`,32`,42`A49`,7`,88}},
alert={{0.2`,06`,05`,94`A6`,22`,18`A88`,72`,35}},
`7={{0.05`,12`,07`,92`A2`,42`,26`A36`,75`,45}},
side={{0.07`,055`,045`,88`A3`,24`,14`A88`,58`,23}},
}
`!LIVE={`G`T,behind`T,`Q`T,`?s`T}
`!PAD,INSET=6,12
`!`(`Ot,r,g,b,a)(t.SetColorTexture`+t.SetTexture)(t,r,g,b,a)`)
`!`(`J(r,`J,`D)
`!s=STYLES[`J]
call(r.`2,"SetTextColor",s`U,s`t,s[3])
call(r.`2,"SetJustifyH",`J`v`p"`u"CENTER"or"LEFT")
call(r,"EnableMouse",`D~=`R`+r.tip~=`R)
`Or.back,s[4]`q0,s[5]`q0,s[6]`q0,s[4]`M0.95`+0)
`;rim(r,`J`v`p")
`-`J`vhead"`<
`-`6`C`$
`C=r:CreateTexture(`R,"ARTWORK")
`C`0BOTTOMLEFT",0,0)
`C`0BOTTOMRIGHT",0,0)
`C`I1)
`)
`O`C`,88`,72`,35`,55)
`C`Y
else`-`C`$
`C`X
`)
`-`J`v`j"`<
`-`6`;`]`$ `;`j()`)
`!`]=`;`]
`].url=P.h`uoffURL()
`]:SetParent(r)
`]:SetAllPoints(r)
`]:SetText(`].url)
call(`],"SetCursorPosition",0)
`]`Y
r.`j`T
else`-r.`j`$
r.`j=`R
`;`]`X
`)
`)
`!`(upper(s)`/(s`@^%l",string.upper))`)
`!`(plain(s)
`/(s`@\226\134\146`=>")`@\226\154\161%s*`=")
`@`%catalog verified:false`=")`@Catalog has no role tips%. `="))
`)
M.plain=plain
`!`(`d(`*,id)
`-type(`*.order)~="string"`< `/ `)
`!c=`;`d
`-`6c`+c.`*~=`*`+c.id~=id`$
`!key,`K,at=id,0,`R
`-id:sub(1,#`*.id+1)==`*.id ..":"`< key=id:sub(#`*.id+2)`)
`F`D in `*.order:gmatch("[^,]+")do
`K=`K+1
`-`D==key`+`D==id`$ at=`K `)
`)
c={`*=`*,id=id,n=at,`K=`K}
`;`d=c
`)
`/ c.n,c.`K
`)
`!HERE={"turnin`=H`Min `7: `=`7`=accept`=Take `7: `=`7`=`Q`=Later in`8`? (now`ofine too): `=`n,
"other`=Not on`8`*: `=`n}
`!`(view()
`!L=`NPlanner
`!`'={`E="`1",step="Horde 1-"..(`Ndata`%`Ndata.top`+50)}
`!`(`e`2,`J,`D,arg,n,tip,g,`^)`'[#`'+1]={`2,`J or"`2",`D,arg,n,tip,g,`^,`'.group}`)
`!`*,s=P.`*(),`Hsuggestion()
`!t,held,why
`-L`$ t,held,why=L.current()`)
`!coming=P.loading()
`!meta=`Ndata.packs
`!trip=t`%`6`Hoff`%L.trip()`q`R
`"`W
`!mark=`NMarks`%`NMarks.set(`6`Hoff`%`6held`%t,`*,add,trip)
`"`R
`-`;told`$
`"`W
`e`;told`U,"`B")
`-`;told`t`ML`%L.change`$ `&Undo`#undo")`)
`"`R
`)
`!away=`NLoader.reloadFor
`-away`$
`"`W
`e(meta[away]`Mmeta[away]`Uor"That `?").." was put away to save memory. `Z`8screen to open it.`=`B")
`&`Z`#reload"`32)
`&Not now`#noreload"`32)
`"`R
`)
`!`(h`uoff()
`""now"
`&Level `f`Ndata.top,"`E")
`&The `* `)s `7. The website: click`8line below, press Ctrl+C`%paste it into your browser:")
`&`=`j")
`&On`8website, Sync (with`8addon AdventureLog) ticks off what you have already `\.`=`n)
`&`g a `? to play `7`#page`=`?s")
`"`R
`)
`-s`%`Hseen`%`6`Hoff`$
`"`W
`eupper(plain(s.`2)`@ %-> `=: ")),"`B")
`F_,line`4not(s.kind`vnext"`Mt`%s.task==t)`Ms.lines or{})do `eplain(line))`)
`-s.url`$ `&`=`j")`)
`!moves=s.act`%s.act.`?
`-s.kind`vfirst"`qs.kind`vguess"`<
`&Follow this`#yes"`3moves`%3`+2)
`-moves`$ `&Not now`#no"`33)`)
`&`g another`#page`=`?s",moves`%3`+2)
else`-s.act`$
`&Yes`#yes"`3s.choose`%3`+2)
`&No`#no"`3s.choose`%3`+2)
`-s.choose`$ `&`g another`#page`=`?s",3)`)
else
`&OK`#yes")
`)
`"`R
`)
`""now"
`-`Hoff`vnone"`<
`&No `* yet`.
`&`1 has a `* for`8Horde only. T`7`onone for`8Alliance yet.")
`/ `'
else`-`Hoff`$
h`uoff()
`/ `'
else`-`6L`$
`&A part`omissing`.
`&`1`o`6installed completely. Install it again.")
`/ `'
`)
`"`R
`-`6`Nchar.tracker.known`$
`""tip"
`&Follow`8arrow`%do what`owritten `7. It moves on by itself.`=`B")
`&Got it`#known")
`)
`"`W
`-`Nlearned`+`Nshort or(`Nchar.trained`%`Nchar.trained.next)`< `NTrainer.`B(add,t)`)
`"`R
`!stops=0
`-`*`$
`!G,shown,_,_,_,n=L.at()
`-G`%shown`%why~="catchup"`< stops=n `)
`'.`E=`*.`E`_ `fmeta[`*.id]`t.."-`fmeta[`*.id][3]
`!`G,`7,last=0`3`R
`F_,row`4`*.tasks)do
`-row`b~=last`$ `G,last=`G+1,row`b`)
`-t`%last==t`b`< `7=`G `)
`)
`!n,`K=`R,`R
`-t`$ n,`K=`d(`*,t`b)`)
`-n`$ `7,`G=n,`K `)
`'.step=`7 `u("Step %d / %d"):format(`7,`G)`q`G`_`G"
`'.`\=`7`%`G>0 `u(`7-1)/`G`+`R
`)
`""now"
`-`6t`$
`-coming`$
`&One moment`.
`&Opening `fmeta[coming]`U..".")
else`-`6P.ready`$
`&One moment`.
`&Reading your quests.")
else`-P.isWaiting()`<
`e`*.`E`_is `\`.
`&`Z`8screen to open`8next `?.")
`&`Z`#reload")
else`-P.finished()`<
h`uoff()
else`-`*`$
`&Nothing left to do `7`.
`&What`oleft in `f`*.`E`_needs a quest you skipped. Catch up below,`+go on.")
`&Go on with`8next `?`#skip")
else`-next(`NLoader.inner.failed)`<
`&A `?`omissing`.
`&Its data`o`6in`8addon. `Z`8screen once. If that does `6help, install `1 again.")
`&`Z`#reload")
else
`&W`7 did you start?`.
`&`g your starting zone,`%the `? begins.")
`&`g`#page`=zones")
`)
else
`""`7"
`!talk=L.talk()
`!any=`6talk
`!said={}
`Fk=1,talk `u#HERE`+0,3 do
`!list={}
`F_,name`4talk[HERE[k]])do
`-`6said[name]`< list[#list+1],said[name]=name,true `)
`)
if#list>0`$
any`T
`eHERE[k+1].. table.concat(list,", "),HERE[k+2])
`)
`)
`-`6any`$ `&The `? wants nothing `7.`=`n)`)
`"`R
`;body(`',add,t,held,trip,`*,mark,stops)
`)
`""side"
`!cu=L.catchup()
`-cu`$
`&Catching up`=head")
`Fk=1,math.min(4,#cu)do `e`;left(cu[k]),"row`=go",cu[k]`3"Go t`7 now.")`)
if#cu>4`$ `&+"..#cu-4`_more`=row`=page`=behind")`)
`-t`$ `&Skip quest`#skip"`32)`)
`&Stop catching up`#stop"`3t`%2`+1)
else`-`*`$
`!rows,all=L.behind(3)
`-all>0`$ `&Behind you`=head")`)
`F_,row`4rows)do `e`;left(row),"row`=go",row`3"Go back `Fit,`$ for`8rest you skipped.")`)
`-all>#rows`$ `&+`fall-#rows`_older`=row`=page`=behind")`)
`)
`!`Q=L.postponed()
`-`Q`U`<
`&Later, at level `f`Q`U.level ..": `f`Q`U.name ..(`Q`t`u"`%"..#`Q-1`_more"or""),
"row`=page`=`Q"`3"Too hard `Fyou now. It comes back by itself. Click to see them,`+to do one now.")
`)
`/ `'
`)
`!`(height(`2,`L)
`!h=`Nsafe(`2.GetStringHeight,`2)
`-type(h)`vnumber"`Mh>0`$ `/ `c(h)+1 `)
`!lines=0
`Fline in((`2.said or"").."\n"):gmatch("(.-)\n")do
line=line`@|c%x%x%x%x%x%x%x%x`=")`@|r`=")
lines=lines+max(1,`c((#line*8+`L-1)/`L))
`)
`/ lines*16
`)
`!`(say(`2,`Ds)
`2.said=`Ds
`2:SetText(`Ds)
`)
M.say=say
`!`(share(k,n,`L)
`!x=`c(k*(`L+4)/n)
`/ x,`c((k+1)*(`L+4)/n)-4-x
`)
`!`(fill(`',`L)
`!`m,child,`l=`;`m,`;frame.child,`;`l
`!y,`>,tall,`k,used,gap=0,0,0,0,0,4
`!`B,top
`!clear=`;num(`Ndb.opacity,0,1,0)==0
`-`;`k`U`< `;ungauge()`)
`!`(shut()
`-`6`B`$ `/ `)
`-clear`$
y,`B,gap=y-gap+PAD+6`34
`/
`)
used=used+1
`!p,c=`l[used]`q`;panel(used),CARDS[`B]
y=y-gap+PAD
p`5
p`0`9child,"`90,-top)
p`S`L,y-top)
`Op.back,c`U`U,c`U`t,c`U[3],c`U[4])
`Op.rim,c`t`U,c`t`t,c`t[3],1)
`Op.rail,c[3]`U,c[3]`t,c[3][3],1)
p`Y
y,`B,gap=y+6`34
`)
`Fi=1,#`' do
`!it=`'[i]
`!r,n,`D=`m[i]`q`;row(),`r5]`q1,`r3]
`-`>==0`%`r9]~=`B`$
shut()
`-`r9]`MCARDS[`r9]]`< `B,top,gap=`r9],y,2 `)
`-`B`$ y=y+PAD `)
`)
`!x,w=share(`>,n,`B`%`L-INSET-6`+`L)
`-`B`$ x=x+INSET `)
`!inner,`^=w-(`D`%16`+4),`r8]
`!tight=`:row"`q`:quest"`q`:`n
r.`D,r.arg,r.tip=`D,`r4],`r6]
`J(r,`r2],`D)
`-`r7]`<
`k=`k+1
inner=`;gauge(r,`r7],`k,w,`^`%14`+0)
else`-`^`$
inner=w-26
r.`2`5
r.`2`0`9r,"`922,-2)
r.inset`T
else`-r.inset`$
r.inset=`R
r.`2`5
r.`2`0CENTER")
`)
`-`^`%`^~="in"`<
r.`^:SetTexture("Interface\\AddOns\\`1\\media\\`f`^)
r.`^`Y
else
r.`^`X
`)
`-`:quest"`M`>==0`%y>(`B`%top+PAD`+0)`< y=y+4 `)
r.`2`Pinner)
say(r.`2,it`U)
`!h=`:`j"`M26`+height(r.`2,inner)+(`r7]`M10 or(`:`p"`q`:head")`M10`+`D`%`6tight`%10`+4)
`-`:quest"`Mh<18`$ h=18 `)
tall=`>==0`%h`+max(tall,h)
r`5
r`0`9child,"`9x,-y)
r`Sw,tall)
`Fk=i-`>,i-1 do `m[k]`Itall)`)
r`Y
`>=`>+1
`-`>==n`+`6`'[i+1]or(`'[i+1][5]`q1)~=n`$
y,`>=y+tall+gap,0
`)
`)
shut()
`Fi=used+1,#`l do `l[i]`X`)
`Fi=#`'+1,#`m do
`!r=`m[i]
r.`D,r.arg,r.tip=`R`3`R
r`X
`)
`/ y
`)
`(M.r`)er()
`-`NPlanner`%`NPlanner.change~=`;seen`$ `;news()`)
`!`',f,`m=view(),`;frame,`;`m
`!w,h=`;size()
say(f.`E,`'.`E)
say(f.step,`'.step)
`!`\=`'.`\`+0
f.`\`Pmath.max(1,`c((w-22)*`\+0.5)));
(`\>0`%f.`\.Show`+f.`\.Hide)(f.`\)
f.`E`Pw-112)
f.step`Pw-112)
`!top=height(f.`E,w-112)+height(f.step,w-112)+22
f.head`Itop)
`!`i=`Nchar.tracker.`i=`T
`-`i`$ `',`'.goals,`'.places,`'`s={from=`'`s}`3`R,`'`s `)
say(f.`i.`2,`i `u"+"or"-")
`!`[,most=fill(`',w-20),h-top-12
`-`'.goals`+`;goals`$ `;watch(`'.goals)`)
`!much=`[>most
`!room=much`%most-20`+`;sizing`%most`+max(20,`[)
f.child`Sw-20,max(1,`[))
`h`0`910,-top-4)
`h`Sw-20,room)
`-`6`;sizing`$ f`I`i`%top+2`+top+12+room+(much`%20`+0))`)
`F_,b`4f.bar)do(`i`%b.Hide`+b.Show)(b)`);
(`i`%`h.Hide`+`h.Show)(`h);
(much`%`6`i`%f.more.Show`+f.more.Hide)(f.more)
`-`'`s~=`;from`$ `;scroll,`;from=0,`'`s `)
`;far=max(0,`[-room)
`;scrollBy(0)
`!`V=`'.places
`F_,spot`4`V or{})do
spot`U=`m[spot`U]
say(spot`U.`2,spot`t)
`)
`;`V=`V`%`V`U`M`V`U`U.`2.SetFormattedText`%`V`+`R
`-`;`V`$ `;moved(`Hposition())`)
`-LIVE[`;open]`< `;page()`)
`)
]==]
