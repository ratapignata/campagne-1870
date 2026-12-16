extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Fields87=preload("res://war_engine/ai/french_positions_v87.gd")

static func fortify(e,d) -> Dictionary:
 for n in d.origin_links:
  var u=e.state.units[n];var at=e.unit_cell(u);var point=e.objective_at(at)
  if not Infantry.infantry(e,n) or point.is_empty() or e.objective_owner(point)!=int(e.state.side) or d.needs_withdrawal(e,n,at):continue
  if not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("entrenched",false):continue
  if e.formation(n)=="column" and e.formation_status(n,"line")=="ok":return {"kind":"formation","unit":u.id,"formation":"line"}
  if e.entrench_status(n)=="ok":
   if not Fire.targets(e,n).is_empty() and int(u.ap)<int(e.pack.rules.entrenchment.ap)+int(e.weapon(n).ap):continue
   return {"kind":"entrench","unit":u.id}
 return Fields87.prepare(e,d)

static func woods(e,d) -> Dictionary:
 var wood={}
 for point in d.goals:
  if str(point.id)=="niederwald" and e.objective_owner(point)==int(e.state.side):wood=point
 if wood.is_empty():return {}
 var anchor=e.objective_cell(wood);var covered=0
 for n in d.origin_links:
  var u=e.state.units[n];var at=e.unit_cell(u)
  if Infantry.infantry(e,n) and u.morale=="stable" and e.pack.map.tiles[at]=="forest" and e.distance(at,anchor)<=3 and u.get("command_ok",true) and u.get("supply_ok",true):covered+=1
 if covered>=3:return {}
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  # Recruit locally. The old five-hex radius diverted the central fresh
  # regiment which must remain available to relieve Wœrth under bombardment.
  if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or e.distance(start,anchor)>3:continue
  if u.get("entrenched",false) or not e.objective_at(start).is_empty() or d.garrisons.has(n) or d.guards.has(n) or d.supply_guards.has(n) or d.battery_screens.has(n) or d.needs_withdrawal(e,n,start):continue
  if not Fire.targets(e,n).is_empty():continue
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or e.pack.map.tiles[cell]!="forest" or e.distance(cell,anchor)>3:continue
   if d.enemy_distance(e,cell)<=1 or d.safe_exits(e,n,cell)<2:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if not links.command_ok or not links.supply_ok or links.encircled:continue
   if d.encirclement_risk(e,n,cell)>d.encirclement_risk(e,n,start):continue
   var separation=10
   for ally in d.origin_links:
    if ally!=n and Infantry.infantry(e,ally):separation=mini(separation,e.distance(cell,int(d.origin_links[ally].pos)))
   if separation>2:continue
   var score=180.0-float(reach.costs[cell])*12.0-float(e.distance(cell,anchor))*12.0
   if int(u.ap)-int(reach.costs[cell])>=int(e.pack.rules.entrenchment.ap):score+=60.0
   if score>value:value=score;best=Sector.move_order(e,n,cell,reach);best.v88_wood=true
 return best
