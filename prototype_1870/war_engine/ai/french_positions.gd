extends RefCounted
# Geometry from the authorized planning world; no hidden target or rule change.
static func battery_lanes(e) -> Dictionary:
 var result={}
 for n in range(e.state.units.size()):
  if int(e.state.units[n].side)!=int(e.state.side) or not e.artillery(n):continue
  var origin=e.unit_cell(e.state.units[n]);var targets=[]
  for j in range(e.state.units.size()):
   if int(e.state.units[j].side)==int(e.state.side):continue
   var target=e.unit_cell(e.state.units[j])
   if e.distance(origin,target)<=int(e.weapon(n).range) and e.line_status(origin,target)=="ok":targets.append(target)
  if not targets.is_empty():result[n]=targets
 return result
static func retains_lanes(e,n: int,pos: int,lanes: Dictionary) -> bool:
 var start=e.unit_cell(e.state.units[n])
 if pos==start:return true
 if e.unit_at(pos)>=0:return false
 var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y]);var retained=true
 for gun in lanes:
  if int(gun)==n:continue
  var clear=false
  for target in lanes[gun]:
   if e.line_status(e.unit_cell(e.state.units[gun]),int(target))=="ok":clear=true;break
  if not clear:retained=false;break
 e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
 return retained
