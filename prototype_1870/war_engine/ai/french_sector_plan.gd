extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const FirePlan=preload("res://war_engine/ai/french_fire_plan.gd")
# French Hard only: observed-world orders, paid by the unchanged native engine.
# A cut formation gets a chance to restore a real liaison before optional work.
static func rescue(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.can_act(n) or u.morale=="routed" or e.artillery(n):continue
  var origin=d.origin_links[n]
  if origin.command_ok or origin.supply_ok:continue
  if d.networks.is_empty():continue
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0:continue
   var report=Support.strict_report(e,n,d.networks,cell)
   if not report.command_ok and not report.supply_ok or report.encircled:continue
   # The safe destination must reconnect to the army, not just the map edge.
   var support=0
   for ally in d.origin_links:
    if ally!=n and not e.headquarters(ally) and e.state.units[ally].morale!="routed" and e.distance(cell,int(d.origin_links[ally].pos))<=3:support+=1
   if support==0:continue
   var score=500.0+float(u.strength)*0.03+float(u.get("isolation_turns",0))*100.0
   score+=float(int(report.command_ok)+int(report.supply_ok))*80.0
   score-=float(reach.costs[cell])*10.0+float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)*40.0
   if score>value:value=score;best=move_order(e,n,cell,reach)
 return best

# A detected imminent assault must not be overridden by the ordinary fire
# score. Fall back only if a real reachable, supported firing position exists.
static func evacuate_gun(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.can_act(n) or not e.artillery(n) or u.morale=="routed":continue
  var urgent=d.battery_exposed(e,n,start);var shelter=d.battery_needs_shelter(e,n,start)
  if not urgent and not shelter:continue
  var ap=int(u.ap);var deployed=bool(u.deployed);var done=bool(u.done)
  var limber=int(e.weapon(n).deployment_ap) if deployed else 0
  if ap<=limber:continue
  u.deployed=false;u.ap=ap-limber
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or d.battery_exposed(e,n,cell):continue
   if shelter and not urgent:
    if float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)>0.65:continue
    var rear=int(e.pack.rules.support.rear_rows[int(e.state.side)])
    if absi(e.cell(cell).y-rear)>absi(e.cell(start).y-rear):continue
   var links=Support.strict_report(e,n,d.networks,cell) if not d.networks.is_empty() else {}
   if not links.is_empty() and (not links.supply_ok or links.encircled or d.origin_links[n].command_ok and not links.command_ok):continue
   var supported=false
   for ally in d.origin_links:
    if ally!=n and not e.headquarters(ally) and not e.artillery(ally) and e.state.units[ally].morale!="routed" and e.distance(cell,int(d.origin_links[ally].pos))<=3:supported=true;break
   if not supported:continue
   var order=move_order(e,n,cell,reach);var exposure=d.battery_route_exposure(e,n,order.path)
   if exposure<0:continue
   var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y]);u.deployed=true;u.ap=e.max_ap(n);u.done=false
   var fire_value=FirePlan.lane_value(e,n)
   var score=(180.0+fire_value*3.0 if fire_value>0 else 0.0)-float(exposure)*25.0-float(reach.costs[cell])*16.0-float(e.distance(start,cell))*18.0
   # Leave a buffer, not merely the first hex outside today's assault zone.
   # Keep the existing route/cost penalties so unnecessarily long retreats
   # remain unattractive. Prefer setup now when the budget permits it.
   if fire_value>0:
    score+=float(d.battery_clearance(e,n,cell))*40.0
    if load("res://war_engine/ai/french_batteries.gd").screen(e,d,n,cell):score+=35.0
   score+=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*35.0
   # Height helps only when it produces a real lane. A safe emergency escape
   # remains possible when no reachable firing position exists.
   if fire_value>0:score+=clampf(e.elevation(cell),0.0,2.0)*22.0
   if ap-limber-int(reach.costs[cell])>=int(e.weapon(n).deployment_ap):score+=45.0
   e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y]);u.ap=ap-limber;u.deployed=false;u.done=done
   if score>value:
    value=score;best=move_order(e,n,cell,reach)
    if deployed:best.kind="limber"
  # No immediately reachable cover: begin a paid route to a real shelter.
  if best.is_empty() and shelter and not urgent:
   var fallback=d.battery_shelter_route(e,n,start,reach)
   if not fallback.is_empty():
    best=fallback
    if deployed:best.kind="limber"
  u.ap=ap;u.deployed=deployed;u.done=done
 return best

