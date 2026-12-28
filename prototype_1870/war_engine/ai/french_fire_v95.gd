extends RefCounted
const Wood=preload("res://war_engine/ai/french_woodland_v94.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Prepared=preload("res://war_engine/ai/french_prepared_defence.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Lanes=preload("res://war_engine/ai/french_batteries_v83.gd")

static func safe_station(e,d,n: int,c: Dictionary) -> bool:
 var u=e.state.units[n];var at=e.unit_cell(u)
 if not e.can_act(n) or e.headquarters(n) or e.cavalry(n) or u.morale=="routed":return false
 if not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("encircled",false):return false
 if d.needs_withdrawal(e,n,at):return false
 if e.artillery(n):return not d.battery_exposed(e,n,at) and not d.battery_needs_shelter(e,n,at)
 # Close-contact entrenchment and favorable counters retain their old order.
 if d.enemy_distance(e,at)<=2:return false
 if not u.entrenched and Prepared.assault_danger(e,d,at):return false
 if d.battery_screens.has(n) and int(d.battery_screens[n])!=at:return false
 if Wood.imminent(e,d,n):return false
 return not c.cells.has(at) or Wood.gun_exposure(e,d,n,at,c)==0.0

static func ready(e,d,brain,c: Dictionary) -> Dictionary:
 # Open a blocked cannon lane before its infantry blockers spend their PA.
 var clearing=Fire.clear_lane(e,d)
 if not clearing.is_empty():clearing.v95_fire_lane=true;return clearing
 var saved={}
 for n in d.origin_links:
  if not safe_station(e,d,n,c):saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=brain.gun_fire(e,d)
 if action.is_empty():action=brain.rifle_fire(e,d)
 for n in saved:e.state.units[n].done=saved[n]
 if not action.is_empty():action.v95_stationary_fire=true
 return action

static func screened(e,d,n: int,at: int) -> bool:
 var near_enemy=100
 for j in d.threats:
  if not e.artillery(j) and not e.headquarters(j):near_enemy=mini(near_enemy,e.distance(at,e.unit_cell(e.state.units[j])))
 var radius=2 if near_enemy<=3 else 3
 for ally in d.origin_links:
  if ally!=n and Infantry.infantry(e,ally) and e.distance(at,e.unit_cell(e.state.units[ally]))<=radius:return true
 return false

# Only optional gun travel is restricted. Urgent native withdrawals retain
# their existing right to a temporarily silent but safer shelter.
static func permits_gun_travel(e,d,n: int,a: Dictionary,brain=null) -> bool:
 if n<0 or not e.artillery(n) or a.kind not in ["move","limber"] or not a.has("path"):return true
 var u=e.state.units[n];var start=e.unit_cell(u)
 if u.morale=="routed" or d.battery_exposed(e,n,start) or d.battery_needs_shelter(e,n,start) or d.needs_withdrawal(e,n,start) or not u.get("supply_ok",true) or not u.get("command_ok",true):return true
 if Lanes.lane(e,n)>0.0:return false
 var at=int(a.path[-1]);var objective=e.objective_at(start)
 if brain!=null and not objective.is_empty() and int(objective.points)==3 and e.objective_owner(objective)==int(e.state.side):
  var replacement=brain.centre_reserve(e,d,start,n)
  if not replacement.is_empty() and e.distance(start,at)==1 and at not in replacement.path:return true
 var links=Wood.fresh_links(e,n,at)
 if links.encircled or not links.command_ok or not links.supply_ok or not screened(e,d,n,at):return false
 var old=u.cell.duplicate();var occupancy=e.planning_occupants.duplicate();var cell=e.cell(at);var dug=bool(u.entrenched)
 e.set_planning_cell(n,[cell.x,cell.y]);u.entrenched=false
 var useful=Lanes.lane(e,n)>0.0
 e.set_planning_cell(n,old);u.entrenched=dug;e.planning_occupants=occupancy
 if useful:return true
 for j in d.threats:
  if not e.headquarters(j) and e.distance(at,e.unit_cell(e.state.units[j]))<e.distance(start,e.unit_cell(e.state.units[j])):return true
 return false
