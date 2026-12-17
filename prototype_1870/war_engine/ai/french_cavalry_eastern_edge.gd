extends RefCounted
# Optional French Hard reserve on the PUBLIC Albrechtshäuser/Niederwald edge.
# No unit is moved at setup and no hidden enemy group or position is read.
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Escort=preload("res://war_engine/ai/french_rifle_positions.gd")
const Lanes=preload("res://war_engine/ai/french_positions.gd")
const Charges=preload("res://war_engine/ai/french_tactics_v86.gd")

static func posts(e,d) -> Dictionary:
 var wood=-1;var village=-1
 for point in d.goals:
  if str(point.id)=="niederwald" and e.objective_owner(point)==int(e.state.side):wood=e.objective_cell(point)
 if wood<0:return {}
 for label in e.pack.map.get("labels",[]):
  if str(label.get("text","")).to_lower().replace("ä","a")=="albrechtshauser":village=e.index(Vector2i(int(label.cell[0]),int(label.cell[1])))
 if village<0:return {}
 var cells=[];var span=e.distance(wood,village)
 for at in range(e.width*e.height):
  if e.pack.map.tiles[at] not in ["plain","cultivated"] or not e.objective_at(at).is_empty():continue
  if e.cell(at).x<=e.cell(wood).x or e.cell(at).x>e.cell(village).x:continue
  if e.cell(at).y<mini(e.cell(wood).y,e.cell(village).y):continue
  if e.distance(at,wood)+e.distance(at,village)>span+2:continue
  for near in e.neighbours(at):
   if e.pack.map.tiles[near]=="forest" and e.distance(near,wood)<=3 and e.distance(near,village)<span:cells.append(at);break
 return {} if cells.is_empty() else {"wood":wood,"village":village,"posts":cells}

static func context(e,d) -> Dictionary:
 if d.has_meta("eastern_cavalry"):return d.get_meta("eastern_cavalry")
 var result=posts(e,d)
 if result.is_empty():d.set_meta("eastern_cavalry",result);return result
 var ranked=[]
 for n in d.origin_links:
  var u=e.state.units[n];var at=e.unit_cell(u)
  if not e.cavalry(n) or u.morale!="stable" or not u.get("command_ok",true) or not u.get("supply_ok",true) or not e.objective_at(at).is_empty():continue
  if float(u.strength)<float(u.initial_strength)*(1.0-float(e.pack.rules.morale.major_losses)) or d.needs_withdrawal(e,n,at):continue
  var gap=e.width+e.height
  for post in result.posts:gap=mini(gap,e.distance(at,post))
  ranked.append({"n":n,"gap":gap})
 # Distance to the fixed edge, never to each enemy battery. Reaching a post
 # improves this rank; spent AP do not recruit a third optional reserve.
 ranked.sort_custom(func(a,b):return int(a.gap)<int(b.gap) if int(a.gap)!=int(b.gap) else str(e.state.units[a.n].id)<str(e.state.units[b.n].id))
 result.reserves=[];result.original_done={}
 for entry in ranked.slice(0,2):result.reserves.append(int(entry.n));result.original_done[int(entry.n)]=bool(e.state.units[int(entry.n)].done)
 d.set_meta("eastern_cavalry",result);return result

static func safe_post(e,d,n: int,at: int) -> bool:
 var occupant=e.unit_at(at)
 if occupant>=0 and occupant!=n or d.enemy_distance(e,at)<=2:return false
 if not Escort.keeps_support(e,d,n,at):return false
 var old=e.state.units[n].cell.duplicate();var cell=e.cell(at);e.set_planning_cell(n,[cell.x,cell.y])
 var net=Support.strict_networks(e,int(e.state.side));var links=Support.strict_report(e,n,net);var exits=0
 for next in e.neighbours(at):
  var other=e.unit_at(next)
  if net.escape.has(next) and (other<0 or int(e.state.units[other].side)==int(e.state.side)) and e.step_cost(n,at,next)>=0:exits+=1
 var safe=links.command_ok and links.supply_ok and not links.encircled and exits>=2
 if safe:safe=Fire.incoming_fire(e,n)<=float(e.state.units[n].strength)*0.25
 e.set_planning_cell(n,old)
 return safe

