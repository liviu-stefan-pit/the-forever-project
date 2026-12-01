-- Generated from Cold.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.coldText = [==[
local 
then return 
function 
 in ipairs(
end
then
and 
if not 
return 
char
quests
 in pairs(
for 
pack
tasks
if 
false
.start
NS.
true
[id]
=questOf(a)
ACTIONS
={},
addonVersion()
dungeons
route
class
dropped
matches
Loader
filter
others
)do
=nil
meta(id)
not 
row[T.
STEP]
notes
left
W.stash
actions
g.info[
isPassed
table
race
M.tellReload(
abandoned
before[T.
blockedBy
db.loader
localRace
questStep
safe(
+1]=
P.recompute(
waiting
.last[i]
.slot[q]
first
floor
steps
t[T.
track(g,
or 
=="
C.untold()
I.at()
api("EnableAddOn")
meta
reason
stepId
nil
last
start
={}
 and
`
`!NS=ForeverGuideNS
`0`3coldText `'loadstring `'`E`3compiling `"`%
`!safe,State,Route,`?,P=`3safe,`3State,`3Route,`3`?,`3Progress
`!`^=math.`^
`!T=Route.T
`!R`n
`3Cold.Route=R
`!RACES={Scourge="Undead"}
`#R`2(`*)
`!D=`3data or{}
`-_,key`${"`m","detected"}`B
`!id=`3`* `'`3`*[key]
`0id `'D.chains `'D.chains`5`"id `%
`%
`)D`2s `'`*.`O `'D`2s[`*.`O]`c`k
`%
`#R.`*acter()
`!`U,`OFile=`WUnitRace,"player")
`!_,`<File=`WUnitClass,"player")
`!`ms=`3data `'`3data`2s or{}
`!`O=RACES[`OFile or""]`c`OFile
`0`O `'`E`ms[`O]`'`U `'`ms[`U]`& `O=`U `%
`!`<=type(`<File)`dstring"and(`<File:sub(1,1):upper().. `<File:sub(2):lower())`c`k
`!`*={`O=`O,`<=`<}
`*`2=R`2(`*)
`)`*
`%
`!`#termMatches(term,`*)
`!negate=term:sub(1,1)`d!"
`0negate `& term=term:sub(2)`%
`!ok=`4
`-kind,value in term:gmatch("(%a):([^+]+)"`B
`0kind`dr"`&
`0`*.`O~=value `& ok=`1 `%
else`0kind`dc"`&
`0`*.`<~=value `& ok=`1 `%
else`0`*`2~`C `'`*`2~=value `&
ok=`1
`%
`%
`0negate `"`Eok `%
`)ok
`%
`#R.`>(`@,`*)
`(`@ `"`4 `%
`0`@.`<es `'`*.`< `&
`!ok=`1
`-_,c`$`@.`<es`B
`0c==`*.`< `& ok=`4 `%
`%
`(ok `"`1 `%
`%
if#`@==0 `cnot(`*.`O `c`*.`< `c`*`2)`"`4 `%
`-_,group`$`@`B
`!all=`4
`-_,term`$group`B
`(termMatches(term,`*)`& all=`1 `%
`%
`0all `"`4 `%
`%
`)`1
`%
`!`>=R.`>
`!`#headVisible(head,`:)
`!flags=head `'head.flags
`(flags `"`4 `%
`(`: `'flags:find("D",1,`4)`"`1 `%
`)not(`: `'flags:find("[OB]"))
`%
`#R.text(text,`*)
`0type(text)~="`N"`"text `%
`!lines`n
`-_,l`$text`B
lines[#lines`X`>(l[2],`*)`'l[1]`cl[3]
`%
return#lines>0 `'`N.concat(lines,"\n")`c`k
`%
`!`#rowFor(t,`*,`=,before)
`!`K,`@ed=`a`7],`1
`-_,a`$`K`B
`0a.f `'`E`>(a.f,`*)`& `@ed=`4 `%
`%
`!placed=`>(`aGOTO_FILTER],`*)
`(`@ed `'placed `'type(`aTEXT])~="`N"`"t `%
`!row,kept`8{}
`-k,v`,t`B row[k]=v `%
`-_,a`$`K`B
`0`>(a.f,`*)`&
kept[#kept`Xa
else
`!list=`=[`a`G]
`(list `&
list`n
`=[`a`G]=list
`%
list[#list`Xa
`%
`%
if#kept==0`o(#`K>0 `c`Eplaced)`"`k `%
`(placed `&
`FMAP],`FX],`FY]`C,`k,`k
`0before `'`R`G==`a`G`&
`FMAP],`FX],`FY]=`RMAP],`RX],`RY]
`%
`%
`F`7]=kept
`FTEXT]=R.text(`aTEXT],`*)or""
`)row
`%
`#R.build(`.Id,`*,`:,`.)
`(`. `&
`!builder=`3`.s[`.Id]
`(builder `"`k `%
`.=builder()
`%
`!`;={
id=`.Id,title=`..title,`_=`..`_,`+=`..`+ or{},npcs=`..npcs,
`/`8`]`8`=`8
}
`!`/,`]=`;.`/,`;.`]
`!step,visible`C,`1
`-i,t`$`..`/`B
`!id=`a`G
`0id~=step `&
step=id
`]`5=i*256
visible=`>(`aFILTER],`*)`'headVisible(`..`_`5,`:)
`%
`]`5=`]`5-`]`5%256+`aIDX]
`!row=visible `'rowFor(t,`*,`;.`=,`/[#`/])
`0row `& `/[#`/`Xrow `%
`%
`)`;
`%
`(P `"`%
`!C`n
`3Cold.`?=C
`!W=`?.inner
`!api,`h,built,used,failed=W.api,W.`h,W.built,W.used,W.failed
`!ALL="ForeverGuide_All"
`!`#fallBack(id)
`0`J `&
`-k,fn`,`J.`.s`B `3`.s[k]=fn `%
`-k,fn`,`J.`H`B `3`H[k]=fn `%
`J`C
`0`3`.s`5`&
`3`T=`3`9
`)`4
`%
`%
failed`5=`4
`!enable=`g
`!_,title,_,_,`i=`Wapi("GetAddOnInfo"),ALL)
`0enable `'`3`T~=`3`9`'not(title=`C `'`i=`C)`'`i~="MISSING"`&
`3`T=`3`9
`Wenable,ALL)
`?.reloadFor=id
`3msg("this game can`Eload guides one by one. Type /reload once, `& everything is loaded at login.")
else
`3msg("the data of "..(`D`'`D[1]`cid).." could `Ebe loaded. Is ForeverGuide_"
..(`D`'`D[6]or"?").." installed `'switched on in the AddOns list?")
`%
`)`1
`%
`#`e
`(`3wantNotes `& `3`H`n`%
`%
`#C.loadModule(id)
`!name=`D`'`D[6]
`!load=api("LoadAddOn")
`0name `'load `&
`!addon="ForeverGuide_".. name
`!_,`i=`Wload,addon)
`(`3`.s`5`'`i`dDISABLED"`&
`W`g,addon)
`Wload,addon)
`%
`0`3`.s`5`&
`?.loads[#`?.loads`Xname
`J`C
`e
`)`4
`%
`%
`)fallBack(id)
`%
`#C.begin()
`0next(`3`.s)`'api("LoadAddOn")`'`3`T~=`3`9
`'`Wapi("IsAddOnLoaded"),ALL)`&
`J={`.s=`3`.s,`H=`3`H}
`3`.s,`3`H`8{}
`%
`e
`%
`#C.settle(chain,at,keep)
`-id`,built`B
`(keep`5`'`?.p`%ing()~=id `&
built`5`C
`3`H`5`C
else`0keep`5`d`I"`&
`3`H`5`C
`%
`%
`(chain `"`%
`!ahead,found`8`1
`-_,id`$chain`B
`0found `& ahead`5=`4 `%
`0id==at `& found=`4 `%
`%
`(found `"`%
`-id`,`3`.s`B
`(ahead`5`'`Ekeep`5`&
`3`.s`5`C
used`5=`4
`%
`%
`-id`,`3`H`B
`(ahead`5`'`Ekeep`5`& `3`H`5`C `%
`%
`%
`#C.list()
`!inUse,`Z`8{}
`-id`,built`B inUse[#inUse`Xid `%
`-id`,`3`.s`B `Z[#`Z`Xid `%
`N.sort(inUse)
`N.sort(`Z)
`)inUse,`Z
`%
`!M`n
`3Cold.Progress=M
`!I=P.inner
`!STEP,`7=T.STEP,T.`7
`!questOf,satisfied,`hOf,status,code=I.questOf,I.satisfied,I.`h,I.status,I.code
`!`M,`S=I.`M,I.`S
`!PRELOAD=5
`!LEFT_MAX=40
`!`#`bq)
`!k=g`\
`(k `&
k=#g.`++1
g`\,g.`+[k],`Lk]=k,q,0
`%
`)k
`%
`!`#link(g,q,i)
`!k=`bq)
`!x=`Lk]
`!e=`^(x/1048576)
`0e>0 `'g.link[e]%1024==i `"`%
`!n=#g.link+1
g.link[n],`Lk]=e*1024+i,n*1048576+x%1048576
`%
`#M.open(id,`.,`*,`:)
`!`;=R.build(id,`*,`:,`.)
`!`/=`;.`/
`!g={
id=id,`;=`;,`/=`/,
`+`8slot`8
code`8
log`8logN=0,at`8
seen`8read`8
info`8link`8
`l`8
st`8old`8
`lDone=0,
stamp=0,hidden=0,p`%ingSum=0,preloadAt=1,hasXP=`1,
}
`!`V`n
`-`j,`K`,`;.`=`B
`-_,a`$`K`B
`!k,q`6
`0k `&
`V[`j]=`4
`bq)
`%
`%
`%
`-i,t`$`/`B
`!backed=`1
`-_,a`$t[`7]`B
`!k,q`6
`0k `&
backed=`4
`V[t[`G]=`4
link(g,q,i)
`!s=g`\
`!x=`Ls]
`0k`dA"`'`^(x/1024)%1024==0 `& `Ls]=x+i*1024 `%
`0k`dT"`'x%1024==0 `& `Ls]=x+i `%
`!m=`;.`+[q]
`0m `&
`-field=4,6 do
`0m[field]`&
`-_,other`$m[field]`B
`bother)
`0field==6 `& link(g,other,i)`%
`%
`%
`%
`0m[7]`& link(g,m[7],i)`%
`%
else`0a[1]`dX"`&
g.hasXP=`4
`%
`%
g`[,g.st[i]=`Ebacked,"open"
`%
`!`_,`l=0,0
`-i=#`/,1,-1 do
`!same=`/[i+1]`'`/[i+1][`G==`/[i][`G
`(same `& `_,`l=`_+1,i `%
`0g`[`& g`[=`V[`/[i][`G]and-`l `c`l `%
`0`_==PRELOAD+1 `& g.preloadAt=i `%
`%
`)g
`%
`#M.keepLeft(G,`I)
`-i,t`$G.`/`B
`0G.st[i]`dopen"`'`E`M(i)`&
`!`hs`n
`-_,a`$t[`7]`B
`!k,q`6
`0k `& `hs[q]=`hOf(q)or{}`%
`%
`I[#`I`X{`.=G.id,title=G.`;.title,task=t,`+=`hs,blocked=`S(i)`'`4 `c`k,
travel=I.isTravel(G,i)`c`k}
if#`I>LEFT_MAX `& `N.remove(`I,1)`%
`%
`%
`%
`#M.stepDone(`j)
`!G=`f
`(G `"`1 `%
I.readEnv()
`-_,a`$G.`;.`=[`j]or{}`B
`!k,q,n`6
`0k `'`Esatisfied(k,q,n)`"`1 `%
`%
`!`+,`+Done,`A,`ADone=0,0,0,0
`-i,t`$G.`/`B
`0t[`G==`j `&
`!s=status(t)
`0G`[`&
`A,`ADone=`A+1,`ADone+((s`ddone"`c`M(i))`'1 `c0)
else`0s~="na"`&
`+,`+Done=`++1,`+Done+(s`ddone"`'1 `c0)
`%
`%
`%
`0`+>0 `"`+==`+Done `%
`)`A>0 `'`A==`ADone
`%
`#M.behind()
`!out`n
`!G,_,_,shown=`f
`(G `"out `%
I.readEnv()
`-i=math.min(I.cursorIndex()-1,#G.`/),1,-1 do
`!t=G.`/[i]
`0i~=shown `'status(t)`dopen"`'`E`M(i)`'`E`S(i)`&
`!gone
`-_,a`$t[`7]`B
`0a[1]`dA"`'`3`*.`Q[a[2]]`& gone=a[2]`%
`%
out[#out`X{task=t,`Q=gone}
`%
`%
`)out
`%
`#M.`I()
`!out,`I`8I.`I
`-n=#`I,1,-1 do
`!`+,undone=0,0
`-q`,`I[n].`+`B
`+=`++1
`0I.fresh(q)%2==0 `& undone=undone+1 `%
`%
`0`+>0 `'undone==0 `&
`N.remove(`I,n)
else`(`I[n].blocked `&
out[#out`X`I[n]
`%
`%
`)out
`%
`#M.abandon(q)
`!G=`f
`!m=`hOf(q)
`!wasCurrent=`1
`!t=P.current()
`-_,a`$t `'t[`7]or{}`B
`!k,id`6
`0k `'k~="A"`'id==q `& wasCurrent=`4 `%
`%
`3`*.`Q[q]=`4
`0wasCurrent `'G`\`'I.acceptAt(q)`& `3`*.reaccept=q `%
`3msg("`Q "..(m `'m[3]or("quest ".. q))..", its step is open again.")
`Y`4)
`%
`!`#codeText(q)
`!c=code(q)
`!s=q ..(c%2==1`o"D"or"")..(c%8>=4`o"R"or(c%4>=2`o"L"or""))
`!bits=`^(c/256)
`-_=1,`^(c/8)%32 do
s=s ..(bits%2==1`o"1"or"0")
bits=`^(bits/2)
`%
`)s
`%
`#M.signature(t)
`!parts`n
`-_,a`$t[`7]`B
`!k,q`6
`0k `& parts[#parts`XcodeText(q)`%
`%
`)`N.concat(parts,",")
`%
`#`Pid)
`?.reloadFor=id
`0P.told==id `"`%
P.told=id
`!m=`3data.`.s`5
`3msg("type /reload to go to "..(m `'m[1]`cid)..": it was `= to save memory.")
`%
`#M.openCursor()
`!c=`3`*.cursor
`!_,CHAR=`f
`0type(c)`d`N"`'c.`. `'`3data.`.s[c.`.]`&
`!g,why=I.need(c.`.,"need")
`(g `&
`0why`dreload"`& `Pc.`.)`%
`)`1
`%
I.activate(g)
`0I.cursorIndex()`"`4 `%
`%
`!ok,why,id=I.ask("position")
`0ok=`C `'CHAR`2 `&
`!g
g,why=I.need(CHAR`2,"need")
ok,id=g~`C,CHAR`2
`0g `&
I.activate(g)
I.saveCursor(1)
`%
`%
`0ok `"`4 `%
`0why`dreload"`& `Pid)`%
`)`1
`%
`#M`2(wanted)
`(P.ready `c`Eselect(2,`f)`2 `"`1 `%
`3`*.reaccept`C
`3`*`2Level,`3`*.place=wanted,`k
`Y`4)
`)`4
`%
`#M.place(id,how,when)
`(P.ready `"`1 `%
`3`*.reaccept,`3`*`2Level`C,`k
`3`*.place={id,how or"level",when}
`Y`4)
`)`4
`%
]==]
