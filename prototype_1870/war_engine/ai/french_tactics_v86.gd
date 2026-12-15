extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Reserves=preload("res://war_engine/ai/french_reserves_v83.gd")
const Positions=preload("res://war_engine/ai/french_rifle_positions.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Counter=preload("res://war_engine/ai/french_counterattacks.gd")

static func local_counter(e,d,brain) -> Dictionary:
 var threats=d.threats;var local=[]
 for j in threats:
  var u=e.state.units[j]
  if u.morale=="stable" and float(u.strength)>float(u.initial_strength)*0.5:continue
  for point in d.goals:
   if e.distance(e.unit_cell(u),e.objective_cell(point))<=2:local.append(j);break
 if local.is_empty():return {}
 d.threats=local
 var action=Counter.choose(e,d,brain)
 d.threats=threats
 return action

static func major_support(e,d) -> Dictionary:
 var goals=d.goals;var major=[]
 for point in goals:
  if int(point.points)>=3 and e.objective_owner(point)==int(e.state.side):major.append(point)
 if major.is_empty():return {}
 # Existing reserve safety gates keep escorts, other objectives, firing lines
 # and the full paid volley budget. Focus it before the centre is cut.
 d.goals=major
 var action=Reserves.support(e,d)
 d.goals=goals
 return action

static func earthworks(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var at=e.unit_cell(u)
  if not Infantry.infantry(e,n) or e.entrench_status(n)!="ok" or e.pack.map.tiles[at] not in ["forest","village"]:continue
  if d.needs_withdrawal(e,n,at) or not u.get("command_ok",true) or not u.get("supply_ok",true):continue
  if d.battery_screens.has(n) and int(d.battery_screens[n])!=at:continue
  var targets=Fire.targets(e,n)
  # Digging never consumes the only remaining payable shot. Both paid
  # actions may fit this activation; the next decision rechecks the target.
  if not targets.is_empty() and int(u.ap)<int(e.pack.rules.entrenchment.ap)+int(e.weapon(n).ap):continue
  if e.formation(n)=="column" and not targets.is_empty():continue
  var point=e.objective_at(at)
  if point.is_empty() and d.enemy_distance(e,at)>int(e.weapon(n).range)+2:continue
  var score=(float(point.points)*30.0 if not point.is_empty() else 0.0)+float(u.strength)*0.01
  if not targets.is_empty():score+=20.0
  if score>value:value=score;best={"kind":"entrench","unit":u.id}
 return best

static func charge_forecast(e,d,brain,n: int,j: int) -> Dictionary:
 var denied={"allowed":false}
 if not e.cavalry(n) or not e.artillery(j) or e.assault_status(n,j)!="ok":return denied
 var u=e.state.units[n]
 if not u.get("command_ok",true) or not u.get("supply_ok",true):return denied
 var forecast=brain.assault_forecast(e,n,j)
 var losses=float(forecast.response)+e.defence_power_against(j,n)*float(e.pack.rules.assault.loss_rate)
 if float(forecast.ratio)<float(forecast.minimum) or losses>float(u.strength)*0.25:return denied
 # Check the landing hex after the forecast capture, not merely the approach.
 # No enemy is removed from the actual game or the original observation.
 var old=u.cell.duplicate();var occupancy=e.planning_occupants.duplicate();var strength=int(e.state.units[j].strength);var target=e.unit_cell(e.state.units[j])
 e.state.units[j].strength=0;e.planning_occupants.erase(target)
 var c=e.cell(target);e.set_planning_cell(n,[c.x,c.y])
 var net=Support.strict_networks(e,int(e.state.side));var links=Support.strict_report(e,n,net)
 # The old defence cache still treats this battery as an enemy blocker.
 # Count exits from the newly projected native network after its capture.
 var exits=0
 for next in e.neighbours(target):
  if net.escape.has(next) and e.unit_at(next)<0 and e.step_cost(n,target,next)>=0:exits+=1
 e.set_planning_cell(n,old);e.state.units[j].strength=strength;e.planning_occupants=occupancy
 if not links.command_ok or not links.supply_ok or links.encircled or exits<2:return denied
 return {"allowed":true,"ratio":forecast.ratio,"losses":losses}

static func cavalry(e,d,brain) -> Dictionary:
 var targets=[]
 for j in d.threats:
  if e.artillery(j):targets.append(j)
 if targets.is_empty():return {}
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.cavalry(n) or not e.can_act(n) or u.morale!="stable" or int(u.ap)<e.assault_cost(n) or not e.objective_at(start).is_empty():continue
  var near=false
  for j in targets:
   if e.distance(start,e.unit_cell(e.state.units[j]))<=9:near=true;break
  if not near:continue
  var reach=e.reach(n);var ap=int(u.ap);var old=u.cell.duplicate()
  for j in targets:
   var target=e.unit_cell(e.state.units[j])
   if e.distance(start,target)>9:continue
   for at in e.neighbours(target):
    if not reach.costs.has(at) or int(reach.costs[at])+e.assault_cost(n)>ap or e.unit_at(at)>=0 and at!=start:continue
    var order=Sector.move_order(e,n,at,reach);var c=e.cell(at)
    e.set_planning_cell(n,[c.x,c.y]);u.ap=ap-int(reach.costs[at])
    var links=Support.strict_report(e,n,Support.strict_networks(e,int(e.state.side)))
    var forecast=charge_forecast(e,d,brain,n,j) if links.command_ok and links.supply_ok and not links.encircled else {"allowed":false}
    e.set_planning_cell(n,old);u.ap=ap
    if not forecast.allowed:continue
    var score=minf(4.0,float(forecast.ratio))*30.0-float(forecast.losses)-float(reach.costs[at])*8.0
    if at==start:score+=40.0
    if score>value:
     value=score;best={"kind":"assault","unit":u.id,"target":e.state.units[j].id} if at==start else order
     if at!=start:best.v86_charge_target=str(e.state.units[j].id)
 return best

static func rifle_lane(e,d) -> Dictionary:
 var reserves=d.reserves;var saved={};var action={}
 d.reserves={}
 # Release only silent reserves. Existing strongpoints/screens remain fixed;
 # additionally preserve the indispensable real escort of a gun or HQ.
 for attempt in range(3):
  action=Fire.infantry_lane(e,d)
  if action.is_empty():break
  var n=e.unit_index(action.unit);var destination=int(action.path[-1])
  if not d.supply_guards.has(n) and Positions.keeps_support(e,d,n,destination):break
  saved[n]=e.state.units[n].done;e.state.units[n].done=true;action={}
 for n in saved:e.state.units[n].done=saved[n]
 d.reserves=reserves
 return action
