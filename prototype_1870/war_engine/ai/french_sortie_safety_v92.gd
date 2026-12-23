extends RefCounted
# French Hard only. Forecasts use the observation, native reach, terrain and
# retreat networks. They never change movement, combat, ZOC or save rules.
const Links=preload("res://war_engine/core/support.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")

static func local(e,n: int,at: int=-1) -> bool:
 if n<0 or int(e.state.units[n].side)!=0 or e.artillery(n) or e.headquarters(n):return false
 if e.cavalry(n):return true
 if at<0:at=e.unit_cell(e.state.units[n])
 if e.pack.map.tiles[e.unit_cell(e.state.units[n])] in ["forest","village"]:return true
 for goal in e.objective_definitions():
  if str(goal.id)=="niederwald":return e.distance(at,e.objective_cell(goal))<=5
 return false

static func report(e,n: int) -> Dictionary:
 var at=e.unit_cell(e.state.units[n]);var net=Links.strict_networks(e,0);var link=Links.strict_report(e,n,net)
 var escape=e.retreat_escape(n);var exits=0
 for next in e.neighbours(at):
  if escape.has(next) and e.unit_at(next)<0 and e.step_cost(n,at,next)>=0:exits+=1
 return {"exits":exits,"command":link.command_ok,"supply":link.supply_ok,"enclosed":link.encircled}

static func viable(r: Dictionary) -> bool:
 return r.exits>=2 and r.command and r.supply and not r.enclosed

static func position_safe(e,n: int,lookahead: bool=true) -> bool:
 if not viable(report(e,n)):return false
 if not lookahead:return true
 var at=e.unit_cell(e.state.units[n]);var rear=int(e.pack.rules.support.rear_rows[0]);var threats=[];var opposition=0
 for j in range(e.state.units.size()):
  var u=e.state.units[j]
  if int(u.side)==0 or not e.alive(j) or u.morale=="routed" or e.distance(at,e.unit_cell(u))>5:continue
  opposition+=1
  if not e.artillery(j) and not e.headquarters(j):threats.append(j)
 # A single frontal unit is not a pincer and must not freeze useful attacks.
 if opposition<2:return true
 for j in threats:
  var foe=e.state.units[j];var old=foe.cell.duplicate();var ap=int(foe.ap);var done=bool(foe.done);var side=e.state.side
  foe.ap=e.action_budget(foe);foe.done=false;e.state.side=int(foe.side)
  var reach=e.reach(j)
  foe.ap=ap;foe.done=done;e.state.side=side
  for cell in reach.costs:
   if e.unit_at(cell)>=0 or e.distance(cell,at)>2 or absi(e.cell(cell).y-rear)>absi(e.cell(at).y-rear):continue
   var c=e.cell(cell);e.set_planning_cell(j,[c.x,c.y]);var safe=viable(report(e,n));e.set_planning_cell(j,old)
   if not safe:return false
 return true

static func permits(e,n: int,action: Dictionary,pending: Dictionary={}) -> bool:
 if action.kind not in ["move","assault"]:return true
 var destination=int(action.path[-1]) if action.kind=="move" else e.unit_cell(e.state.units[n])
 if not local(e,n) and not local(e,n,destination):return true
 var before=report(e,n);var old=e.state.units[n].cell.duplicate();var occupancy=e.planning_occupants.duplicate();var dug=bool(e.state.units[n].get("entrenched",false))
 var c=e.cell(destination);e.set_planning_cell(n,[c.x,c.y]);e.state.units[n].entrenched=false
 var remaining=int(e.state.units[n].ap)-(e.path_cost(action.path,n) if action.kind=="move" else 0)
 var safe=position_safe(e,n);var target=-1
 if action.kind=="assault":target=e.unit_index(action.target)
 elif str(pending.get("unit",""))==str(action.unit) and pending.has("target"):target=e.unit_index(str(pending.target))
 if target>=0:remaining-=e.assault_cost(n)
 if safe and e.cavalry(n) and not fire_safe(e,n):safe=not extraction(e,n,remaining).is_empty()
 var unit=e.state.units[n];var known_cut=not unit.get("command_ok",true) or not unit.get("supply_ok",true) or unit.get("encircled",false)
 if action.kind=="move" and target<0 and (not viable(before) or known_cut):
  var after=report(e,n)
  var rear=int(e.pack.rules.support.rear_rows[0]);var backwards=absi(int(old[1])-rear)-absi(e.cell(destination).y-rear)
  if not after.enclosed and (after.command or after.supply) and (after.exits>before.exits or after.exits>=2 and backwards>0):safe=true
 # Failure leaves the attacker here and the target alive. Success can leave
 # a surviving battery nearby: use its existing native retreat, not deletion.
 if safe and target>=0:
  var victim=e.state.units[target];var victim_old=victim.cell.duplicate();var strength=int(victim.strength);var deployed=bool(victim.deployed);var landing=e.unit_cell(victim)
  var route=e.retreat_route(target)
  if not route.is_empty():
   var cell=e.cell(int(route[-1]));e.set_planning_cell(target,[cell.x,cell.y]);victim.deployed=false
  else:
   victim.strength=0;e.planning_occupants.erase(landing)
  c=e.cell(landing);e.set_planning_cell(n,[c.x,c.y]);safe=position_safe(e,n)
  if safe and e.cavalry(n) and not fire_safe(e,n):safe=not extraction(e,n,remaining).is_empty()
  e.set_planning_cell(n,[e.cell(destination).x,e.cell(destination).y]);victim.strength=strength;victim.deployed=deployed;e.set_planning_cell(target,victim_old)
 e.set_planning_cell(n,old);e.state.units[n].entrenched=dug;e.planning_occupants=occupancy
 return safe

