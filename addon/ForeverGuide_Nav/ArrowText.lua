-- Generated from ArrowRare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.arrowText = [==[
local 
:SetPoint("TOP"
and 
function 
target
return 
frame
instance
 then 
Arrow
if not 
end
zone
"BOTTOM",0,-2
M.isTravel(t)
NS.
ticked[t[1]..
icon
info
route
title
before
words(
.onArrive
:SetSize(
`
`!NS=ForeverGuideNS
if `0arrowText `#loadstring `#not `0compiling`)`&`,
`!`*,read=`0`*,`0State.read
`!M={}
`0`*Rare.`*=M
`$`/
`!`4=`0Progress.`4()
`&`4 `#t `#t[3]==3 `#not t[7][1]`#t[5]`#`0Route.flag(`4.steps[t[1]],"A")or false
`,
`$M.arrived(`%,ticked)
`!t,P,`6=`%[5],`0Progress,nil
if t `#t==P.current()`#`/then
`!step=`0char.ticks[t[1]]
`+`1 t[2]]`#not(type(step)=="table"`#step[t[2]])then
`1 t[2]]=true
`6=`0char.cursor
P.tick(t,true)
`,
`,
if `*`8`)`0safe(`*`8,t,`6)`,
`,
`$M.place(`%,`()
`!id,`-,land=`%[1],nil,nil
for _=1,`( `#8 or 1 do
`!`3=id `#C_Map `#read(C_Map.GetMapInfo,id)
if type(`3)~="table"or `0isSecret(`3.name)then break `,
land=`3.name
`-=`- or land
if `3.mapType==2`)break `,
id=`3.parentMapID
`,
`!at=("%.1f, %.1f"):format(`%[2],`%[3])
`+`-`)`&at `,
`+`(`)`&`- .." ".. at `,
return"Go to ".. `- ..(land~=`- and" (".. l`#..")"or"")
..(`%[8]+`(==1 `#`%[8]*`(==0 and", take the zeppelin. "or". ").. at
`,
`$M.make()
`!`'=CreateFrame("Frame",nil,UIParent)
`*.`'=`'
`':Hide()
`'`9160,90)
`'`",0,-120)
`!`2=`':CreateTexture(nil,"ARTWORK")
`2`948,48)
`2`")
`2:SetVertexColor(0.88,0.72,0.35)
`!`$`7font)
`!fs=`':CreateFontString(nil,"OVERLAY",_G[font]`#font or nil)
`+_G[font]`#fs.SetFont`)fs:SetFont(STANDARD_TEXT_FONT or"Fonts\\FRIZQT__.TTF",12,"OUTLINE")`,
`&fs
`,
`!`5=`7"GameFontNormal")
`5`",`2,`.)
`!line=`7"GameFontHighlight")
line`",`5,`.)
`&`',`2,line,`5
`,
]==]
