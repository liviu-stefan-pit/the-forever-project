-- Generated from Cold.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.coldText = [==[
local 
then return 
 in ipairs(
function 
end
and 
then
if not 
return 
char
for 
quests
pack
 in pairs(
tasks
if 
false
true
ACTIONS
.start
NS.
class
[id]
t[T.
=questOf(a)
={},
matches
)do
not 
=nil
addonVersion()
dungeons
route
dropped
Loader
filter
STEP]
meta(id)
race
row[T.
notes
left
W.stash
actions
g.info[
+1]=
isPassed
othersDone
steps
table
=="
M.tellReload(
or 
abandoned
before[T.
blockedBy
db.loader
localRace
questStep
safe(
tonumber(
P.recompute(
kept
waiting
.last[i]
.slot[q]
first
floor
never[f]
nil
={}
start
 and
`
`!NS=ForeverGuideNS
`0`5coldText `&loadstring `&`=`5compiling `"`%
`!safe,State,Route,`C,P=`5safe,`5State,`5Route,`5`C,`5Progress
`!`e=math.`e
`!T=Route.T
`!R`h
`5Cold.Route=R
`!RACES={Scourge="Undead"}
`$R`4(`*)
`!D=`5data or{}
`+_,key`#{"`i","detected"}`<
`!id=`5`* `&`5`*[key]
`0id `&D.chains `&D.chains`7`"id `%
`%
`)D`4s `&`*.`G `&D`4s[`*.`G]`U`g
`%
`$R.`*acter()
`!`Z,`GFile=`\UnitRace,"player")
`!_,`6File=`\UnitClass,"player")
`!`is=`5data `&`5data`4s or{}
`!`G=RACES[`GFile or""]`U`GFile
`0`G `&`=`is[`G]`&`Z `&`is[`Z]`' `G=`Z `%
`!`6=type(`6File)`Sstring"and(`6File:sub(1,1):upper().. `6File:sub(2):lower())`U`g
`!`*={`G=`G,`6=`6}
`*`4=R`4(`*)
`)`*
`%
`!`$termMatches(term,`*)
`!negate=term:sub(1,1)`S!"
`0negate `' term=term:sub(2)`%
`!ok=`2
`+kind,value in term:gmatch("(%a):([^+]+)"`<
`0kind`Sr"`'
`0`*.`G~=value `' ok=`1 `%
else`0kind`Sc"`'
`0`*.`6~=value `' ok=`1 `%
else`0`*`4~`> `&`*`4~=value `'
ok=`1
`%
`%
`0negate `"`=ok `%
`)ok
`%
`$R.`;(`D,`*)
`(`D `"`2 `%
`0`D.`6es `&`*.`6 `'
`!ok=`1
`+_,c`#`D.`6es`<
`0c==`*.`6 `' ok=`2 `%
`%
`(ok `"`1 `%
`%
if#`D==0 `Unot(`*.`G `U`*.`6 `U`*`4)`"`2 `%
`+_,group`#`D`<
`!all=`2
`+_,term`#group`<
`(termMatches(term,`*)`' all=`1 `%
`%
`0all `"`2 `%
`%
`)`1
`%
`!`;=R.`;
`!`$headVisible(head,`@)
`!flags=head `&head.flags
`(flags `"`2 `%
`(`@ `&flags:find("D",1,`2)`"`1 `%
`)not(`@ `&flags:find("[OB]"))
`%
`$R.text(text,`*)
`0type(text)~="`R"`"text `%
`!lines`h
`+_,l`#text`<
lines[#lines`N`;(l[2],`*)`&l[1]`Ul[3]
`%
return#lines>0 `&`R.concat(lines,"\n")`U`g
`%
`!`$rowFor(t,`*,`B,before)
`!`L,`Ded=`8`3],`1
`+_,a`#`L`<
`0a.f `&`=`;(a.f,`*)`' `Ded=`2 `%
`%
`!placed=`;(`8GOTO_FILTER],`*)
`(`Ded `&placed `&type(`8TEXT])~="`R"`"t `%
`!row,`_`:{}
`+k,v`.t`< row[k]=v `%
`+_,a`#`L`<
`0`;(a.f,`*)`'
`_[#`_`Na
else
`!list=`B[`8`E]
`(list `'
list`h
`B[`8`E]=list
`%
list[#list`Na
`%
`%
if#`_==0`j(#`L>0 `U`=placed)`"`g `%
`(placed `'
`HMAP],`HX],`HY]`>,`g,`g
`0before `&`W`E==`8`E`'
`HMAP],`HX],`HY]=`WMAP],`WX],`WY]
`%
`%
`H`3]=`_
`HTEXT]=R.text(`8TEXT],`*)or""
`)row
`%
`!`$training(t,`*)
`!a=`8`3][1]
`(a `Ua[1]~="L"`Unot(a[2]`Ua[3])`"t `%
`!id,name,map,x,y
`0type(a[2])`Sstring"`&`*.`6 `'
id,name,map,x,y=(";".. a[2]):match(";".. `*.`6 ..":(%d+):([^:]+):(%d+):([%d%.]+):([%d%.]+)")
`(id `&a[3]`"`g `%
`8`3]={{"L",`]id),a[3]}}
`%
`0id `'
`8MAP],`8X],`8Y]=`]map),`]x),`]y)
else`0a[3]`&`8TEXT]`S"`'
`8MAP],`8X],`8Y]`>,`g,`g
`%
`0a[3]`&`8TEXT]`S"`'
`8TEXT]=(name `&name .." (".. x ..", ".. y ..")"or"Your `6 trainer")..": train your abilities."
`%
`)t
`%
`!`$slim(`-,`*)
`0not(`*.`G `&`*.`6)`"`%
`!who,`_,never={`G=`*.`G,`6=`*.`6},{},{}
`!`$mine(f)
`0`f=`> `'
`f=`1
`+_,group`#f`<
`+_,term`#group`<
`0term:find("s:",1,`2)`"`2 `%
`%
`%
`f=`=`;(f,who)
`%
`)`=`f
`%
`+_,t`#`-.`/`<
`(`8FILTER]`Umine(`8FILTER])`' `_[#`_`Nt `%
`%
`!seen`h
`+_,t`#`_`< seen[`8`E]=`2 `%
`+id,head`.`-.`Q`<
`(seen`7`&`=head.merged `' `-.`Q`7`> `%
`%
`!used,M`:`-.`, or{}
`!`$need(q)
`0q `&M[q]`&`=used[q]`'
used[q]=M[q]
`+field=4,6 do
`+_,other`#M[q][field]or{}`< need(other)`%
`%
need(M[q][7])
`%
`%
`+_,t`#`_`<
`+_,a`#`8`3]`< need(a[1]`SI"`&a[4]`Ua[1]:find("[ATC]")`&a[2])`%
`%
`-.`/,`-.`,=`_,used
`%
`$R.build(`-Id,`*,`@,`-)
`(`- `'
`!builder=`5`-s[`-Id]
`(builder `"`g `%
`-=builder()
`%
slim(`-,`*)
`!`A={
id=`-Id,title=`-.title,`Q=`-.`Q,`,=`-.`, or{},npcs=`-.npcs,mobs=`-.mobs,areas=`-.areas,
`/`:`d`:`B`:
}
`!`/,`d=`A.`/,`A.`d
`!step,visible`>,`1
`+i,t`#`-.`/`<
`!id=`8`E
`0id~=step `'
step=id
`d`7=i*256
visible=`;(`8FILTER],`*)`&headVisible(`-.`Q`7,`@)
`%
`d`7=`d`7-`d`7%256+`8IDX]
`!row=visible `&rowFor(t,`*,`A.`B,`/[#`/])
row=row `&training(row,`*)
`0row `' `/[#`/`Nrow `%
`%
`)`A
`%
`(P `"`%
`!C`h
`5Cold.`C=C
`!W=`C.inner
`!api,meta,built,used,failed=W.api,W.meta,W.built,W.used,W.failed
`!ALL="ForeverGuide_All"
`!`$fallBack(id)
`0`K `'
`+k,fn`.`K.`-s`< `5`-s[k]=fn `%
`+k,fn`.`K.`I`< `5`I[k]=fn `%
`K`>
`0`5`-s`7`'
`5`Y=`5`?
`)`2
`%
`%
failed`7=`2
`!enable=api("EnableAddOn")
`!_,title,_,_,reason=`\api("GetAddOnInfo"),ALL)
`0enable `&`5`Y~=`5`?`&not(title=`> `&reason=`>)`&reason~="MISSING"`'
`5`Y=`5`?
`\enable,ALL)
`C.reloadFor=id
`5msg("this game can`=load guides one by one. Type /reload once, `' everything is loaded at login.")
else
`5msg("the data of "..(`F`&`F[1]`Uid).." could `=be loaded. Is ForeverGuide_"
..(`F`&`F[6]or"?").." installed `&switched on in the AddOns list?")
`%
`)`1
`%
`$C.untold()
`(`5wantNotes `' `5`I`h`%
`%
`$C.loadModule(id)
`!name=`F`&`F[6]
`!load=api("LoadAddOn")
`0name `&load `'
`!addon="ForeverGuide_".. name
`!_,reason=`\load,addon)
`(`5`-s`7`&reason`SDISABLED"`'
`\api("EnableAddOn"),addon)
`\load,addon)
`%
`0`5`-s`7`'
`C.loads[#`C.loads`Nname
`K`>
C.untold()
`)`2
`%
`%
`)fallBack(id)
`%
`$C.begin()
`0next(`5`-s)`&api("LoadAddOn")`&`5`Y~=`5`?
`&`\api("IsAddOnLoaded"),ALL)`'
`K={`-s=`5`-s,`I=`5`I}
`5`-s,`5`I`:{}
`%
C.untold()
`%
`$C.settle(chain,at,keep)
`+id`.built`<
`(keep`7`&`C.p`%ing()~=id `'
built`7`>
`5`I`7`>
else`0keep`7`S`J"`'
`5`I`7`>
`%
`%
`(chain `"`%
`!ahead,found`:`1
`+_,id`#chain`<
`0found `' ahead`7=`2 `%
`0id==at `' found=`2 `%
`%
`(found `"`%
`+id`.`5`-s`<
`(ahead`7`&`=keep`7`'
`5`-s`7`>
used`7=`2
`%
`%
`+id`.`5`I`<
`(ahead`7`&`=keep`7`' `5`I`7`> `%
`%
`%
`$C.list()
`!inUse,`a`:{}
`+id`.built`< inUse[#inUse`Nid `%
`+id`.`5`-s`< `a[#`a`Nid `%
`R.sort(inUse)
`R.sort(`a)
`)inUse,`a
`%
`!M`h
`5Cold.Progress=M
`!I=P.inner
`!STEP,`3=T.STEP,T.`3
`!questOf,satisfied,metaOf,status,code=I.questOf,I.satisfied,I.meta,I.status,I.code
`!`O,`X=I.`O,I.`X
`!PRELOAD=5
`!LEFT_MAX=40
`!`$track(g,q)
`!k=g`c
`(k `'
k=#g.`,+1
g`c,g.`,[k],`Mk]=k,q,0
`%
`)k
`%
`!`$link(g,q,i)
`!k=track(g,q)
`!x=`Mk]
`!e=`e(x/1048576)
`0e>0 `&g.link[e]%1024==i `"`%
`!n=#g.link+1
g.link[n],`Mk]=e*1024+i,n*1048576+x%1048576
`%
`$M.open(id,`-,`*,`@)
`!`A=R.build(id,`*,`@,`-)
`!`/=`A.`/
`!g={
id=id,`A=`A,`/=`/,
`,`:slot`:
code`:
log`:logN=0,at`:
seen`:read`:
info`:link`:
last`:
train`:
st`:old`:
lastDone=0,
stamp=0,hidden=0,p`%ingSum=0,preloadAt=1,hasXP=`1,
}
`!`[`h
`+stepId,`L`.`A.`B`<
`+_,a`#`L`<
`!k,q`9
`0k `'
`[[stepId]=`2
track(g,q)
`%
`%
`%
`+i,t`#`/`<
`!backed=`1
`+_,a`#t[`3]`<
`!k,q`9
`0k `'
backed=`2
`[[t[`E]=`2
link(g,q,i)
`!s=g`c
`!x=`Ms]
`0k`SA"`&`e(x/1024)%1024==0 `' `Ms]=x+i*1024 `%
`0k`ST"`&x%1024==0 `' `Ms]=x+i `%
`!m=`A.`,[q]
`0m `'
`+field=4,6 do
`0m[field]`'
`+_,other`#m[field]`<
track(g,other)
`0field==6 `' link(g,other,i)`%
`%
`%
`%
`0m[7]`' link(g,m[7],i)`%
`%
else`0a[1]`SX"`'
g.hasXP=`2
`%
`%
g`b,g.st[i]=`=backed,"open"
`%
`!`Q,last,train=0,0,9999
`+i=#`/,1,-1 do
`!same=`/[i+1]`&`/[i+1][`E==`/[i][`E
`(same `' `Q,last=`Q+1,i `%
`0g`b`' g`b=`[[`/[i][`E]and-last `Ulast `%
`!a=`/[i][`3][1]
`0a `&a[1]`SL"`' g.train[i],train=train,i `%
`0`Q==PRELOAD+1 `' g.preloadAt=i `%
`%
`)g
`%
`$M.keepLeft(G,`J)
`+i,t`#G.`/`<
`0G.st[i]`Sopen"`&`=`O(i)`'
`!metas`h
`+_,a`#t[`3]`<
`!k,q`9
`0k `' metas[q]=metaOf(q)or{}`%
`%
`J[#`J`N{`-=G.id,title=G.`A.title,task=t,`,=metas,blocked=`X(i)`&`2 `U`g,
travel=I.isTravel(G,i)`U`g}
if#`J>LEFT_MAX `' `R.remove(`J,1)`%
`%
`%
`%
`$M.stepDone(stepId)
`!G=I.at()
`(G `"`1 `%
I.readEnv()
`+_,a`#G.`A.`B[stepId]or{}`<
`!k,q,n`9
`0k `&`=satisfied(k,q,n)`"`1 `%
`%
`!`,,`,Done,others,`P=0,0,0,0
`+i,t`#G.`/`<
`0t[`E==stepId `'
`!s=status(t)
`0G`b`'
others,`P=others+1,`P+((s`Sdone"`U`O(i))`&1 `U0)
else`0s~="na"`'
`,,`,Done=`,+1,`,Done+(s`Sdone"`&1 `U0)
`%
`%
`%
`0`,>0 `"`,==`,Done `%
`)others>0 `&others==`P
`%
`$M.behind()
`!out`h
`!G,_,_,shown=I.at()
`(G `"out `%
I.readEnv()
`+i=math.min(I.cursorIndex()-1,#G.`/),1,-1 do
`!t=G.`/[i]
`0i~=shown `&status(t)`Sopen"`&`=`O(i)`&`=`X(i)`'
`!gone
`+_,a`#t[`3]`<
`0a[1]`SA"`&`5`*.`V[a[2]]`' gone=a[2]`%
`%
out[#out`N{task=t,`V=gone}
`%
`%
`)out
`%
`$M.`J()
`!out,`J`:I.`J
`+n=#`J,1,-1 do
`!`,,undone=0,0
`+q`.`J[n].`,`<
`,=`,+1
`0I.fresh(q)%2==0 `' undone=undone+1 `%
`%
`0`,>0 `&undone==0 `'
`R.remove(`J,n)
else`(`J[n].blocked `'
out[#out`N`J[n]
`%
`%
`)out
`%
`$M.abandon(q)
`!G=I.at()
`!m=metaOf(q)
`!wasCurrent=`1
`!t=P.current()
`+_,a`#t `&t[`3]or{}`<
`!k,id`9
`0k `&k~="A"`&id==q `' wasCurrent=`2 `%
`%
`5`*.`V[q]=`2
`0wasCurrent `&G`c`&I.acceptAt(q)`' `5`*.reaccept=q `%
`5msg("`V "..(m `&m[3]or("quest ".. q))..", its step is open again.")
`^`2)
`%
`!`$codeText(q)
`!c=code(q)
`!s=q ..(c%2==1`j"D"or"")..(c%8>=4`j"R"or(c%4>=2`j"L"or""))
`!bits=`e(c/256)
`+_=1,`e(c/8)%32 do
s=s ..(bits%2==1`j"1"or"0")
bits=`e(bits/2)
`%
`)s
`%
`$M.signature(t)
`!parts`h
`+_,a`#t[`3]`<
`!k,q`9
`0k `' parts[#parts`NcodeText(q)`%
`0a[1]`SL"`' parts[#parts`N"L".. I.visits()`%
`%
`)`R.concat(parts,",")
`%
`$`Tid)
`C.reloadFor=id
`0P.told==id `"`%
P.told=id
`!m=`5data.`-s`7
`5msg("type /reload to go to "..(m `&m[1]`Uid)..": it was `B to save memory.")
`%
`$M.openCursor()
`!c=`5`*.cursor
`!_,CHAR=I.at()
`0type(c)`S`R"`&c.`- `&`5data.`-s[c.`-]`'
`!g,why=I.need(c.`-,"need")
`(g `'
`0why`Sreload"`' `Tc.`-)`%
`)`1
`%
I.activate(g)
`0I.cursorIndex()`"`2 `%
`%
`!ok,why,id=I.ask("position")
`0ok=`> `&CHAR`4 `'
`!g
g,why=I.need(CHAR`4,"need")
ok,id=g~`>,CHAR`4
`0g `'
I.activate(g)
I.saveCursor(1)
`%
`%
`0ok `"`2 `%
`0why`Sreload"`' `Tid)`%
`)`1
`%
`$M`4(wanted)
`(P.ready `U`=select(2,I.at())`4 `"`1 `%
`5`*.reaccept`>
`5`*`4Level,`5`*.place=wanted,`g
`^`2)
`)`2
`%
`$M.place(id,how,when)
`(P.ready `"`1 `%
`5`*.reaccept,`5`*`4Level`>,`g
`5`*.place={id,how or"level",when}
`^`2)
`)`2
`%
]==]
