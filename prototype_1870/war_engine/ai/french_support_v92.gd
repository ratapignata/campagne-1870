extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Positions=preload("res://war_engine/ai/french_positions_v84.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Risk=preload("res://war_engine/ai/french_sortie_safety_v92.gd")

static func escort(e,d) -> Dictionary:
 var best={};var value=-INF
 for gun in d.origin_links:
  var g=e.state.units[gun];var at=e.unit_cell(g)
  if not e.artillery(gun) or g.morale=="routed" or d.enemy_distance(e,at)>5 or Infantry.screen(e,d,gun,at):continue
  for n in d.origin_links:
   var u=e.state.units[n];var start=e.unit_cell(u)
   if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or u.get("entrenched",false):continue
   if d.garrisons.has(n) or d.guards.has(n) or d.supply_guards.has(n) or not e.objective_at(start).is_empty() or d.needs_withdrawal(e,n,start):continue
   if e.distance(start,at)>4 or not Fire.targets(e,n).is_empty():continue
   var reach=e.reach(n)
   for pos in e.neighbours(at):
    if e.unit_at(pos)>=0 or not reach.costs.has(pos) or int(reach.costs[pos])+int(e.weapon(n).ap)>int(u.ap) or d.enemy_distance(e,pos)<=1:continue
    if not Positions.Positions.retains_lanes(e,n,pos,Positions.Positions.battery_lanes(e)):continue
    var links=Support.strict_report(e,n,d.networks,pos)
    if not links.command_ok or not links.supply_ok or links.encircled:continue
    var score=200.0-float(reach.costs[pos])*12.0+(40.0 if e.pack.map.tiles[pos] in ["forest","village"] else 0.0)
    if score>value:value=score;best=Sector.move_order(e,n,pos,reach);best.v92_gun_escort=true
 return best

static func early_relief(e,d) -> Dictionary:
 var point=Positions.woerth(e,d)
 if point.is_empty():return {}
 var goal=e.objective_cell(point);var n=e.unit_at(goal)
 if n<0 or int(e.state.units[n].side)!=0 or not Infantry.infantry(e,n) or not e.can_act(n):return {}
 var u=e.state.units[n]
 if not u.get("command_ok",true) or not u.get("supply_ok",true) or u.morale!="stable":return {}
 if Risk.incoming(e,n)<float(u.strength)*float(e.pack.rules.morale.major_losses):return {}
 var replacement=Positions.replacement(e,d,goal,n)
 if replacement.is_empty():return {}
 var reach=e.reach(n);var best={};var value=-INF
 for at in reach.costs:
  if at==goal or e.unit_at(at)>=0 or at in replacement.path or not e.objective_at(at).is_empty() or e.distance(goal,at)>2 or d.enemy_distance(e,at)<=1:continue
  if e.pack.map.tiles[at] not in ["forest","village"]:continue
  var link=Support.strict_report(e,n,d.networks,at)
  if not link.command_ok or not link.supply_ok or link.encircled:continue
  if Positions.Prepared.assault_danger(e,d,at):continue
  var old=u.cell.duplicate();var c=e.cell(at);e.set_planning_cell(n,[c.x,c.y]);var fire=Risk.incoming(e,n);e.set_planning_cell(n,old)
  var score=-fire-float(reach.costs[at])*10.0
  if score>value:value=score;best=Sector.move_order(e,n,at,reach);best.v92_early_relief=true
 return best