static func holding(e,d,n: int,plan: Dictionary) -> bool:
 return not plan.is_empty() and n in plan.reserves and e.unit_cell(e.state.units[n]) in plan.posts and safe_post(e,d,n,e.unit_cell(e.state.units[n]))

static func stage(e,d,plan: Dictionary) -> Dictionary:
 if plan.is_empty():return {}
 var best={};var value=-INF;var lanes=Lanes.battery_lanes(e)
 for n in plan.reserves:
  if not e.can_act(n) or holding(e,d,n,plan):continue
  var reach=e.reach(n)
  for at in plan.posts:
   if not reach.costs.has(at) or e.unit_at(at)>=0 or not safe_post(e,d,n,at) or not Lanes.retains_lanes(e,n,at,lanes):continue
   var score=-float(reach.costs[at])*10.0-float(e.distance(at,int(plan.village)))*5.0
   if score>value:value=score;best=Sector.move_order(e,n,at,reach);best.eastern_cavalry_post=true
  if not best.is_empty():continue
  # A cavalry regiment west of the wood may need several turns. Return
  # only an affordable, safe prefix of its native route to the actual edge.
  var full=e.reach(n,true)
  for goal in plan.posts:
   if e.unit_at(goal)>=0 or not full.costs.has(goal):continue
   var path=Sector.move_order(e,n,goal,full).path;var stop=-1
   for k in range(1,path.size()):
    var at=int(path[k])
    if not reach.costs.has(at):break
    if e.unit_at(at)<0 and safe_post(e,d,n,at) and Lanes.retains_lanes(e,n,at,lanes):stop=k
   if stop<1:continue
   var score=-float(full.costs[goal])*10.0-float(e.distance(goal,int(plan.village)))*5.0
   if score>value:value=score;best=Sector.move_order(e,n,int(path[stop]),reach);best.eastern_cavalry_post=true;best.eastern_cavalry_approach=true
 return best

static func activate(e,d,brain,plan: Dictionary,interception: bool) -> Dictionary:
 var saved={}
 for n in plan.reserves:saved[n]=e.state.units[n].done;e.state.units[n].done=plan.original_done[n]
 var action=intercept(e,d,brain,plan) if interception else stage(e,d,plan)
 for n in saved:e.state.units[n].done=saved[n]
 return action

static func other_charges(e,d,brain,plan: Dictionary) -> Dictionary:
 var saved={}
 for n in plan.reserves:saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=Charges.cavalry(e,d,brain)
 for n in saved:e.state.units[n].done=saved[n]
 return action

static func intercept(e,d,brain,plan: Dictionary) -> Dictionary:
 if plan.is_empty():return {}
 var targets=[];var named=[]
 for j in d.threats:
  var u=e.state.units[j]
  # A level-one report deliberately hides deployment. It is not evidence
  # that an unidentified gun is limbered, nor of its corps affiliation.
  if not e.artillery(j) or u.deployed or str(u.name_key).begins_with("fog_"):continue
  var at=e.unit_cell(u)
  if e.cell(at).x<=e.cell(int(plan.wood)).x or e.distance(at,int(plan.village))>int(e.weapon(j).range):continue
  targets.append(j)
  if str(u.name_key).contains("Schachtmeyer"):named.append(j)
 if targets.is_empty():return {}
 var saved={};var threats=d.threats
 for n in d.origin_links:
  if e.cavalry(n) and n not in plan.reserves:saved[n]=e.state.units[n].done;e.state.units[n].done=true
 d.threats=named if not named.is_empty() else targets
 var action=Charges.cavalry(e,d,brain)
 if action.is_empty() and not named.is_empty():d.threats=targets;action=Charges.cavalry(e,d,brain)
 d.threats=threats
 for n in saved:e.state.units[n].done=saved[n]
 if not action.is_empty():action.eastern_cavalry_interception=true
 return action
