extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Wood=preload("res://war_engine/ai/french_woodland_v94.gd")
const Groups=preload("res://war_engine/ai/french_corridors_v88.gd")
const Logistics=preload("res://war_engine/ai/french_logistics_v80.gd")

static func reconnect_group(e,d) -> Dictionary:
 var affected={}
 for n in d.origin_links:
  if not Infantry.infantry(e,n) or e.state.units[n].morale=="routed" or d.origin_links[n].command_ok:continue
  var group=str(e.state.units[n].command_group);affected[group]=int(affected.get(group,0))+1
 for group in affected:
  if int(affected[group])<2:continue
  # The existing helper forecasts the actual command group after the paid HQ
  # move. Do not spend the regiments' last escape AP before reconnecting them.
  var order=Groups.headquarters(e,d)
  if not order.is_empty():order.v94_group_hq=true;return order
 return {}

static func blockers(e,d) -> Array:
 var result=[]
 for j in d.threats:
  if e.state.units[j].morale=="routed":continue
  for source in e.pack.rules.support.supply_sources[0]:
   var at=e.index(Vector2i(int(source[0]),int(source[1])))
   if e.distance(e.unit_cell(e.state.units[j]),at)<=1 and Support.link_blockers(e,0).has(at):result.append(j);break
 return result

static func clear_source(e,d,brain) -> Dictionary:
 var targets=blockers(e,d)
 if targets.is_empty():return {}
 # Preserve a favorable paid approach/assault that can reopen the entry now.
 # Restrict the existing planner to actual observed blockers of the source.
 var previous=d.supply_targets;d.supply_targets={}
 for j in targets:d.supply_targets[j]=float(previous.get(j,200.0))
 var counter=Logistics.counter(e,d,brain)
 d.supply_targets=previous
 if not counter.is_empty():counter.v94_corridor_counter=true;return counter
 var best={};var value=-INF
 for n in d.origin_links:
  if not e.can_act(n) or e.cavalry(n) or e.headquarters(n):continue
  for j in targets:
   if e.fire_status(n,j)!="ok":continue
   var score=Fire.expected_loss(e,n,j)*3.0+(200.0 if e.artillery(n) else 0.0)
   if score>value:value=score;best={"kind":"fire","unit":e.state.units[n].id,"target":e.state.units[j].id,"v94_corridor_fire":true}
 if not best.is_empty():return best
 for n in d.origin_links:
  if not Infantry.infantry(e,n) or not e.can_act(n) or not e.objective_at(e.unit_cell(e.state.units[n])).is_empty():continue
  for j in targets:
   if e.assault_status(n,j)!="ok":continue
   var forecast=brain.assault_forecast(e,n,j)
   if float(forecast.ratio)<float(forecast.minimum):continue
   var cost=float(forecast.response)+e.defence_power_against(j,n)*float(e.pack.rules.assault.loss_rate)
   if cost>float(e.state.units[n].strength)*0.25:continue
   return {"kind":"assault","unit":e.state.units[n].id,"target":e.state.units[j].id,"v94_corridor_counter":true}
 return {}

static func guard(e,d) -> Dictionary:
 var best={};var value=-INF
 for source in e.pack.rules.support.supply_sources[0]:
  var seed=e.index(Vector2i(int(source[0]),int(source[1])));var enemy=-1;var gap=100
  for j in d.threats:
   if e.artillery(j) or e.headquarters(j):continue
   var distance=e.distance(seed,e.unit_cell(e.state.units[j]))
   if distance<gap:gap=distance;enemy=j
  if enemy<0 or gap>6:continue
  var guarded={}
  for n in d.origin_links:
   if Infantry.infantry(e,n) and e.state.units[n].morale!="routed" and e.distance(seed,e.unit_cell(e.state.units[n])) in [1,2]:guarded[n]=true
  if guarded.size()>=2:continue
  for n in d.origin_links:
   var u=e.state.units[n];var start=e.unit_cell(u)
   if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or guarded.has(n) or e.distance(start,seed)>5:continue
   if not e.objective_at(start).is_empty() or d.garrisons.has(n) or d.battery_screens.has(n) or not Fire.targets(e,n).is_empty():continue
   var reach=e.reach(n);var options=[]
   for at in reach.costs:
    if at==start or e.unit_at(at)>=0 or not e.distance(at,seed) in [1,2] or d.enemy_distance(e,at)<=1:continue
    var linked=Support.strict_report(e,n,d.networks,at)
    if not linked.supply_ok or linked.encircled or u.get("command_ok",true) and not linked.command_ok:continue
    var frontage=e.distance(at,e.unit_cell(e.state.units[enemy]))
    var score=150.0-float(frontage)*15.0-float(reach.costs[at])*10.0+(1.0-float(e.pack.terrains[e.pack.map.tiles[at]].fire_received))*80.0
    if int(u.ap)-int(reach.costs[at])>=int(e.pack.rules.entrenchment.ap):score+=40.0
    options.append({"at":at,"score":score})
   options.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.at<b.at)
   for target in options.slice(0,3):
    var linked=Wood.fresh_links(e,n,int(target.at))
    if not linked.supply_ok or linked.encircled or u.get("command_ok",true) and not linked.command_ok:continue
    if float(target.score)>value:value=float(target.score);best=Sector.move_order(e,n,int(target.at),reach);best.v94_supply_guard=true
    break
 return best

static func permits(e,d,n: int,a: Dictionary) -> bool:
 if n<0 or a.kind!="move" or not e.strict_links():return true
 var u=e.state.units[n];var links=Wood.fresh_links(e,n,int(a.path[-1]))
 if not u.get("encircled",false) and links.encircled:return false
 if (u.get("command_ok",true) or u.get("supply_ok",true)) and not links.command_ok and not links.supply_ok:return false
 if e.cavalry(n) and a.get("v911_safe_withdrawal",false):
  var before=withdrawal_rank(e,d,n,e.unit_cell(u),d.origin_links[n])
  var after=withdrawal_rank(e,d,n,int(a.path[-1]),links)
  for k in range(before.size()):
   if absf(float(after[k])-float(before[k]))>0.001:return float(after[k])>float(before[k])
  return false
 return true

# A fallback must improve the same ordered criteria on an unchanged board.
# Otherwise two equally safe road hexes can consume the whole activation by
# alternation. Charges and ordinary offensive moves do not use this filter.
static func withdrawal_rank(e,d,n: int,at: int,links: Dictionary) -> Array:
 var unit=e.state.units[n];var old=unit.cell.duplicate();var occupancy=e.planning_occupants.duplicate();var cell=e.cell(at)
 e.set_planning_cell(n,[cell.x,cell.y]);var incoming=0.0
 for j in d.threats:
  if e.cavalry(j) or e.headquarters(j) or e.state.units[j].morale=="routed":continue
  if e.distance(e.unit_cell(e.state.units[j]),at)>int(e.weapon(j).range):continue
  if e.line_status(e.unit_cell(e.state.units[j]),at)=="ok":incoming+=Fire.expected_loss(e,j,n)
 e.set_planning_cell(n,old);e.planning_occupants=occupancy
 var risk=Wood.Global.report(e,d,n,at);var rear=int(e.pack.rules.support.rear_rows[0])
 return [int(links.supply_ok),int(links.command_ok),int(not links.encircled),-incoming,-absi(cell.y-rear),risk.projected,risk.exits]
