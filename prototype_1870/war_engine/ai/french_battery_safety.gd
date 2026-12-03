extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const FirePlan=preload("res://war_engine/ai/french_fire_plan.gd")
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

# Ranking a retreat: how much movement an observed enemy must pay BEFORE it
# can reach an adjacent assault hex. This is a geometric buffer, not extra
# enemy AP or a change to native assault legality. Full public movement budget
# is used; immediate danger still uses assault_exposed with assault AP reserved.
static func clearance(e,d,n: int,pos: int) -> int:
 var start=e.unit_cell(e.state.units[n]);var occupant=e.unit_at(pos);var dug=bool(e.state.units[n].get("entrenched",false))
 if pos!=start and occupant>=0:return 0
 if pos!=start:
  var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y])
 if d.origin_links.has(n) and int(d.origin_links[n].pos)!=pos:e.state.units[n].entrenched=false
 var margin=8
 for j in d.threats:
  if e.artillery(j) or e.headquarters(j) or e.attack_power_against(j,n)<e.defence_power_against(n,j):continue
  var foe=e.state.units[j];var budget=e.action_budget(foe)
  if e.distance(pos,e.unit_cell(foe))>budget+1:continue
  var key="clearance:"+str(n)+":"+str(j)+":"+str(pos)
  if not d.assault_zones.has(key):
   var ap=int(foe.ap);var done=bool(foe.done);var deployed=bool(foe.deployed);var side=e.state.side
   foe.ap=budget;foe.done=false;foe.deployed=false;e.state.side=int(foe.side)
   var reach=e.reach(j);var cheapest=budget+8
   for cell in e.neighbours(pos):
    if e.open_river(cell,pos) or not reach.costs.has(cell):continue
    var at=e.unit_at(cell)
    if at>=0 and at!=j:continue
    cheapest=mini(cheapest,int(reach.costs[cell]))
   foe.ap=ap;foe.done=done;foe.deployed=deployed;e.state.side=side
   d.assault_zones[key]=maxi(0,cheapest-maxi(0,budget-e.assault_cost(j)))
  margin=mini(margin,int(d.assault_zones[key]))
 if pos!=start:e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
 e.state.units[n].entrenched=dug
 return margin

# Own losses are authorized even when the shooter is outside observation.
# A battery with native major losses should not spend its last crews on weak
# shots in the open. Shelter is a preference, not an invented enemy location.
static func needs_shelter(e,n: int,pos: int) -> bool:
 var u=e.state.units[n]
 return float(u.get("casualties",0))/maxf(1.0,float(u.initial_strength))>=float(e.pack.rules.morale.major_losses) and float(e.pack.terrains[e.pack.map.tiles[pos]].fire_received)>0.65

# A covered shelter can be more than one activation away. Plan through the
# native unlimited preview, but return ONLY a prefix affordable right now.
# No persistent goal, teleportation, extra AP or hidden shooter is used.
static func shelter_route(e,d,n: int,start: int,reach: Dictionary) -> Dictionary:
 var full=e.reach(n,true);var best={};var value=-INF;var rear=int(e.pack.rules.support.rear_rows[int(e.state.side)])
 for goal in full.costs:
  if e.unit_at(goal)>=0 or float(e.pack.terrains[e.pack.map.tiles[goal]].fire_received)>0.65:continue
  if absi(e.cell(goal).y-rear)>absi(e.cell(start).y-rear):continue
  var links=Support.strict_report(e,n,d.networks,goal) if not d.networks.is_empty() else {}
  if not links.is_empty() and (not links.supply_ok or links.encircled or d.origin_links[n].command_ok and not links.command_ok):continue
  var supported=false
  for ally in d.origin_links:
   if ally==n:continue
   if e.distance(goal,int(d.origin_links[ally].pos))<=(2 if e.headquarters(ally) else 3):supported=true;break
  if not supported:continue
  var path=Sector.move_order(e,n,goal,full).path;var stop=-1
  for k in range(1,path.size()):
   var cell=int(path[k])
   if not reach.costs.has(cell):break
   if e.unit_at(cell)<0:stop=k
  if stop<1:continue
  var prefix=path.slice(0,stop+1);var dest=int(prefix[-1])
  if d.battery_exposed(e,n,dest) or d.battery_route_exposure(e,n,prefix)<0:continue
  var local=Support.strict_report(e,n,d.networks,dest) if not d.networks.is_empty() else {}
  if not local.is_empty() and (not local.supply_ok or local.encircled or d.origin_links[n].command_ok and not local.command_ok):continue
  var score=100.0-float(full.costs[goal])*8.0+float(reach.costs[dest])*2.0+(1.0-float(e.pack.terrains[e.pack.map.tiles[goal]].fire_received))*30.0
  if score>value:value=score;best={"kind":"move","unit":e.state.units[n].id,"path":prefix}
 return best

# A blocked assault route does not disable rifle fire across the river.
# Keep a gun outside the actual firing reach of a substantial observed foot
# formation; weak remnants do not automatically expel a stronger battery.
static func smallarms_exposed(e,d,n: int,pos: int) -> bool:
 var u=e.state.units[n];var start=e.unit_cell(u);var dug=bool(u.get("entrenched",false))
 if pos!=start:
  if e.unit_at(pos)>=0:return true
  var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y]);u.entrenched=false
 var danger=false
 for j in d.threats:
  if e.artillery(j) or e.headquarters(j) or e.cavalry(j) or not bool(e.weapon(j).get("can_fire",true)):continue
  var enemy=e.unit_cell(e.state.units[j])
  if e.distance(enemy,pos)>int(e.weapon(j).range) or e.attack_power_against(j,n)<e.defence_power_against(n,j):continue
  if e.line_status(enemy,pos)=="ok":danger=true;break
 if pos!=start:e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
 u.entrenched=dug
 return danger
