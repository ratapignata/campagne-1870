extends RefCounted
const Sector=preload("res://tests/reference_v76/french_sector_plan.gd")
const FirePlan=preload("res://tests/reference_v76/french_fire_plan.gd")
# Forecast after vacating the old battery hex. A badly weakened regiment can
# still overwhelm a gun: compare native current power, not its initial percent.
static func assault_exposed(e,d,n: int,pos: int) -> bool:
 var u=e.state.units[n];var start=e.unit_cell(u);var entrenched=bool(u.get("entrenched",false));var occupant=e.unit_at(pos)
 if pos!=start and occupant>=0:return true
 if pos!=start:
  var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y]);u.entrenched=false
 var danger=false
 for j in d.threats:
  if e.artillery(j) or e.headquarters(j) or e.distance(pos,e.unit_cell(e.state.units[j]))>5:continue
  if e.attack_power_against(j,n)<e.defence_power_against(n,j):continue
  var key="gun:"+str(n)+":"+str(j)+":"+str(pos)
  if not d.assault_zones.has(key):d.assault_zones[key]=Sector.assault_zone(e,j)
  if d.assault_zones[key].has(pos):danger=true;break
 if pos!=start:e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
 u.entrenched=entrenched
 return danger

static func lethal_fire(e,d,n: int,pos: int) -> bool:
 var u=e.state.units[n]
 if float(u.strength)>float(u.initial_strength)*0.5:return false
 var start=e.unit_cell(u);var dug=bool(u.get("entrenched",false))
 if pos!=start:
  if e.unit_at(pos)>=0:return true
  var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y]);u.entrenched=false
 var loss=FirePlan.incoming_fire(e,n)
 if pos!=start:e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
 u.entrenched=dug
 return loss>=float(u.strength)*0.8

# A discovery may interrupt a route. Prefer leaving the initial danger fast,
# and reject a route that enters a new assault zone after reaching shelter.
static func route_exposure(e,d,n: int,path: Array) -> int:
 var start=e.unit_cell(e.state.units[n]);var dug=bool(e.state.units[n].get("entrenched",false));var safe=false;var exposed=0;var spent=0;var valid=true
 for k in range(1,path.size()):
  var pos=int(path[k]);spent+=e.step_cost(n,int(path[k-1]),pos)
  var occupant=e.unit_at(pos)
  if occupant>=0 and occupant!=n:continue
  var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y]);e.state.units[n].entrenched=false
  if assault_exposed(e,d,n,pos):
   if safe:valid=false;break
   exposed=spent
  else:safe=true
 e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y]);e.state.units[n].entrenched=dug
 return exposed if valid and safe else -1
