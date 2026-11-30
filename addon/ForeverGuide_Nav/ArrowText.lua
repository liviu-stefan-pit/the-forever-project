-- Generated from ArrowRare.lua by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.
ForeverGuideNS.arrowText = [==[
local NS=ForeverGuideNS
if NS.arrowText and loadstring and not NS.compiling then return end
local Arrow,read=NS.Arrow,NS.State.read
local M={}
NS.ArrowRare.Arrow=M
function M.isTravel(t)
local route=NS.Progress.route()
return route and t and t[3]==3 and not t[7][1]and t[5]and NS.Route.flag(route.steps[t[1]],"A")or false
end
function M.arrived(target,ticked)
local t,P,before=target[5],NS.Progress,nil
if t and t==P.current()and M.isTravel(t)then
local step=NS.char.ticks[t[1]]
if not ticked[t[1].. t[2]]and not(type(step)=="table"and step[t[2]])then
ticked[t[1].. t[2]]=true
before=NS.char.cursor
P.tick(t,true)
end
end
if Arrow.onArrive then NS.safe(Arrow.onArrive,t,before)end
end
function M.place(target,instance)
local id,zone,land=target[1],nil,nil
for _=1,instance and 8 or 1 do
local info=id and C_Map and read(C_Map.GetMapInfo,id)
if type(info)~="table"or NS.isSecret(info.name)then break end
land=info.name
zone=zone or land
if info.mapType==2 then break end
id=info.parentMapID
end
local at=("%.1f, %.1f"):format(target[2],target[3])
if not zone then return at end
if not instance then return zone .." ".. at end
return"Go to ".. zone ..(land~=zone and" (".. land ..")"or"")
..(target[8]+instance==1 and target[8]*instance==0 and", take the zeppelin. "or". ").. at
end
function M.make()
local frame=CreateFrame("Frame",nil,UIParent)
Arrow.frame=frame
frame:Hide()
frame:SetSize(160,90)
frame:SetPoint("TOP",0,-120)
local icon=frame:CreateTexture(nil,"ARTWORK")
icon:SetSize(48,48)
icon:SetPoint("TOP")
icon:SetVertexColor(0.88,0.72,0.35)
local title=frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
title:SetPoint("TOP",icon,"BOTTOM",0,-2)
local line=frame:CreateFontString(nil,"OVERLAY","GameFontHighlight")
line:SetPoint("TOP",title,"BOTTOM",0,-2)
return frame,icon,line,title
end
]==]
