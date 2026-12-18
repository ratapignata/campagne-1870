extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Rifle=preload("res://war_engine/ai/french_rifle_positions.gd")
const Lanes=preload("res://war_engine/ai/french_positions.gd")

static func major(e,d) -> Dictionary:
 for point in d.goals:
  if int(point.points)==3 and e.objective_owner(point)==int(e.state.side):return point
 return {}

static func prepare(e,d):
 var point=major(e,d)
 if point.is_empty():return
 var goal=e.objective_cell(point)
 # One supporting regiment, behind the major point, is enough. Do not
 # concentrate the whole army or take defenders from the other objectives.
 for n in d.origin_links:
  var u=e.state.units[n];var at=int(d.origin_links[n].pos)
  if not Infantry.infantry(e,n) or u.morale!="stable" or not e.objective_at(at).is_empty():continue
  if not u.get("command_ok",true) or not u.get("supply_ok",true) or d.withdraw90.has(n):continue
  if float(u.strength)<float(u.initial_strength)*(1.0-float(e.pack.rules.morale.major_losses)):continue
  if d.garrisons.has(n) and int(d.garrisons[n])!=goal:continue
  if e.distance(at,goal)<=2 and e.distance(at,d.rally88)<e.distance(goal,d.rally88) and e.pack.map.tiles[at] in ["forest","village"]:
   d.depth90[n]=true;return

static func choose(e,d) -> Dictionary:
 if not d.depth90.is_empty():return {}
 var point=major(e,d)
 if point.is_empty():return {}
 var goal=e.objective_cell(point);var old=e.unit_at(goal)
 if old<0 or int(e.state.units[old].side)!=int(e.state.side):return {}
 if d.enemy_distance(e,goal)>4 and d.incoming(e,old)<=0:return {}
 var lanes=Lanes.battery_lanes(e);var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or e.distance(start,goal)>4 or u.get("entrenched",false):continue
  if float(u.strength)<float(u.initial_strength)*(1.0-float(e.pack.rules.morale.major_losses)):continue
  if not e.objective_at(start).is_empty() or d.garrisons.has(n) or d.supply_guards.has(n) or d.guards.has(n) or d.battery_screens.has(n) or d.screens90.has(n):continue
  if d.withdraw90.has(n) or not u.get("command_ok",true) or not u.get("supply_ok",true):continue
  var reach=e.reach(n)
  for at in reach.costs:
   if at==start or e.unit_at(at)>=0 or not e.objective_at(at).is_empty() or e.distance(at,goal)>2:continue
   if e.distance(at,d.rally88)>=e.distance(goal,d.rally88) or e.pack.map.tiles[at] not in ["forest","village"]:continue
   if d.enemy_distance(e,at)<=1 or d.safe_exits(e,n,at)<2:continue
   if not Rifle.keeps_support(e,d,n,at) or not Lanes.retains_lanes(e,n,at,lanes):continue
   var links=Support.strict_report(e,n,d.networks,at)
   if not links.command_ok or not links.supply_ok or links.encircled or d.encirclement_risk(e,n,at)>d.encirclement_risk(e,n,start):continue
   var reserve=int(e.weapon(n).ap)+(int(e.pack.rules.formations.change_ap) if e.formation(n)=="column" else 0)
   if int(u.ap)-int(reach.costs[at])<reserve:continue
   var score=200.0-float(reach.costs[at])*12.0-float(e.distance(at,goal))*15.0
   if score>value:value=score;best=Sector.move_order(e,n,at,reach);best.v90_major_depth=true
 return best
