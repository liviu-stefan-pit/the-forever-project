-- Generated from Trip.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.tripText = [==[
local 
and 
 in ipairs(
return 
function 
then 
end
not 
flagged(G,
for _,
out
ACTIONS
G.tasks
[T.
or 
G.st[i]
math.
questOf
open
last
if 
nameOf(
=Geo.world(
on[i]
)do
.key
NS.
all[q]
also
good
head.flags
yards(
on[q .."/
`
`!NS=ForeverGuideNS
`5`;tripText `"loadstring `"`(`;compiling `&`$`'
`!L,P,Geo,T=`;Planner,`;Progress,`;Geo,`;R`+e.T
`!I=P.inner
`!STEP,IDX,`,=T.STEP,T.IDX,T.`,
`!`2,code=I.`2,I.code
`!M={}
`;PlannerTrip.Planner=M
`!ALSO,ROWS=250,40
`!`%`)t,letters)
`!head=G.r`+e.steps[t[STEP]]
`$head `"`? `"`?:find(letters)
`'
`!`%`6t)`$t[STEP].."#".. t[IDX]`'
`!`%`@a,b)
`5a`.MAP]~=b`.MAP]`&`$`1huge `'
`!n,w`7a`.MAP],a`.X],a`.Y])
`!n2,w2`7b`.MAP],b`.X],b`.Y])
`$n `"n2 and(Geo.vector(n,w,n2,w2))`/`1huge
`'
`!`%`=(G,rows,t,`4)
`!`+,on,all={},{},{}
`*m`#rows`9
`*a`#m.t[`,]`9
`!c,q,n=`2(a)
`5c `&`A"..(n `/0)],on[q],`<=true,true,`<`/`(n `'
`'
`'
f`/i=`4+1,`1min(`4+ROWS,#`-`9
`!x=`-[i]
`5x`.KIND]~=2 `/`)x,"[AS]")or#`+==2 `&break `'
`!`3=`0=="`3"`"`(I.isPassed(i)
`5`3 `"G.`4[i]`&break `'
`!`>=`3 `"`(x`.DEPS]`"`(`)x,"[DEPO]")`"`(L.ordered(x`.TEXT])`"`(x`.TEXT]:lower():find("elite")
`"x`.SIM]`"t`.SIM]`"`1abs(x`.SIM]-t`.SIM])<=1
`"`(I.blockedBy(i)`"`(I.aside(i)`"`(`;char.skipped[`6x)]`"`(L.hard(G,x)
`*a`#`> `"x[`,]or{}`9
`!c,q,n=`2(a)
`5c~="C"`/code(q)%4<2 `/`<`/`A"..(n `/0)]or(`(n `"on[q])`&`>=false `'
`'
`!near=`1huge
`*m`#`> `"rows or{}`9 near=`1min(near,`@x,m.t))`'
`5`> `"x[`,][1]`"near<=ALSO `&`+[#`++1]={t=x,i=i}`'
`'
`$`+
`'
`%M.trip()
`!G,shown,first,`4,_,_,at,_,held,cur=L.at()
`!t,_,why=L.current()
`5not(G `"shown `"t `"at)`/held `/why=="catchup"`/`;char.reaccept `/I.at()~=G `/`-[at]~=t
`/`)t,"[ASEDP]")then
`$nil
`'
`!`+,on={},{}
`*i`#cur or{at}`9 `8=true `'
f`/i=first,`4 do
`!x=`-[i]
`5`(`8`"cur `"`0=="done"`"x`.KIND]==2 `"x`.X]then
f`/j in pairs(on`9
`5j~=i `"G.st[j]=="`3"`"`@x,`-[j])<=150 `&`8=true `'
`'
`'
`5`8`"`0~="na"`&`+[#`++1]={t=x,i=i,`3=`0=="`3"}`'
`'
`+.`==`=(G,`+,t,`4)
if#`+<2 `"`(`+.`=[1]`&`$nil `'
`+.id,`+`:=`6`+[1].t),""
`*m`#`+`9 `+`:=`+`: ..(m.`3 `"m.i .." "or"")`'
`*m`#`+.`=`9 `+`:=`+`: .. m.i .." "`'
`$`+
`'
]==]
