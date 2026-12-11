extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Relief=preload("res://war_engine/ai/french_garrison_relief.gd")
const Rifle=preload("res://war_engine/ai/french_rifle_positions.gd")
const Positions=preload("res://war_engine/ai/french_positions.gd")
const Counter=preload("res://war_engine/ai/french_counterattacks.gd")
const Prepared=preload("res://war_engine/ai/french_prepared_defence.gd")

static func woerth(e,d) -> Dictionary:
 for point in d.goals:
  if str(point.id)=="elsasshausen" and e.objective_owner(point)==int(e.state.side):return point
 return {}

static func replacement(e,d,goal: int,old: int) -> Dictionary:
 var best={};var value=-INF;var strength=int(e.state.units[old].strength)
 e.state.units[old].strength=0;e.planning_occupants.erase(goal)
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if n==old or not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable":continue
  if float(u.strength)<1000.0 or int(u.strength)<=strength or not u.get("command_ok",true) or not u.get("supply_ok",true):continue
  if not e.objective_at(start).is_empty() or e.distance(start,goal)>3 or d.supply_guards.has(n):continue
  if d.battery_screens.has(n) and e.distance(goal,int(d.battery_screens[n]))>1:continue
  if not Rifle.keeps_support(e,d,n,goal):continue
  var reach=e.reach(n)
  if not reach.costs.has(goal):continue
  # A marching replacement must retain the real formation-change budget.
  if e.formation(n)=="column" and int(reach.costs[goal])+int(e.pack.rules.formations.change_ap)>int(u.ap):continue
  var c=e.cell(goal);e.set_planning_cell(n,[c.x,c.y]);var net=Support.strict_networks(e,int(e.state.side));var links=Support.strict_report(e,n,net)
  e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
  if not links.command_ok or not links.supply_ok or links.encircled:continue
  var score=float(u.strength)-float(reach.costs[goal])*40.0
  if int(u.ap)-int(reach.costs[goal])>=int(e.pack.rules.entrenchment.ap):score+=150.0
  if score>value:value=score;best=Sector.move_order(e,n,goal,reach)
 e.state.units[old].strength=strength;e.planning_occupants[goal]=old
 return best

# Wœrth already has a garrison in the observed human game. Replace a worn
# defender before the next concentrated bombardment instead of requiring a
# 1.5x larger replacement which a fresh regiment often cannot satisfy.
static func relief(e,d) -> Dictionary:
 var point=woerth(e,d)
 if point.is_empty():return {}
 var goal=e.objective_cell(point);var old=e.unit_at(goal)
 if old<0 or int(e.state.units[old].side)!=int(e.state.side) or not Infantry.infantry(e,old) or not e.can_act(old):return {}
 var u=e.state.units[old]
 if not Relief.exhausted(e,old) or u.morale=="routed" or not u.get("supply_ok",true):return {}
 var fresh=replacement(e,d,goal,old)
 if fresh.is_empty():return {}
 var reach=e.reach(old);var best={};var value=-INF
 for cell in reach.costs:
  if cell==goal or e.unit_at(cell)>=0 or cell in fresh.path or not e.objective_at(cell).is_empty() or e.distance(goal,cell)>2:continue
  if d.enemy_distance(e,cell)<=1 or not Rifle.keeps_support(e,d,old,cell):continue
  var links=Support.strict_report(e,old,d.networks,cell)
  if not links.command_ok or not links.supply_ok or links.encircled:continue
  var saved=d.assault_zones;d.assault_zones={};var danger=Prepared.assault_danger(e,d,cell);d.assault_zones=saved
  if danger:continue
  var score=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*100.0-float(reach.costs[cell])*20.0
  if int(u.ap)-int(reach.costs[cell])>=int(e.weapon(old).ap):score+=80.0
  if score>value:value=score;best=Sector.move_order(e,old,cell,reach)
 return best

static func support(e,d) -> Dictionary:
 var point=woerth(e,d)
 if point.is_empty():return {}
 var goal=e.objective_cell(point);var old=e.unit_at(goal)
 if old<0 or int(e.state.units[old].side)!=int(e.state.side) or not Infantry.infantry(e,old):return {}
 var pressure=d.incoming(e,old)
 if pressure<=0 or pressure+float(e.state.units[old].casualties)<float(e.state.units[old].initial_strength)*float(e.pack.rules.morale.major_losses):return {}
 var local=0
 for n in d.origin_links:
  if Infantry.infantry(e,n) and e.state.units[n].morale!="routed" and e.distance(goal,int(d.origin_links[n].pos))<=2:local+=1
 if local>=3:return {}
 var best={};var value=-INF;var lanes=Positions.battery_lanes(e)
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or float(u.strength)<1000.0 or u.get("entrenched",false):continue
  if not e.objective_at(start).is_empty() or d.battery_screens.has(n) or d.supply_guards.has(n) or d.guards.has(n):continue
  if e.distance(start,goal)>4 or e.distance(start,goal)<=2 or d.needs_withdrawal(e,n,start):continue
  if not u.get("command_ok",true) or not u.get("supply_ok",true):continue
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or e.distance(cell,goal)>2 or e.distance(cell,goal)<1 or e.cell(cell).y>e.cell(goal).y:continue
   if int(reach.costs[cell])+int(e.weapon(n).ap)>int(u.ap) or d.enemy_distance(e,cell)<=1:continue
   if float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)>0.65 or d.safe_exits(e,n,cell)<2 or not Rifle.keeps_support(e,d,n,cell):continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if not links.command_ok or not links.supply_ok or links.encircled or not Positions.retains_lanes(e,n,cell,lanes):continue
   if d.encirclement_risk(e,n,cell)>d.encirclement_risk(e,n,start):continue
   var score=200.0-float(reach.costs[cell])*15.0-float(e.distance(cell,goal))*20.0+(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*60.0
   if score>value:value=score;best=Sector.move_order(e,n,cell,reach)
 return best

static func fallback(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u);var anchor=d.anchor(e,n)
  if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale=="routed" or anchor<0 or not d.needs_withdrawal(e,n,start):continue
  var reach=e.reach(n);var before=d.encirclement_risk(e,n,start)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or e.distance(cell,anchor)>3 or d.enemy_distance(e,cell)<=1:continue
   if float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)>0.65 or d.safe_exits(e,n,cell)<2:continue
   if d.corridor_alerts.has(n) and Prepared.projected_exits(e,d,n,cell)<2:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if not links.supply_ok or links.encircled or d.origin_links[n].command_ok and not links.command_ok:continue
   var after=d.encirclement_risk(e,n,cell)
   if after>=before or d.needs_withdrawal(e,n,cell):continue
   var score=500.0+(before-after)*40.0-float(reach.costs[cell])*15.0-float(e.distance(cell,anchor))*15.0
   score+=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*80.0
   if int(u.ap)-int(reach.costs[cell])>=int(e.weapon(n).ap):score+=80.0
   if score>value:value=score;best=Sector.move_order(e,n,cell,reach)
 return best

static func counter(e,d,brain) -> Dictionary:
 var order=Counter.choose(e,d,brain)
 if order.is_empty():return {}
 var j=e.unit_index(str(order.get("target",order.get("counter_target",""))))
 if j<0 or e.state.units[j].morale=="stable" and not e.cavalry(j):return {}
 for point in d.goals:
  if e.distance(e.unit_cell(e.state.units[j]),e.objective_cell(point))<=2:return order
 return {}
