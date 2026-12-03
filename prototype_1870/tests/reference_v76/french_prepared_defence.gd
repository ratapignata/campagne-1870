extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://tests/reference_v76/french_sector_plan.gd")
const FirePlan=preload("res://tests/reference_v76/french_fire_plan.gd")
const Batteries=preload("res://tests/reference_v76/french_batteries.gd")
# V75, French Hard only. All forecasts see the sanitized planning engine.
# These fields expire after each decision; no combat/save/logistics rule changes.
static func prepare(e,d):
 if d.networks.is_empty():return
 var projected=d.blockers.duplicate()
 for j in d.threats:
  if e.artillery(j) or e.headquarters(j):continue
  var close=false
  for n in d.origin_links:
   if e.distance(e.unit_cell(e.state.units[j]),int(d.origin_links[n].pos))<=4:close=true;break
  if not close:continue
  var foe=e.state.units[j];var ap=int(foe.ap);var done=bool(foe.done);var side=e.state.side
  foe.ap=mini(4,e.action_budget(foe));foe.done=false;e.state.side=int(foe.side)
  var reach=e.reach(j)
  foe.ap=ap;foe.done=done;e.state.side=side
  for cell in reach.costs:
   if e.unit_at(cell)>=0 and cell!=e.unit_cell(foe):continue
   projected[cell]=true
   for next in e.neighbours(cell):projected[next]=true
 var rear=[]
 for col in range(e.width):rear.append(e.index(Vector2i(col,int(e.pack.rules.support.rear_rows[int(e.state.side)]))))
 d.projected_escape=Support.flood(e,rear,projected)
 for n in d.origin_links:
  if e.headquarters(n) or e.artillery(n) or e.state.units[n].morale=="routed":continue
  var pos=int(d.origin_links[n].pos);var enemies=0;var behind=0
  var rear_distance=absi(e.cell(pos).y-int(e.pack.rules.support.rear_rows[int(e.state.side)]))
  for j in d.threats:
   if e.headquarters(j) or e.artillery(j):continue
   var enemy=e.unit_cell(e.state.units[j]);var gap=e.distance(pos,enemy)
   if gap<=4:
    enemies+=1
    if absi(e.cell(enemy).y-int(e.pack.rules.support.rear_rows[int(e.state.side)]))<rear_distance:behind+=1
  # A frontal opponent alone never evacuates a strongpoint. React to an
  # observed flank/rear penetration which can close the remaining corridor.
  var origin=d.origin_links[n]
  if (not origin.command_ok or not origin.supply_ok) and behind>0 and enemies>=2 and projected_exits(e,d,n,pos)<=1:
   d.corridor_alerts[n]=true

static func projected_exits(e,d,n: int,pos: int) -> int:
 if d.projected_escape.is_empty():return 0
 var count=0
 for next in e.neighbours(pos):
  if d.projected_escape.has(next) and not d.blockers.has(next) and e.step_cost(n,pos,next)>=0:
   var occupant=e.unit_at(next)
   if occupant<0 or occupant==n:count+=1
 return count

static func assault_danger(e,d,pos: int) -> bool:
 for j in d.threats:
  if e.headquarters(j) or e.artillery(j) or float(e.state.units[j].strength)<float(e.state.units[j].initial_strength)*0.35:continue
  if e.distance(pos,e.unit_cell(e.state.units[j]))>5:continue
  if not d.assault_zones.has(j):d.assault_zones[j]=Sector.assault_zone(e,j)
  if d.assault_zones[j].has(pos):return true
 return false

# Discovery can stop a real move early. Minimize the initial exposed prefix
# while escaping, and never re-enter an assault zone once shelter is reached.
# A hypothetical move also frees the former HQ hex for enemy approaches.
static func headquarters_exposure(e,d,n: int,path: Array) -> int:
 var origin=e.unit_cell(e.state.units[n]);var reached_shelter=false;var exposure=0;var spent=0;var valid=true
 for k in range(1,path.size()):
  var pos=int(path[k]);spent+=e.step_cost(n,int(path[k-1]),pos)
  # Friends may be crossed but cannot be stopping points. Do not overwrite
  # their private occupancy entries while forecasting the HQ route.
  var occupant=e.unit_at(pos)
  if occupant>=0 and occupant!=n:continue
  var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y]);var danger=false
  for j in d.threats:
   if e.headquarters(j) or e.artillery(j) or float(e.state.units[j].strength)<float(e.state.units[j].initial_strength)*0.35:continue
   if e.distance(pos,e.unit_cell(e.state.units[j]))>5:continue
   var key="hq:"+str(n)+":"+str(j)+":"+str(pos)
   if not d.assault_zones.has(key):d.assault_zones[key]=Sector.assault_zone(e,j)
   if d.assault_zones[key].has(pos):danger=true;break
  if danger:
   if reached_shelter:valid=false;break
   exposure=spent
  else:reached_shelter=true
 e.set_planning_cell(n,[e.cell(origin).x,e.cell(origin).y])
 return exposure if valid and reached_shelter else -1

