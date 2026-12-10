extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Positions=preload("res://war_engine/ai/french_positions.gd")
const Counter=preload("res://war_engine/ai/french_counterattacks.gd")

# Release a nearby spare, never an objective defender, escort, prepared firing
# line or supply guard. Keep a real shot budget after the support move.
static func support(e,d) -> Dictionary:
 var best={};var value=-INF;var lanes=Positions.battery_lanes(e)
 for goal in d.goals:
  if e.objective_owner(goal)!=int(e.state.side):continue
  var anchor=e.objective_cell(goal);var enemies=0;var local=0
  for j in d.threats:
   if not e.headquarters(j) and e.distance(anchor,e.unit_cell(e.state.units[j]))<=4:enemies+=1
  if enemies==0:continue
  for ally in d.origin_links:
   if Infantry.infantry(e,ally) and e.state.units[ally].morale!="routed" and e.distance(anchor,int(d.origin_links[ally].pos))<=2:local+=1
  if local>=3:continue
  for n in d.origin_links:
   var u=e.state.units[n];var start=e.unit_cell(u)
   if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or u.get("entrenched",false):continue
   if float(u.strength)<float(u.initial_strength)*0.6 or e.distance(start,anchor)>5:continue
   if d.garrisons.has(n) or d.guards.has(n) or d.battery_screens.has(n) or d.supply_guards.has(n) or not e.objective_at(start).is_empty():continue
   if not u.get("command_ok",true) or not u.get("supply_ok",true) or d.needs_withdrawal(e,n,start) or not Fire.targets(e,n).is_empty():continue
   if e.distance(start,anchor)<=2:continue
   var reach=e.reach(n)
   for cell in reach.costs:
    if cell==start or e.unit_at(cell)>=0 or e.distance(cell,anchor)>2 or e.distance(cell,anchor)<1:continue
    if int(reach.costs[cell])+int(e.weapon(n).ap)>int(u.ap) or d.enemy_distance(e,cell)<=1:continue
    if float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)>0.65 or d.safe_exits(e,n,cell)<2:continue
    var links=Support.strict_report(e,n,d.networks,cell)
    if not links.command_ok or not links.supply_ok or links.encircled or not Positions.retains_lanes(e,n,cell,lanes):continue
    if d.encirclement_risk(e,n,cell)>d.encirclement_risk(e,n,start):continue
    var rear=int(e.pack.rules.support.rear_rows[int(e.state.side)])
    if absi(e.cell(cell).y-rear)>absi(e.cell(anchor).y-rear):continue
    var score=float(goal.points)*25.0+float(enemies)*20.0-float(local)*30.0-float(reach.costs[cell])*12.0
    score+=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*40.0
    if score>value:value=score;best=Sector.move_order(e,n,cell,reach)
 return best

# Existing conservative native forecast and 25% loss bound remain. Promote a
# local opportunity after bombardment, before optional rifle fire spends its PA.
static func counter(e,d,brain) -> Dictionary:
 var order=Counter.choose(e,d,brain)
 if order.is_empty():return {}
 var target=str(order.get("target",order.get("counter_target","")));var j=e.unit_index(target)
 if j<0:return {}
 var near=false
 for goal in d.goals:
  if e.objective_owner(goal)==int(e.state.side) and e.distance(e.unit_cell(e.state.units[j]),e.objective_cell(goal))<=2:near=true
 if not near or e.state.units[j].morale=="stable" and not e.cavalry(j):return {}
 return order
