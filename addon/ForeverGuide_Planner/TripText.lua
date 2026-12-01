-- Generated from Trip.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.tripText = [==[
local 
return 
and 
function 
 in ipairs(
then
end
out
G.tasks[
or 
text:find("
not 
math.
T.TEXT]:lower()
ACTIONS
first,last
flagged(G,
if 
[T.MAP]
questOf
mine
open
Geo.world(
together(G,all,at)
what
 break 
G.st[i]
[T.SIM]
order
near
all
table.remove(
[T.
.others
actions
nameOf(
=true
false
nil
last
.key
NS.
[1]
also
between(G,
`
`!NS=ForeverGuideNS
`2`JtripText `#loadstring `#`,`Jcompiling `& `"`'
`!L,P,Geo,T=`JPlanner,`JProgress,`JGeo,`JR`(e.T
`!I=P.inner
`!STEP,IDX,`/=T.STEP,T.IDX,T.`/
`!`4,code=I.`4,I.code
`!M={}
`JPlannerTrip.Planner=M
`!NEAR,WIDE,MOST=200,350,5
`!ALSO,ROWS=250,40
`!`$`1t,letters)
`!head=G.r`(e.steps[t[STEP]]
`"head `#head.flags `#head.flags:find(letters)
`'
`!`$`Dt)`"t[STEP].."#".. t[IDX]`'
`!`$kind(G,t,how)
`!`C,`9=t[`/],`G
`2t`AKIND]~=2 `*`,`7t`3,t`AX],t`AY])`*how==2 `*L.`=ed(t`ATEXT])`& `"`G `'
f`*k=1,#`C do
`!a=`C[k]
`!c,q=`4(a)
`2c=="C"`&
`2code(q)%4==0 `& `"`G `'
`9=`9 or"free"
else`2a`K=="X"`&
`9="tail"
else`2a`K~="M"`#a`K~="U"`&
`"`G
`'
`'
`!text=t[`.
`2`+escort")`*`+protect")`& `"`G `'
`"`9
`'
`!`$under(t)
`!text=t[`.
return(`+inside")`*`+%f[%a]caves?%f[%A]")`*`+tunnel"))~=`G
`'
`!`$yards(a,b)
`2a`3~=b`3`& `"`-huge `'
`!n,w=`7a`3,a`AX],a`AY])
`!n2,w2=`7b`3,b`AX],b`AY])
`"n `#n2 and(Geo.vector(n,w,n2,w2))`*`-huge
`'
`!`$`M`0,at,`=)
`!`(,`5={},`F
f`*i=`0 do
`!t=`)i]
`2`;~="na"`&
`!`9=kind(G,t,`=[i-first+1])
`2`,`9 or(`(`K`#under(t)~=under(`)`(`K]))`&
`2`5 `&`:`'
`(={}
`'
`2`9 `&
`([#`(+1]=i
`5=`5 `*i==at
`2`9=="tail"`&
`2`5 `&`:`'
`(={}
`'
`'
`'
`'
`"`5 `#`( `*`G
`'
`!`$`8
while `?`Kdo
`!`(,rest,`5={`@`?,1)},`?,`F
`!grew`E
while grew do
grew=`F
f`*k=1,#rest do
`!t,`>,far=`)rest[k]],`-huge,0
f`*j=1,#`( do
`!d=yards(t,`)`([j]])
`>,far=`-min(`>,d),`-max(far,d)
`'
`2`><=NEAR `#far<=WIDE and#`(<MOST `&
`([#`(+1]=`@rest,k)
grew`E
break
`'
`'
`'
f`*j=1,#`( do `5=`5 `*`([j]==at `'
`2`5 `&
table.sort(`()
`"`(
`'
`'
`'
`!`$`L(G,rows,t,`H)
`!`(,on,`?={},{},{}
f`*_,m`%rows)do
f`*_,a`%m.t[`/])do
`!c,q,n=`4(a)
`2c `& on[q .."/"..(n `*0)],on[q],`?[q]`E,true,`?[q]`*`,n `'
`'
`'
f`*i=`H+1,`-min(`H+ROWS,#G.tasks)do
`!x=`)i]
`2x`AKIND]~=2 `*`1x,"[AS]")or#`(==2 `&`:`'
`!`6=`;=="`6"`#`,I.isPassed(i)
`2`6 `#G.`H[i]`&`:`'
`!good=`6 `#`,x`ADEPS]`#`,`1x,"[DEPO]")`#`,L.`=ed(x`ATEXT])`#`,x[`.:find("elite")
`#x`<`#t`<`#`-abs(x`<-t`<)<=1
`#`,I.blockedBy(i)`#`,I.aside(i)`#`,`Jchar.skipped[`Dx)]`#`,L.hard(G,x)
f`*_,a`%good `#x[`/]or{})do
`!c,q,n=`4(a)
`2c~="C"`*code(q)%4<2 `*`?[q]`*on[q .."/"..(n `*0)]or(`,n `#on[q])`& good=`F `'
`'
`!`>=`-huge
f`*_,m`%good `#rows or{})do `>=`-min(`>,yards(x,m.t))`'
`2good `#x[`/]`K`#`><=ALSO `& `([#`(+1]={t=x,i=i}`'
`'
`"`(
`'
`$M.trip()
`!G,shown,`0,cand,n,at,`=,held=L.at()
`!t,_,why=L.current()
`2not(G `#shown `#t `#at)`*held `*why=="catchup"`*`Jchar.reaccept `*I.at()~=G `*`)at]~=t
`*`1t,"[ASEDP]")`&
`"`G
`'
`!`?=`M`0,at,`=)
`?=`? `#`8
`2`,`? `& `"`G `'
`!c,`(,on=`-min(I.cursorIndex(),shown),{},{}
f`*_,i`%`?)do
`!row=`)i]
`!`6=`;=="`6"
`2i==at `*`;=="done"or(`6 `#L.p`'ing(i,c)`#L.able(i,c)`#`,L.hard(G,row))`&
`([#`(+1]={t=row,i=i,`6=`6}
on[i]`E
`'
`'
`(.`L=`L(G,`(,t,`H)
if#`(<2 `#`,`(.`L`K`& `"`G `'
`(.id=`D#`(>1 `#`)`?`K]`*t)
`(`I,`(`B="",0
f`*_,m`%`()do `(`I=`(`I ..(m.`6 `#m.i .." "or"")`'
f`*_,m`%`(.`L)do `(`I=`(`I .. m.i .." "`'
f`*k=1,n do
`2`,on[cand[k]]`& `(`B=`(`B+1 `'
`'
`"`(
`'
]==]
