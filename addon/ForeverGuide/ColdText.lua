-- Generated from Cold.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.coldText = [==[
local 
then return 
 in ipairs(
function 
end
if not 
then
and 
char
return 
for _,
quests
tasks
pack
if 
 in pairs(
ACTIONS
false
.start
true
class
t[T.
=questOf(a)
[id]
or 
={},
matches
NS.
)do
dungeons
route
dropped
not 
=nil
filter
STEP]
race
row[T.
left
actions
g.info[
isPassed
othersDone
steps
table
+1]=
=="
M.tellReload(
abandoned
before[T.
blockedBy
localRace
questStep
tonumber(
Loader
P.recompute(
kept
waiting
.last[i]
.slot[q]
first
floor
never[f]
track(g,
I.at()
nil
={}
start
 and
not
`
`!NS=ForeverGuideNS
`/`<coldText `(loadstring `(`A`<compiling `"`%
`!safe,State,Route,`W,P=`<safe,`<State,`<Route,`<`W,`<Progress
`!`^=math.`^
`!T=Route.T
`!R`d
`<Cold.Route=R
`!RACES={Scourge="Undead"}
`$R`3(`))
`!D=`<data or{}
`+key`#{"`e","detected"}`=
`!id=`<`) `(`<`)[key]
`/id `(D.chains `(D.chains`8`"id `%
`%
`*D`3s `(`).`E `(D`3s[`).`E]`9`c
`%
`$R.`)acter()
`!`T,`EFile=safe(UnitRace,"player")
`!_,`5File=safe(UnitClass,"player")
`!`es=`<data `(`<data`3s or{}
`!`E=RACES[`EFile or""]`9`EFile
`/`E `(`A`es[`E]`(`T `(`es[`T]`' `E=`T `%
`!`5=type(`5File)`Ostring"and(`5File:sub(1,1):upper().. `5File:sub(2):lower())`9`c
`!`)={`E=`E,`5=`5}
`)`3=R`3(`))
`*`)
`%
`!`$termMatches(term,`))
`!negate=term:sub(1,1)`O!"
`/negate `' term=term:sub(2)`%
`!ok=`4
f`9kind,value in term:gmatch("(%a):([^+]+)"`=
`/kind`Or"`'
`/`).`E~=value `' ok=`2 `%
else`/kind`Oc"`'
`/`).`5~=value `' ok=`2 `%
else`/`)`3~`B `(`)`3~=value `'
ok=`2
`%
`%
`/negate `"`Aok `%
`*ok
`%
`$R.`;(`C,`))
`&`C `"`4 `%
`/`C.`5es `(`).`5 `'
`!ok=`2
`+c`#`C.`5es`=
`/c==`).`5 `' ok=`4 `%
`%
`&ok `"`2 `%
`%
if#`C==0 `9`g(`).`E `9`).`5 `9`)`3)`"`4 `%
`+group`#`C`=
`!all=`4
`+term`#group`=
`&termMatches(term,`))`' all=`2 `%
`%
`/all `"`4 `%
`%
`*`2
`%
`!`;=R.`;
`!`$headVisible(head,`>)
`!flags=head `(head.flags
`&flags `"`4 `%
`&`> `(flags:find("D",1,`4)`"`2 `%
`*`g(`> `(flags:find("[OB]"))
`%
`$R.text(text,`))
`/type(text)~="`M"`"text `%
`!lines`d
`+l`#text`=
lines[#lines`N`;(l[2],`))`(l[1]`9l[3]
`%
return#lines>0 `(`M.concat(lines,"\n")`9`c
`%
`!`$rowFor(t,`),`@,before)
`!`H,`Ced=`6`1],`2
`+a`#`H`=
`/a.f `(`A`;(a.f,`))`' `Ced=`4 `%
`%
`!placed=`;(`6GOTO_FILTER],`))
`&`Ced `(placed `(type(`6TEXT])~="`M"`"t `%
`!row,`Y`:{}
f`9k,v`0t`= row[k]=v `%
`+a`#`H`=
`/`;(a.f,`))`'
`Y[#`Y`Na
else
`!list=`@[`6`D]
`&list `'
list`d
`@[`6`D]=list
`%
list[#list`Na
`%
`%
if#`Y==0`f(#`H>0 `9`Aplaced)`"`c `%
`&placed `'
`FMAP],`FX],`FY]`B,`c,`c
`/before `(`R`D==`6`D`'
`FMAP],`FX],`FY]=`RMAP],`RX],`RY]
`%
`%
`F`1]=`Y
`FTEXT]=R.text(`6TEXT],`))or""
`*row
`%
`!`$training(t,`))
`!a=`6`1][1]
`&a `9a[1]~="L"`9`g(a[2]`9a[3])`"t `%
`!id,name,map,x,y
`/type(a[2])`Ostring"`(`).`5 `'
id,name,map,x,y=(";".. a[2]):match(";".. `).`5 ..":(%d+):([^:]+):(%d+):([%d%.]+):([%d%.]+)")
`&id `(a[3]`"`c `%
`6`1]={{"L",`Vid),a[3]}}
`%
`/id `'
`6MAP],`6X],`6Y]=`Vmap),`Vx),`Vy)
else`/a[3]`(`6TEXT]`O"`'
`6MAP],`6X],`6Y]`B,`c,`c
`%
`/a[3]`(`6TEXT]`O"`'
`6TEXT]=(name `(name .." (".. x ..", ".. y ..")"or"Your `5 trainer")..": train your abilities."
`%
`*t
`%
`!`$slim(`.,`))
`/`g(`).`E `(`).`5)`"`%
`!who,`Y,never={`E=`).`E,`5=`).`5},{},{}
`!`$mine(f)
`/`_=`B `'
`_=`2
`+group`#f`=
`+term`#group`=
`/term:find("s:",1,`4)`"`4 `%
`%
`%
`_=`A`;(f,who)
`%
`*`A`_
`%
`+t`#`..`-`=
`&`6FILTER]`9mine(`6FILTER])`' `Y[#`Y`Nt `%
`%
`!seen`d
`+t`#`Y`= seen[`6`D]=`4 `%
f`9id,head`0`..`L`=
`&seen`8`(`Ahead.merged `' `..`L`8`B `%
`%
`!used,M`:`..`, or{}
`!`$need(q)
`/q `(M[q]`(`Aused[q]`'
used[q]=M[q]
f`9field=4,6 do
`+other`#M[q][field]or{}`= need(other)`%
`%
need(M[q][7])
`%
`%
`+t`#`Y`=
`+a`#`6`1]`= need(a[1]`OI"`(a[4]`9a[1]:find("[ATC]")`(a[2])`%
`%
`..`-,`..`,=`Y,used
`%
`$R.build(`.Id,`),`>,`.)
`&`. `'
`!builder=`<`.s[`.Id]
`&builder `"`c `%
`.=builder()
`%
slim(`.,`))
`!`?={
id=`.Id,title=`..title,`L=`..`L,`,=`..`, or{},npcs=`..npcs,mobs=`..mobs,areas=`..areas,
`-`:`]`:`@`:
}
`!`-,`]=`?.`-,`?.`]
`!step,visible`B,`2
f`9i,t`#`..`-`=
`!id=`6`D
`/id~=step `'
step=id
`]`8=i*256
visible=`;(`6FILTER],`))`(headVisible(`..`L`8,`>)
`%
`]`8=`]`8-`]`8%256+`6IDX]
`!row=visible `(rowFor(t,`),`?.`@,`-[#`-])
row=row `(training(row,`))
`/row `' `-[#`-`Nrow `%
`%
`*`?
`%
`&P `"`%
`!C`d
`<Cold.`W=C
`!W=`W.inner
`!api,meta,built,used,failed=W.api,W.meta,W.built,W.used,W.failed
`$C.untold()
`&`<wantNotes `' `<`ges`d`%
`%
`$C.begin()
C.untold()
`!_,title,_,_,reason=safe(api("GetAddOnInfo"),"ForeverGuide_UI")
if(title=`B `(reason=`B)`9reason`OMISSING"`"`%
safe(api("DisableAddOn"),"ForeverGuide_All")
`<msg("it is one folder now. Close the game `(delete every ForeverGuide_ folder from Interface/AddOns (keep ForeverGuide itself): they are `Aused any more.")
`%
`$C.settle(chain,at,keep)
f`9id`0built`=
`&keep`8`(`W.p`%ing()~=id `'
built`8`B
`<`ges`8`B
else`/keep`8`O`G"`'
`<`ges`8`B
`%
`%
`&chain `"`%
`!ahead,found`:`2
`+id`#chain`=
`/found `' ahead`8=`4 `%
`/id==at `' found=`4 `%
`%
`&found `"`%
f`9id`0`<`.s`=
`&ahead`8`(`Akeep`8`'
`<`.s`8`B
used`8=`4
`%
`%
f`9id`0`<`ges`=
`&ahead`8`(`Akeep`8`' `<`ges`8`B `%
`%
`%
`$C.list()
`!inUse,`Z`:{}
f`9id`0built`= inUse[#inUse`Nid `%
f`9id`0`<`.s`= `Z[#`Z`Nid `%
`M.sort(inUse)
`M.sort(`Z)
`*inUse,`Z
`%
`!M`d
`<Cold.Progress=M
`!I=P.inner
`!STEP,`1=T.STEP,T.`1
`!questOf,satisfied,metaOf,status,code=I.questOf,I.satisfied,I.meta,I.status,I.code
`!`J,`S=I.`J,I.`S
`!PRELOAD=5
`!LEFT_MAX=40
`!`$`aq)
`!k=g`\
`&k `'
k=#g.`,+1
g`\,g.`,[k],`Ik]=k,q,0
`%
`*k
`%
`!`$link(g,q,i)
`!k=`aq)
`!x=`Ik]
`!e=`^(x/1048576)
`/e>0 `(g.link[e]%1024==i `"`%
`!n=#g.link+1
g.link[n],`Ik]=e*1024+i,n*1048576+x%1048576
`%
`$M.open(id,`.,`),`>)
`!`?=R.build(id,`),`>,`.)
`!`-=`?.`-
`!g={
id=id,`?=`?,`-=`-,
`,`:slot`:
code`:
log`:logN=0,at`:
seen`:read`:
info`:link`:
last`:
train`:
st`:old`:
lastDone=0,
stamp=0,hidden=0,p`%ingSum=0,preloadAt=1,hasXP=`2,
}
`!`U`d
f`9stepId,`H`0`?.`@`=
`+a`#`H`=
`!k,q`7
`/k `'
`U[stepId]=`4
`aq)
`%
`%
`%
f`9i,t`#`-`=
`!backed=`2
`+a`#t[`1]`=
`!k,q`7
`/k `'
backed=`4
`U[t[`D]=`4
link(g,q,i)
`!s=g`\
`!x=`Is]
`/k`OA"`(`^(x/1024)%1024==0 `' `Is]=x+i*1024 `%
`/k`OT"`(x%1024==0 `' `Is]=x+i `%
`!m=`?.`,[q]
`/m `'
f`9field=4,6 do
`/m[field]`'
`+other`#m[field]`=
`aother)
`/field==6 `' link(g,other,i)`%
`%
`%
`%
`/m[7]`' link(g,m[7],i)`%
`%
else`/a[1]`OX"`'
g.hasXP=`4
`%
`%
g`[,g.st[i]=`Abacked,"open"
`%
`!`L,last,train=0,0,9999
f`9i=#`-,1,-1 do
`!same=`-[i+1]`(`-[i+1][`D==`-[i][`D
`&same `' `L,last=`L+1,i `%
`/g`[`' g`[=`U[`-[i][`D]and-last `9last `%
`!a=`-[i][`1][1]
`/a `(a[1]`OL"`' g.train[i],train=train,i `%
`/`L==PRELOAD+1 `' g.preloadAt=i `%
`%
`*g
`%
`$M.keepLeft(G,`G)
f`9i,t`#G.`-`=
`/G.st[i]`Oopen"`(`A`J(i)`'
`!metas`d
`+a`#t[`1]`=
`!k,q`7
`/k `' metas[q]=metaOf(q)or{}`%
`%
`G[#`G`N{`.=G.id,title=G.`?.title,task=t,`,=metas,blocked=`S(i)`(`4 `9`c,
travel=I.isTravel(G,i)`9`c}
if#`G>LEFT_MAX `' `M.remove(`G,1)`%
`%
`%
`%
`$M.stepDone(stepId)
`!G=`b
`&G `"`2 `%
I.readEnv()
`+a`#G.`?.`@[stepId]or{}`=
`!k,q,n`7
`/k `(`Asatisfied(k,q,n)`"`2 `%
`%
`!`,,`,Done,others,`K=0,0,0,0
f`9i,t`#G.`-`=
`/t[`D==stepId `'
`!s=status(t)
`/G`[`'
others,`K=others+1,`K+((s`Odone"`9`J(i))`(1 `90)
else`/s~="na"`'
`,,`,Done=`,+1,`,Done+(s`Odone"`(1 `90)
`%
`%
`%
`/`,>0 `"`,==`,Done `%
`*others>0 `(others==`K
`%
`$M.behind()
`!out`d
`!G,_,_,shown=`b
`&G `"out `%
I.readEnv()
f`9i=math.min(I.cursorIndex()-1,#G.`-),1,-1 do
`!t=G.`-[i]
`/i~=shown `(status(t)`Oopen"`(`A`J(i)`(`A`S(i)`'
`!gone
`+a`#t[`1]`=
`/a[1]`OA"`(`<`).`Q[a[2]]`' gone=a[2]`%
`%
out[#out`N{task=t,`Q=gone}
`%
`%
`*out
`%
`$M.`G()
`!out,`G`:I.`G
f`9n=#`G,1,-1 do
`!`,,undone=0,0
f`9q`0`G[n].`,`=
`,=`,+1
`/I.fresh(q)%2==0 `' undone=undone+1 `%
`%
`/`,>0 `(undone==0 `'
`M.remove(`G,n)
else`&`G[n].blocked `'
out[#out`N`G[n]
`%
`%
`*out
`%
`$M.abandon(q)
`!G=`b
`!m=metaOf(q)
`!wasCurrent=`2
`!t=P.current()
`+a`#t `(t[`1]or{}`=
`!k,id`7
`/k `(k~="A"`(id==q `' wasCurrent=`4 `%
`%
`<`).`Q[q]=`4
`/wasCurrent `(G`\`(I.acceptAt(q)`' `<`).reaccept=q `%
`<msg("`Q "..(m `(m[3]or("quest ".. q))..", its step is open again.")
`X`4)
`%
`!`$codeText(q)
`!c=code(q)
`!s=q ..(c%2==1`f"D"or"")..(c%8>=4`f"R"or(c%4>=2`f"L"or""))
`!bits=`^(c/256)
f`9_=1,`^(c/8)%32 do
s=s ..(bits%2==1`f"1"or"0")
bits=`^(bits/2)
`%
`*s
`%
`$M.signature(t)
`!parts`d
`+a`#t[`1]`=
`!k,q`7
`/k `' parts[#parts`NcodeText(q)`%
`/a[1]`OL"`' parts[#parts`N"L".. I.visits()`%
`%
`*`M.concat(parts,",")
`%
`$`Pid)
`W.reloadFor=id
`/P.told==id `"`%
P.told=id
`!m=`<data.`.s`8
`<msg("type /reload to go to "..(m `(m[1]`9id)..": it was `@ to save memory.")
`%
`$M.openCursor()
`!c=`<`).cursor
`!_,CHAR=`b
`/type(c)`O`M"`(c.`. `(`<data.`.s[c.`.]`'
`!g,why=I.need(c.`.,"need")
`&g `'
`/why`Oreload"`' `Pc.`.)`%
`*`2
`%
I.activate(g)
`/I.cursorIndex()`"`4 `%
`%
`!ok,why,id=I.ask("position")
`/ok=`B `(CHAR`3 `'
`!g
g,why=I.need(CHAR`3,"need")
ok,id=g~`B,CHAR`3
`/g `'
I.activate(g)
I.saveCursor(1)
`%
`%
`/ok `"`4 `%
`/why`Oreload"`' `Pid)`%
`*`2
`%
`$M`3(wanted)
`&P.ready `9`Aselect(2,`b)`3 `"`2 `%
`<`).reaccept`B
`<`)`3Level,`<`).place=wanted,`c
`X`4)
`*`4
`%
`$M.place(id,how,when)
`&P.ready `"`2 `%
`<`).reaccept,`<`)`3Level`B,`c
`<`).place={id,how or"level",when}
`X`4)
`*`4
`%
]==]
