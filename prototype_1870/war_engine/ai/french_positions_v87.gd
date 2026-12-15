extends RefCounted
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Relief87=preload("res://war_engine/ai/french_garrison_relief.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")

static func holding_post(e,d,n: int) -> bool:
 var u=e.state.units[n];var at=e.unit_cell(u)
 if not Infantry.infantry(e,n) or u.morale!="stable" or e.pack.map.tiles[at] not in ["forest","village"]:return false
 if not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("encircled",false) or d.needs_withdrawal(e,n,at):return false
 if d.garrisons.has(n) and int(d.garrisons[n])!=at:return false
 if d.battery_screens.has(n) and int(d.battery_screens[n])!=at:return false
 if d.guards.has(n) and e.distance(at,int(d.guards[n]))>1:return false
 if d.supply_guards.has(n) and e.distance(at,int(d.supply_guards[n]))>3:return false
 for point in d.goals:
  if e.objective_owner(point)==int(e.state.side) and e.distance(at,e.objective_cell(point))<=3:return true
 for ally in d.origin_links:
  if e.artillery(ally) and e.distance(at,int(d.origin_links[ally].pos))<=2:return true
 return false

static func prepare(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  if e.entrench_status(n)!="ok" or not holding_post(e,d,n):continue
  var u=e.state.units[n];var targets=Fire.targets(e,n)
  if e.formation(n)=="column" and not targets.is_empty():continue
  if not targets.is_empty() and int(u.ap)<int(e.pack.rules.entrenchment.ap)+int(e.weapon(n).ap):continue
  var point=e.objective_at(e.unit_cell(u))
  var score=float(u.strength)*0.01+(float(point.points)*30.0 if not point.is_empty() else 0.0)
  if d.battery_screens.has(n):score+=20.0
  if score>value:value=score;best={"kind":"entrench","unit":u.id}
 return best

static func keep_position(e,d,n: int) -> bool:
 var u=e.state.units[n];var at=e.unit_cell(u)
 if e.artillery(n):
  if u.morale!="stable" or not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("encircled",false):return false
  if d.battery_exposed(e,n,at) or d.battery_needs_shelter(e,n,at):return false
  var ap=int(u.ap);var deployed=bool(u.deployed);var done=bool(u.done)
  u.ap=e.max_ap(n);u.deployed=true;u.done=false
  var productive=not Fire.targets(e,n).is_empty()
  u.ap=ap;u.deployed=deployed;u.done=done
  return productive
 if not e.objective_at(at).is_empty() and Relief87.small_or_worn(u,e.pack.rules):return false
 return float(u.strength)>float(u.initial_strength)*(1.0-float(e.pack.rules.morale.major_losses)) and u.get("entrenched",false) and holding_post(e,d,n)