static func occupy_woerth(e,d) -> Dictionary:
 for objective in d.goals:
  # The stable scenario ID remains elsasshausen; its actual location/name is Wœrth.
  if str(objective.id)!="elsasshausen" or e.objective_owner(objective)!=int(e.state.side):continue
  var goal=e.objective_cell(objective)
  if e.unit_at(goal)>=0:return {}
  for n in d.garrisons:
   if int(d.garrisons[n])!=goal or not e.can_act(n) or d.needs_withdrawal(e,n,e.unit_cell(e.state.units[n])):continue
   var u=e.state.units[n]
   if e.artillery(n) or e.cavalry(n) or e.headquarters(n) or u.morale!="stable" or float(u.strength)<float(u.initial_strength)*0.35:continue
   var reach=e.reach(n)
   if not reach.costs.has(goal):continue
   var links=Support.strict_report(e,n,d.networks,goal) if not d.networks.is_empty() else {}
   if not links.is_empty() and (not links.supply_ok or links.encircled):continue
   # Do not rush an empty but untenable village under an overwhelming assault.
   var attackers=0.0
   for j in d.threats:
    if e.distance(goal,e.unit_cell(e.state.units[j]))<=1:attackers+=e.attack_power_against(j,n)
   if attackers>d.holding_power(e,n,-1,goal)*1.25:continue
   return move_order(e,n,goal,reach)
 return {}

# Bring a spare infantry screen into place before optional gun relocation.
# At most two PA: the escort retains the budget for one ordinary rifle volley.
static func cover_battery(e,d) -> Dictionary:
 for n in d.battery_screens:
  var u=e.state.units[n];var goal=int(d.battery_screens[n]);var start=e.unit_cell(u)
  if not e.can_act(n) or u.get("entrenched",false) or start==goal or e.unit_at(goal)>=0:continue
  if not e.objective_at(start).is_empty() or d.needs_withdrawal(e,n,start):continue
  var reach=e.reach(n)
  if not reach.costs.has(goal) or int(reach.costs[goal])+int(e.weapon(n).ap)>int(u.ap):continue
  var links=Support.strict_report(e,n,d.networks,goal) if not d.networks.is_empty() else {}
  if not links.is_empty() and (not links.supply_ok or not links.command_ok or links.encircled):continue
  return move_order(e,n,goal,reach)
 return {}

# Forecast an observed infantry unit using its public base budget. No hidden
# current AP/links are consulted; all temporary planning fields are restored.
static func assault_zone(e,n: int) -> Dictionary:
 var u=e.state.units[n];var ap=int(u.ap);var done=bool(u.done);var deployed=bool(u.deployed);var side=e.state.side
 var budget=e.action_budget(u)
 u.ap=budget;u.done=false;u.deployed=false;e.state.side=int(u.side)
 var reachable=e.reach(n);var zone={};var attack=e.assault_cost(n)
 for cell in reachable.costs:
  if int(reachable.costs[cell])+attack>budget:continue
  var occupant=e.unit_at(cell)
  if occupant>=0 and occupant!=n:continue
  for target in e.neighbours(cell):
   if not e.open_river(cell,target):zone[target]=true
 u.ap=ap;u.done=done;u.deployed=deployed;e.state.side=side
 return zone

static func move_order(e,n: int,cell: int,reach: Dictionary) -> Dictionary:
 var path=[cell]
 while reach.parents.has(path[0]):path.push_front(int(reach.parents[path[0]]))
 return {"kind":"move","unit":e.state.units[n].id,"path":path}
