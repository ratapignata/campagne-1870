extends RefCounted
# French Hard planning preferences only: native AP, LOS, fire, reaction,
# retreat and logistics remain authoritative. Input is a fog-filtered copy.
const Support=preload("res://war_engine/core/support.gd")
const Prepared=preload("res://war_engine/ai/french_prepared_defence.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Safety=preload("res://war_engine/ai/french_battery_safety.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Relief=preload("res://war_engine/ai/french_garrison_relief.gd")

# Detect a visible rear penetration before the first actual liaison breaks.
# Leave occupied objectives to their own relief/holding rules.
static func prepare(e,d):
 var rear=int(e.pack.rules.support.rear_rows[int(e.state.side)])
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Infantry.infantry(e,n) or u.morale=="routed" or not e.objective_at(start).is_empty():continue
  var foes=0;var behind=0
  for j in d.threats:
   if e.artillery(j) or e.headquarters(j):continue
   var pos=e.unit_cell(e.state.units[j])
   if e.distance(start,pos)<=4:
    foes+=1
    if absi(e.cell(pos).y-rear)<absi(e.cell(start).y-rear):behind+=1
  if foes>=2 and behind>0 and Prepared.projected_exits(e,d,n,start)<=1:d.corridor_alerts[n]=true
 d.risks.clear()

static func escort_distance(e,d,n: int,pos: int) -> int:
 var nearest=100
 for ally in d.origin_links:
  var u=e.state.units[ally]
  if ally!=n and Infantry.infantry(e,ally) and u.morale!="routed" and float(u.strength)>=500.0:
   nearest=mini(nearest,e.distance(pos,int(d.origin_links[ally].pos)))
 return nearest

static func hq_value(e,d,n: int,pos: int) -> float:
 var escort=escort_distance(e,d,n,pos)
 if escort>3:return -INF
 var rear=int(e.pack.rules.support.rear_rows[int(e.state.side)])
 var edge=absi(e.cell(pos).y-rear)<=1
 var exits=d.safe_exits(e,n,pos)
 var value=float(mini(6,d.enemy_distance(e,pos)))*30.0-float(escort)*25.0+float(mini(3,exits))*25.0
 value-=180.0 if edge else 0.0
 value+=(1.0-float(e.pack.terrains[e.pack.map.tiles[pos]].fire_received))*35.0
 return value

# Anticipate contact while a lateral, supplied route still exists. Do not
# reward movement toward the rear edge; stay near the actual command group.
static func headquarters(e,d,immediate_only: bool=false) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.headquarters(n) or not e.can_act(n) or u.morale=="routed" or d.enemy_distance(e,start)>6:continue
  var danger=Prepared.assault_danger(e,d,start)
  if immediate_only and not danger:continue
  var nearby=d.enemy_distance(e,start)<=4
  if not danger and not nearby:continue
  var before=hq_value(e,d,n,start);var reach=e.reach(n);var candidates=[]
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or d.enemy_distance(e,cell)<3:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if not links.supply_ok or links.encircled:continue
   var score=hq_value(e,d,n,cell)-float(reach.costs[cell])*5.0
   if not is_finite(score) or not danger and score<before+35.0:continue
   candidates.append({"cell":cell,"score":score})
  candidates.sort_custom(func(a,b):return float(a.score)>float(b.score))
  for item in candidates.slice(0,12):
   var cell=int(item.cell);var order=Sector.move_order(e,n,cell,reach)
   # Evaluate after vacating the old HQ hex, preserving transit occupants.
   if Prepared.headquarters_exposure(e,d,n,order.path)<0:continue
   var old=u.cell.duplicate();var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y])
   var net=Support.strict_networks(e,int(e.state.side));var covered=0.0;var lost=0.0
   for ally in d.origin_links:
    if ally==n or str(e.state.units[ally].get("command_group",""))!=str(u.get("command_group","")):continue
    var links=Support.strict_report(e,ally,net)
    if links.command_ok and not d.origin_links[ally].unknown_command:covered+=float(e.state.units[ally].strength)
    elif d.origin_links[ally].command_ok:lost+=float(e.state.units[ally].strength)
   var pressure=Fire.incoming_fire(e,n);e.set_planning_cell(n,old)
   if pressure>=float(u.strength)*0.5 or not danger and lost>0:continue
   var score=float(item.score)+covered*0.015-lost*0.03-pressure*2.0
   if danger:score+=1000.0
   if score>value:value=score;best=order
 return best

# An unescorted gun with little margin should reserve limbering AP now.
# Retain a genuinely safe productive position, rather than retreating merely
# because a visible opponent is within weapon range.
static func battery_buffer(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.artillery(n) or not e.can_act(n) or u.morale=="routed" or d.enemy_distance(e,start)>5:continue
  var before=Safety.clearance(e,d,n,start)
  if before>2 or escort_distance(e,d,n,start)<=1:continue
  var ap=int(u.ap);var deployed=bool(u.deployed);var dug=bool(u.get("entrenched",false));var payment=int(e.weapon(n).deployment_ap) if deployed else 0
  if ap<=payment:continue
  u.ap=ap-payment;u.deployed=false
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or escort_distance(e,d,n,cell)>2:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if not links.supply_ok or links.encircled or d.origin_links[n].command_ok and not links.command_ok:continue
   var order=Sector.move_order(e,n,cell,reach);var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y]);u.entrenched=false
   var margin=Safety.clearance(e,d,n,cell)
   var safe=not d.battery_exposed(e,n,cell) and margin>=before+2
   var fire_value=0.0
   if safe:
    u.ap=e.max_ap(n);u.deployed=true;fire_value=Fire.lane_value(e,n)
   e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y]);u.ap=ap-payment;u.deployed=false;u.entrenched=dug
   if not safe or fire_value<=0 or Safety.route_exposure(e,d,n,order.path)<0:continue
   var score=float(margin-before)*45.0+fire_value-float(reach.costs[cell])*12.0
   if ap-payment-int(reach.costs[cell])>=int(e.weapon(n).deployment_ap):score+=40.0
   if score>value:
    value=score;best=order
    if deployed:best.kind="limber"
  u.ap=ap;u.deployed=deployed;u.entrenched=dug
 return best