static func emergency_escape(e,d,n: int,action: Dictionary,pending: Dictionary={}) -> bool:
 if action.kind!="move" or pending.has("target") and str(pending.get("unit",""))==str(action.unit):return false
 var start=e.unit_cell(e.state.units[n]);var at=int(action.path[-1])
 # Preserve the existing V85 emergency planner's improving second line.
 # An offensive departure from a healthy post never gets this exemption.
 if not d.needs_withdrawal(e,n,start) or d.encirclement_risk(e,n,at)>=d.encirclement_risk(e,n,start):return false
 var old=e.state.units[n].cell.duplicate();var c=e.cell(at);e.set_planning_cell(n,[c.x,c.y]);var r=report(e,n);e.set_planning_cell(n,old)
 return r.supply and not r.enclosed and (not d.origin_links[n].command_ok or r.command)

static func fallback(e,n: int) -> Dictionary:
 if not e.can_act(n):return {}
 var old=e.state.units[n].cell.duplicate();var start=e.unit_cell(e.state.units[n]);var reach=e.reach(n);var ranked=[]
 for at in reach.costs:
  if at==start or e.unit_at(at)>=0:continue
  var covered=e.pack.map.tiles[at] in ["forest","village"]
  if not covered:
   var screened=false
   for next in e.neighbours(at):
    if e.pack.map.tiles[next]=="forest":screened=true;break
   for ally in range(e.state.units.size()):
    if ally!=n and e.alive(ally) and int(e.state.units[ally].side)==0 and not e.artillery(ally) and not e.headquarters(ally) and e.distance(at,e.unit_cell(e.state.units[ally]))<=2:screened=true;break
   if not screened:continue
  var c=e.cell(at);var rear=int(e.pack.rules.support.rear_rows[0])
  if absi(c.y-rear)>absi(e.cell(start).y-rear):continue
  e.set_planning_cell(n,[c.x,c.y]);var r=report(e,n);e.set_planning_cell(n,old)
  if not viable(r):continue
  var score=float(r.exits)*10.0-float(reach.costs[at])*8.0+(25.0 if covered else 0.0)
  ranked.append({"at":at,"score":score,"order":ranked.size()})
 # Same maximum score/tie order as exhaustive selection, but an expensive
 # enemy-move forecast is unnecessary for candidates below the first safe one.
 ranked.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.order<b.order)
 for choice in ranked:
  var at=int(choice.at);var c=e.cell(at);e.set_planning_cell(n,[c.x,c.y]);var safe=position_safe(e,n);e.set_planning_cell(n,old)
  if safe:
   var action=Sector.move_order(e,n,at,reach);action.v911_safe_withdrawal=true;return action
 return {}

# A forecast of the next native firing budget, from observed units only.
# No live unit, weapon variance, ammunition or PA is changed.
static func incoming(e,n: int) -> float:
 var at=e.unit_cell(e.state.units[n]);var total=0.0
 for j in range(e.state.units.size()):
  var foe=e.state.units[j]
  if int(foe.side)==int(e.state.side) or not e.alive(j) or foe.morale=="routed" or not e.weapon(j).get("can_fire",true):continue
  if e.distance(e.unit_cell(foe),at)>int(e.weapon(j).range) or e.line_status(e.unit_cell(foe),at)!="ok":continue
  var budget=e.action_budget(foe);var deployed=bool(foe.deployed);var formation=foe.formation
  if e.artillery(j) and not deployed:budget-=int(e.weapon(j).deployment_ap)
  if e.formation(j)=="column":budget-=int(e.pack.rules.formations.change_ap);foe.formation="line"
  var volleys=maxi(0,int(budget/maxi(1,int(e.weapon(j).ap))))
  total+=Fire.expected_loss(e,j,n)*volleys;foe.formation=formation
 return total

static func fire_safe(e,n: int) -> bool:
 return incoming(e,n)<=float(e.state.units[n].strength)*float(e.pack.rules.morale.major_losses)

static func extraction(e,n: int,budget: int) -> Dictionary:
 var u=e.state.units[n];var ap=int(u.ap);var done=bool(u.done);var old=u.cell.duplicate();var start=e.unit_cell(u)
 if budget<=0:return {}
 u.ap=budget;u.done=false;var reach=e.reach(n);var best={};var value=-INF
 for at in reach.costs:
  if at==start or e.unit_at(at)>=0:continue
  var c=e.cell(at);e.set_planning_cell(n,[c.x,c.y])
  var safe=viable(report(e,n)) and fire_safe(e,n)
  e.set_planning_cell(n,old)
  if not safe:continue
  var score=-float(reach.costs[at])*8.0
  if e.pack.map.tiles[at] in ["forest","village"]:score+=30.0
  if score>value:value=score;best=Sector.move_order(e,n,at,reach);best.v92_cavalry_extract=true
 u.ap=ap;u.done=done;return best

static func extract_order(e) -> Dictionary:
 for n in range(e.state.units.size()):
  var u=e.state.units[n]
  if int(u.side)!=0 or not e.cavalry(n) or not e.can_act(n) or not u.get("attacked",false) or fire_safe(e,n):continue
  var order=extraction(e,n,int(u.ap))
  if not order.is_empty():return order
 return {}
