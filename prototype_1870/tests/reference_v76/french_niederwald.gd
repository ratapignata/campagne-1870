extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://tests/reference_v76/french_sector_plan.gd")
const Positions=preload("res://tests/reference_v76/french_positions.gd")
const Batteries=preload("res://tests/reference_v76/french_batteries.gd")
static func objective(e) -> Dictionary:
 for goal in e.objective_definitions():
  if str(goal.id)=="niederwald":return goal
 return {}
static func prepare(e,d):
 d.nieder_support={};d.nieder_threats={}
 if d.networks.is_empty():return
 var goal=objective(e)
 if goal.is_empty() or e.objective_owner(goal)!=int(e.state.side):return
 var anchor=e.objective_cell(goal);var pressure=0
 for j in d.threats:
  if e.headquarters(j) or e.distance(anchor,e.unit_cell(e.state.units[j]))>5:continue
  pressure+=1
  if e.distance(anchor,e.unit_cell(e.state.units[j]))<=3:d.nieder_threats[j]=true
 if pressure==0:return
 var local=0
 for n in d.origin_links:
  if Batteries.infantry(e,n) and e.distance(anchor,int(d.origin_links[n].pos))<=2:local+=1
 if local>=3:return
 # At most one spare support formation. Never strip another objective, an
 # established entrenchment, a rear guard or a battery escort.
 var chosen=-1;var best=10000
 for n in d.assignments:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Batteries.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or float(u.strength)<float(u.initial_strength)*0.5:continue
  if d.garrisons.has(n) or d.guards.has(n) or d.battery_screens.has(n) or u.get("entrenched",false) or not e.objective_at(start).is_empty():continue
  if not u.get("command_ok",true) or not u.get("supply_ok",true) or d.needs_withdrawal(e,n,start):continue
  var gap=e.distance(start,anchor)
  if gap>6:continue
  var assigned=d.goal(n)
  if assigned!=anchor and assigned>=0 and e.distance(start,assigned)<=2 and d.enemy_distance(e,start)<=int(e.weapon(n).range):continue
  if gap<best:best=gap;chosen=n
 if chosen<0:return
 var start=e.unit_cell(e.state.units[chosen]);var position=-1;var value=-INF;var lanes=Positions.battery_lanes(e)
 for cell in range(e.width*e.height):
  if e.distance(cell,anchor)<1 or e.distance(cell,anchor)>2 or e.unit_at(cell)>=0 and cell!=start:continue
  if e.cost(cell)<0 or float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)>0.65 or d.enemy_distance(e,cell)<=1:continue
  if absi(e.cell(cell).y-int(e.pack.rules.support.rear_rows[int(e.state.side)]))>absi(e.cell(anchor).y-int(e.pack.rules.support.rear_rows[int(e.state.side)])):continue
  var links=Support.strict_report(e,chosen,d.networks,cell)
  if not links.command_ok or not links.supply_ok or links.encircled or not Positions.retains_lanes(e,chosen,cell,lanes):continue
  var score=100.0-float(e.distance(start,cell))*12.0-float(e.distance(cell,anchor))*15.0+(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*60.0
  if cell==start:score+=25.0
  if score>value:value=score;position=cell
 if position>=0:d.nieder_support[chosen]=position;d.assignments[chosen]=position;d.reserves[chosen]=false

static func holding_supported(e,d,n: int,pos: int) -> bool:
 var goal=objective(e);var u=e.state.units[n]
 if goal.is_empty() or e.objective_owner(goal)!=int(e.state.side) or not Batteries.infantry(e,n):return false
 if e.distance(pos,e.objective_cell(goal))>2 or u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("encircled",false) or int(u.get("isolation_turns",0))>0:return false
 if float(e.pack.terrains[e.pack.map.tiles[pos]].fire_received)>0.65 or d.safe_exits(e,n,pos)<2:return false
 var enemy_power=0.0;var defender=0.0;var allies=0;var reference=-1
 for j in d.threats:
  if e.distance(pos,e.unit_cell(e.state.units[j]))<=3:enemy_power+=e.attack_power_against(j,n);reference=j
 for ally in d.origin_links:
  if Batteries.infantry(e,ally) and e.distance(pos,int(d.origin_links[ally].pos))<=2:
   defender+=d.holding_power(e,ally,reference,int(d.origin_links[ally].pos));allies+=1
 return allies>=2 and defender>=enemy_power*1.25

static func occupy(e,d) -> Dictionary:
 if d.networks.is_empty():return {}
 var goal=objective(e)
 if goal.is_empty() or e.objective_owner(goal)!=int(e.state.side):return {}
 var anchor=e.objective_cell(goal);var occupant=e.unit_at(anchor);var candidate=-1;var approach={}
 for n in d.garrisons:
  if int(d.garrisons[n])!=anchor or not e.can_act(n) or not Batteries.infantry(e,n):continue
  var u=e.state.units[n]
  if u.morale!="stable" or float(u.strength)<float(u.initial_strength)*0.5 or d.needs_withdrawal(e,n,e.unit_cell(u)):continue
  var reachable=e.reach(n)
  if not reachable.costs.has(anchor):continue
  var links=Support.strict_report(e,n,d.networks,anchor)
  if not links.command_ok or not links.supply_ok or links.encircled:continue
  var power=0.0
  for j in d.threats:
   if e.distance(anchor,e.unit_cell(e.state.units[j]))<=1:power+=e.attack_power_against(j,n)
  if power>d.holding_power(e,n,-1,anchor)*1.25:continue
  candidate=n;approach=reachable;break
 if candidate<0:return {}
 if occupant<0:return Sector.move_order(e,candidate,anchor,approach)
 # Relieve a mounted token only when paid infantry occupation is ready.
 if not e.cavalry(occupant) or not e.can_act(occupant) or int(e.state.units[occupant].side)!=int(e.state.side):return {}
 var reach=e.reach(occupant);var best={};var value=-INF
 for cell in reach.costs:
  if cell==anchor or e.unit_at(cell)>=0 or e.distance(cell,anchor)>2 or d.enemy_distance(e,cell)<=1 or not e.objective_at(cell).is_empty():continue
  if int(reach.costs[cell])+e.assault_cost(occupant)>int(e.state.units[occupant].ap):continue
  var links=Support.strict_report(e,occupant,d.networks,cell)
  if not links.command_ok or not links.supply_ok or links.encircled:continue
  var score=-float(reach.costs[cell])*10.0+float(d.enemy_distance(e,cell))*5.0
  if score>value:value=score;best=Sector.move_order(e,occupant,cell,reach)
 return best

static func support_order(e,d) -> Dictionary:
 var lanes=Positions.battery_lanes(e)
 for n in d.nieder_support:
  var u=e.state.units[n];var start=e.unit_cell(u);var goal=int(d.nieder_support[n])
  if not e.can_act(n) or start==goal or u.get("entrenched",false) or d.needs_withdrawal(e,n,start):continue
  var reach=e.reach(n)
  if not reach.costs.has(goal) or e.unit_at(goal)>=0 or int(reach.costs[goal])+int(e.weapon(n).ap)>int(u.ap):continue
  if not Positions.retains_lanes(e,n,goal,lanes):continue
  return Sector.move_order(e,n,goal,reach)
 return {}