# Occupy the actual two-star village with a healthy, connected infantry
# reserve before optional fire elsewhere. Never strip another held objective.
static func woerth(e,d) -> Dictionary:
 for goal in d.goals:
  if str(goal.id)!="elsasshausen" or e.objective_owner(goal)!=int(e.state.side):continue
  var pos=e.objective_cell(goal)
  if e.unit_at(pos)>=0:return {}
  var order=Relief.reserve(e,d,pos)
  if order.is_empty():return {}
  var n=e.unit_index(order.unit);var u=e.state.units[n];var old=u.cell.duplicate();var dug=bool(u.get("entrenched",false));var c=e.cell(pos)
  e.set_planning_cell(n,[c.x,c.y]);u.entrenched=false
  var attack=0.0;var defence=e.defence_power_against(n,-1)
  for j in d.threats:
   if not e.artillery(j) and not e.headquarters(j) and e.distance(pos,e.unit_cell(e.state.units[j]))<=1:attack+=e.attack_power_against(j,n)
  e.set_planning_cell(n,old);u.entrenched=dug
  if attack<=defence*1.25:return order
 return {}

# Retain a favourable immediate objective recapture before a routine volley.
# No new assault threshold or offence outside the existing strongpoints.
static func recapture(e,d,brain) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or not e.objective_at(start).is_empty() or d.needs_withdrawal(e,n,start):continue
  for j in d.threats:
   var goal=e.objective_at(e.unit_cell(e.state.units[j]))
   if goal.is_empty() or e.objective_owner(goal)==int(e.state.side) or e.assault_status(n,j)!="ok":continue
   var forecast=brain.assault_forecast(e,n,j)
   var loss=float(forecast.response)+e.defence_power_against(j,n)*float(e.pack.rules.assault.loss_rate)
   if float(forecast.ratio)<float(forecast.minimum) or loss>float(u.strength)*0.25:continue
   var score=float(goal.points)*100.0-loss
   if score>value:value=score;best={"kind":"assault","unit":u.id,"target":e.state.units[j].id}
 return best

# Use real opportunities before optional movement and before digging would
# consume the final volley. Still dig first when both actions are affordable.
# Prefer a still-productive depleted-ammunition volley to optional recovery.
# No free reload, extra shot, accuracy or damage is introduced.
static func volley(e,d,settings: Dictionary) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Infantry.infantry(e,n) or not e.can_act(n) or e.formation(n)=="column" or d.needs_withdrawal(e,n,start):continue
  var target=Fire.rifle_target(e,d,n,settings)
  if target.is_empty():continue
  var j=e.unit_index(target);var distance=e.distance(start,e.unit_cell(e.state.units[j]))
  var loss=Fire.expected_loss(e,n,j);var response=Fire.expected_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
  if loss<10.0 or response>=float(u.strength)*0.3 or response>loss*1.5:continue
  # Rejected withdrawals must not be replaced with stationary open-field fire.
  if not u.get("entrenched",false) and float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)>0.65 and e.objective_at(start).is_empty() and d.encirclement_risk(e,n,start)>=2.0:continue
  var order={"kind":"fire","unit":u.id,"target":target}
  if e.entrench_status(n)=="ok" and float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)<=0.65:
   var both=int(u.ap)>=int(e.pack.rules.entrenchment.ap)+int(e.weapon(n).ap)
   var fresh_garrison=not e.objective_at(start).is_empty() and float(u.strength)>=1000.0 and distance>=2
   if both or fresh_garrison:order={"kind":"entrench","unit":u.id}
  var score=loss-response+d.target_value(e,n,j)
  if distance<=2:score+=20.0
  if score>value:value=score;best=order
 return best

# A productive volley may precede an already chosen short withdrawal.
# The full chosen route must remain affordable, predicted native reaction
# losses must be limited, and a known third-party interceptor excludes it.
# Re-evaluate the withdrawal after the native shot; never grant free AP.
static func covering_volley(e,d,move: Dictionary) -> Dictionary:
 if move.is_empty() or move.kind!="move" or move.has("counter_target"):return {}
 var n=e.unit_index(move.unit)
 if n<0 or not Infantry.infantry(e,n) or not e.can_act(n):return {}
 var u=e.state.units[n];var start=e.unit_cell(u)
 if u.morale!="stable":return {}
 var withdrawing=d.needs_withdrawal(e,n,start) or not u.get("command_ok",true) or not u.get("supply_ok",true)
 if not withdrawing and (e.objective_at(start).is_empty() or not Relief.exhausted(e,n)):return {}
 var cost=e.path_cost(move.path,n)
 if cost<=0 or int(u.ap)<int(e.weapon(n).ap)+cost:return {}
 var best={};var value=-INF
 for j in Fire.targets(e,n):
  var response=Fire.expected_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
  var interceptor=e.first_interceptor(n,j)
  if interceptor>=0 and interceptor!=j:continue
  var loss=Fire.expected_loss(e,n,j)
  if loss<10.0 or response>=float(u.strength)*0.25 or response>loss*1.5:continue
  var score=loss+d.target_value(e,n,j)
  if score>value:value=score;best={"kind":"fire","unit":u.id,"target":e.state.units[j].id}
 return best
