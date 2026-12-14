extends RefCounted
const Positions=preload("res://war_engine/ai/french_positions_v84.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Support=preload("res://war_engine/core/support.gd")

static func goal(e,d) -> int:
 var point=Positions.woerth(e,d)
 return -1 if point.is_empty() else e.objective_cell(point)

static func occupy(e,d) -> Dictionary:
 var at=goal(e,d)
 if at<0 or e.unit_at(at)>=0:return {}
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale=="routed" or e.distance(start,at)>4:continue
  if not e.objective_at(start).is_empty() or d.supply_guards.has(n) or d.guards.has(n):continue
  if d.battery_screens.has(n) and e.distance(at,int(d.battery_screens[n]))>1:continue
  if not Positions.Rifle.keeps_support(e,d,n,at):continue
  var reach=e.reach(n)
  if not reach.costs.has(at):continue
  var old=u.cell.duplicate();var dug=bool(u.get("entrenched",false));var c=e.cell(at)
  e.set_planning_cell(n,[c.x,c.y]);u.entrenched=false
  var links=Support.strict_report(e,n,Support.strict_networks(e,int(e.state.side)))
  e.set_planning_cell(n,old);u.entrenched=dug
  if not links.command_ok or not links.supply_ok or links.encircled:continue
  var score=float(u.strength)-float(u.casualties)*0.2-float(reach.costs[at])*30.0
  if u.morale!="stable":score-=500.0
  if int(u.ap)-int(reach.costs[at])>=int(e.weapon(n).ap):score+=100.0
  if score>value:value=score;best=Sector.move_order(e,n,at,reach)
 return best

static func escape_required(e,d,n: int) -> bool:
 var u=e.state.units[n];var at=e.unit_cell(u)
 if u.morale=="routed" or u.get("encircled",false) or not u.get("command_ok",true) and not u.get("supply_ok",true):return true
 if d.corridor_alerts.has(n) and (d.safe_exits(e,n,at)<=1 or Positions.Prepared.projected_exits(e,d,n,at)<=1):return true
 return d.incoming(e,n)>=float(u.strength)

static func may_leave(e,d,action: Dictionary) -> bool:
 if action.kind!="move":return true
 var at=goal(e,d);var n=e.unit_index(str(action.unit))
 if at<0 or n<0 or e.unit_cell(e.state.units[n])!=at or not Infantry.infantry(e,n) or int(action.path[-1])==at:return true
 if escape_required(e,d,n):return true
 var strength=int(e.state.units[n].strength)
 e.state.units[n].strength=0;e.planning_occupants.erase(at)
 var replacement=occupy(e,d)
 e.state.units[n].strength=strength;e.planning_occupants[at]=n
 if replacement.is_empty() or int(action.path[-1]) in replacement.path:return false
 # The very next decision runs occupy() before any optional volley, so the
 # replacement's AP cannot be consumed by unrelated support work.
 return true