# An HQ saves its activation for a legal escape before optional pistol fire.
# Preserve proximity to real troops, rather than running to the map edge.
static func headquarters_escape(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.headquarters(n) or not e.can_act(n) or u.morale=="routed" or not assault_danger(e,d,start):continue
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or d.enemy_distance(e,cell)<3 or assault_danger(e,d,cell):continue
   var links=Support.strict_report(e,n,d.networks,cell) if not d.networks.is_empty() else {}
   if not links.is_empty() and (links.encircled or d.origin_links[n].supply_ok and not links.supply_ok):continue
   var escort=100;var group=100
   for ally in d.origin_links:
    if ally==n or not Batteries.infantry(e,ally):continue
    var gap=e.distance(cell,int(d.origin_links[ally].pos));escort=mini(escort,gap)
    if str(e.state.units[ally].get("command_group",""))==str(u.get("command_group","")):group=mini(group,gap)
   if escort>3:continue
   var escape=Sector.move_order(e,n,cell,reach)
   var exposure=headquarters_exposure(e,d,n,escape.path)
   if exposure<0:continue
   var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y])
   var pressure=FirePlan.incoming_fire(e,n)
   e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
   var score=1000.0-float(exposure)*40.0-float(reach.costs[cell])*10.0-float(group if group<100 else escort)*25.0-pressure*2.0
   score+=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*60.0
   # Retreat behind the line instead of following the nearest friend forward.
   var rear=int(e.pack.rules.support.rear_rows[int(e.state.side)])
   var back_gain=absi(e.cell(start).y-rear)-absi(e.cell(cell).y-rear)
   score+=float(back_gain)*60.0
   if back_gain<0:score+=float(back_gain)*80.0
   if e.distance(cell,start)>4:score-=80.0
   if score>value:value=score;best=escape
 return best

# Keep formations on a shared second line near connected troops. The
# corridor is re-evaluated after every paid move, with newly observed enemies.
static func corridor_escape(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.corridor_alerts:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.can_act(n) or u.morale=="routed" or e.artillery(n) or e.headquarters(n):continue
  var before=projected_exits(e,d,n,start);var reach=e.reach(n)
  var anchor=-1;var anchor_distance=10000
  for ally in d.origin_links:
   if ally==n or d.corridor_alerts.has(ally) or not Batteries.infantry(e,ally):continue
   if not d.origin_links[ally].supply_ok:continue
   var pos=int(d.origin_links[ally].pos);var gap=e.distance(start,pos)
   if gap<anchor_distance:anchor=pos;anchor_distance=gap
  if anchor<0:continue
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or d.enemy_distance(e,cell)<=1 or e.distance(cell,anchor)>3:continue
   var exits=projected_exits(e,d,n,cell)
   if exits<2 or exits<=before:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if links.encircled or not links.supply_ok or d.origin_links[n].command_ok and not links.command_ok:continue
   var score=800.0+minf(3,exits)*25.0-float(reach.costs[cell])*12.0-float(e.distance(cell,anchor))*20.0
   score+=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*50.0
   score+=minf(2,float(u.get("isolation_turns",0)))*100.0
   if int(u.ap)-int(reach.costs[cell])>=int(e.weapon(n).ap):score+=70.0
   if score>value:value=score;best=Sector.move_order(e,n,cell,reach)
 return best

# Prepare useful covered positions before contact. At contact, digging must
# retain a real volley; it must not silence an available rifle for this turn.
static func fortify(e,d) -> Dictionary:
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u);var goal=d.goal(n)
  if not Batteries.infantry(e,n) or e.formation(n)=="column" or not e.can_act(n) or e.entrench_status(n)!="ok" or d.needs_withdrawal(e,n,start):continue
  if goal<0 or e.distance(start,goal)>3 or float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)>0.65:continue
  if d.nieder_support.has(n) and start!=int(d.nieder_support[n]):continue
  if d.guards.has(n) and start!=int(d.guards[n]) or d.battery_screens.has(n) and start!=int(d.battery_screens[n]):continue
  var distance=d.enemy_distance(e,start)
  if distance>int(e.weapon(n).range)+2:continue
  var targets=FirePlan.targets(e,n)
  if not targets.is_empty() and not d.garrisons.has(n) and int(u.ap)<int(e.pack.rules.entrenchment.ap)+int(e.weapon(n).ap):continue
  return {"kind":"entrench","unit":u.id}
 return {}

# Resolve productive volleys before optional repositioning. A covered unit
# which can still dig and shoot retains that preparation opportunity.
static func rifle_volley(e,d,settings: Dictionary) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Batteries.infantry(e,n) or not e.can_act(n) or e.formation(n)=="column" or d.needs_withdrawal(e,n,start):continue
  if not u.get("entrenched",false) and e.entrench_status(n)=="ok" and float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)<=0.65 and int(u.ap)>=int(e.pack.rules.entrenchment.ap)+int(e.weapon(n).ap):continue
  # An exposed formation away from its mission may need to reach cover or
  # a strongpoint first. Do not freeze it merely because a shot is legal.
  if not u.get("entrenched",false) and float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)>0.65 and start!=d.goal(n) and not d.battery_screens.has(n):continue
  var target=FirePlan.rifle_target(e,d,n,settings)
  if target.is_empty():continue
  var j=e.unit_index(target);var loss=FirePlan.expected_loss(e,n,j)
  var response=FirePlan.expected_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
  if loss<10.0 or response>=float(u.strength)*0.35 or response>loss*1.5:continue
  # Do not replace a favourable rear-guard counterattack with a weak shot.
  if d.guards.has(n) and e.assault_status(n,j)=="ok" and e.attack_power_against(n,j)>=e.defence_power_against(j,n)*1.25:continue
  var score=loss-response+d.target_value(e,n,j)
  if score>value:value=score;best={"kind":"fire","unit":u.id,"target":target}
 return best
