extends RefCounted
# Preserve V85's real, paid Wœrth relief. A reserve may occupy the only good
# exit of the tired garrison. Clear that square with a single bounded step,
# then recompute the native relief and occupation after every action/load.
const Positions=preload("res://war_engine/ai/french_positions_v84.gd")
const Woerth=preload("res://war_engine/ai/french_woerth_v85.gd")
const Support=preload("res://war_engine/core/support.gd")

static func linked(e,n: int) -> bool:
 var r=Support.strict_report(e,n,Support.strict_networks(e,0))
 return r.command_ok and r.supply_ok and not r.encircled

static func pair_safe(e,d,old: int,fresh: int,exit: int,goal: int) -> bool:
 var a=e.state.units[old];var b=e.state.units[fresh];var old_cell=a.cell.duplicate();var fresh_cell=b.cell.duplicate();var dug_a=bool(a.entrenched);var dug_b=bool(b.entrenched);var occupancy=e.planning_occupants.duplicate()
 var c=e.cell(exit);e.set_planning_cell(old,[c.x,c.y]);a.entrenched=false
 c=e.cell(goal);e.set_planning_cell(fresh,[c.x,c.y]);b.entrenched=false
 var zones=d.assault_zones;d.assault_zones={}
 var safe=linked(e,old) and linked(e,fresh) and not Positions.Prepared.assault_danger(e,d,exit)
 d.assault_zones=zones
 e.set_planning_cell(old,old_cell);e.set_planning_cell(fresh,fresh_cell);a.entrenched=dug_a;b.entrenched=dug_b;e.planning_occupants=occupancy
 return safe

static func retirement(e,d,old: int,fresh: int,goal: int,replacement: Dictionary) -> Dictionary:
 var reach=e.reach(old);var best={};var value=-INF
 for at in reach.costs:
  if at==goal or e.unit_at(at)>=0 or at in replacement.path or not e.objective_at(at).is_empty() or e.distance(at,goal)>2:continue
  if d.enemy_distance(e,at)<=1 or not pair_safe(e,d,old,fresh,at,goal):continue
  # Native V85 relief may use cultures when no forest exit exists. Prefer
  # cover, but do not confuse "not a forest" with "not a legal safe exit".
  var score=(1.0-float(e.pack.terrains[e.pack.map.tiles[at]].fire_received))*100.0-float(reach.costs[at])*10.0+float(mini(6,d.enemy_distance(e,at)))*20.0
  if score>value:value=score;best=Positions.Sector.move_order(e,old,at,reach)
 if not best.is_empty():best.v93_coordinated_relief=true
 return best

static func choose(e,d) -> Dictionary:
 var goal=Woerth.goal(e,d)
 if goal<0:return {}
 var old=e.unit_at(goal)
 if old<0 or int(e.state.units[old].side)!=0 or not Positions.Infantry.infantry(e,old) or not e.can_act(old) or e.state.units[old].morale=="routed" or not Positions.Relief.exhausted(e,old):return {}
 var replacement=Positions.replacement(e,d,goal,old)
 if replacement.is_empty():return {}
 var fresh=e.unit_index(replacement.unit);var relief=retirement(e,d,old,fresh,goal,replacement)
 if not relief.is_empty():return relief
 # Only clear a reserve's actual square that the garrison could use.
 # Do not replace native tactical planning with an arbitrary forward march.
 var unit=e.state.units[fresh];var home=e.unit_cell(unit)
 if e.distance(home,goal)>2 or d.enemy_distance(e,home)<=1 or not e.objective_at(home).is_empty():return {}
 var old_cell=unit.cell.duplicate();var ap=int(unit.ap);var done=bool(unit.done);var dug=bool(unit.entrenched);var occupancy=e.planning_occupants.duplicate();var options=[]
 for at in e.neighbours(home):
  var cost=e.step_cost(fresh,home,at)
  if cost<0 or cost>=ap or e.unit_at(at)>=0 or d.enemy_distance(e,at)<=1 or e.distance(at,goal)>e.distance(home,goal):continue
  var c=e.cell(at);e.set_planning_cell(fresh,[c.x,c.y]);unit.ap=ap-cost;unit.done=false;unit.entrenched=false
  var safe=linked(e,fresh) and linked(e,old)
  var next=Positions.replacement(e,d,goal,old) if safe else {}
  var exit=retirement(e,d,old,fresh,goal,next) if not next.is_empty() and next.unit==unit.id else {}
  safe=not exit.is_empty() and not int(exit.path[-1]) in next.path
  if safe:safe=pair_safe(e,d,old,fresh,int(exit.path[-1]),goal)
  e.set_planning_cell(fresh,old_cell);unit.ap=ap;unit.done=done;unit.entrenched=dug;e.planning_occupants=occupancy.duplicate()
  if safe:options.append({"at":at,"cost":cost,"distance":e.distance(at,goal)})
 options.sort_custom(func(a,b):return a.cost<b.cost if a.cost!=b.cost else a.distance<b.distance if a.distance!=b.distance else a.at<b.at)
 if options.is_empty():return {}
 return {"kind":"move","unit":unit.id,"path":[home,int(options[0].at)],"v93_relief_stage":true}
