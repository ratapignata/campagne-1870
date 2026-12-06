extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Safety=preload("res://war_engine/ai/french_battery_safety.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")

# A silent spare formation may pay up to two hexes of native movement and
# reserve a volley when affordable, otherwise stage a real firing position
# for its next activation. Strongpoints, escorts and established
# firing lanes are kept. No extra AP, target, ammo or saved goal is introduced.
# Retain a real nearby escort even when it was already in place and thus
# was not assigned a new screen mission during this planning decision.
static func keeps_support(e,d,n: int,pos: int) -> bool:
 var start=int(d.origin_links[n].pos)
 for anchor in d.origin_links:
  if not e.headquarters(anchor) and not e.artillery(anchor):continue
  var radius=3 if e.headquarters(anchor) else 1
  var at=int(d.origin_links[anchor].pos)
  if e.distance(start,at)>radius or e.distance(pos,at)<=radius:continue
  var covered=false
  for ally in d.origin_links:
   var u=e.state.units[ally]
   if ally!=n and Infantry.infantry(e,ally) and u.morale!="routed" and float(u.strength)>=500.0 and e.distance(at,int(d.origin_links[ally].pos))<=radius:covered=true;break
  if not covered:return false
 return true

static func choose(e,d) -> Dictionary:
 var best={};var value=-INF;var examined=0;var lanes={}
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or e.formation(n)=="column":continue
  if not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("river_halt",false) or int(u.ap)<=int(e.weapon(n).ap):continue
  if not e.objective_at(start).is_empty() or d.garrisons.has(n) or d.guards.has(n) or d.battery_screens.has(n) or d.nieder_support.has(n):continue
  if d.needs_withdrawal(e,n,start) or not Fire.targets(e,n).is_empty():continue
  var near=d.enemy_distance(e,start)
  if near>int(e.weapon(n).range)+2 or near<2:continue
  var dug=bool(u.get("entrenched",false));var incoming=Fire.incoming_fire(e,n)
  var ap=int(u.ap);var reach=e.reach(n)
  var options=[];var cover=float(e.pack.terrains[e.pack.map.tiles[start]].fire_received);var risk=d.encirclement_risk(e,n,start)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or e.distance(start,cell)>2 or d.enemy_distance(e,cell)<=1 or not keeps_support(e,d,n,cell):continue
   var terrain=float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)
   if terrain>minf(0.65,cover) or d.goal(n)>=0 and e.distance(cell,d.goal(n))>4:continue
   var gap=d.enemy_distance(e,cell)
   if gap>int(e.weapon(n).range):continue
   options.append({"cell":cell,"score":float(reach.costs[cell])+terrain*4.0})
  if options.is_empty():continue
  examined+=1
  options.sort_custom(func(a,b):return float(a.score)<float(b.score))
  for entry in options.slice(0,12):
   var cell=int(entry.cell);var order=Sector.move_order(e,n,cell,reach);var river=false
   for k in range(1,order.path.size()):
    if e.open_river(int(order.path[k-1]),int(order.path[k])):river=true;break
   if river:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if not links.command_ok or not links.supply_ok or links.encircled or d.safe_exits(e,n,cell)<2:continue
   var old=u.cell.duplicate();var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y]);u.ap=e.max_ap(n);u.entrenched=false
   var old_zones=d.assault_zones;d.assault_zones={}
   var safe=not Safety.assault_exposed(e,d,n,cell) and d.encirclement_risk(e,n,cell)<=risk and Fire.incoming_fire(e,n)<=maxf(incoming,float(u.strength)*0.15)
   d.assault_zones=old_zones
   var loss=0.0
   if safe:
    for j in Fire.targets(e,n):
     var damage=Fire.expected_loss(e,n,j);var response=Fire.expected_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
     if response<float(u.strength)*0.3 and response<=damage*1.5:loss=maxf(loss,damage-response)
   e.set_planning_cell(n,old);u.ap=ap;u.entrenched=dug
   if loss<10.0:continue
   # Preserve every existing friendly firing line, including gun lanes.
   if lanes.is_empty():
    for ally in d.origin_links:
     var origin=int(d.origin_links[ally].pos);var targets=[]
     if ally==n or not bool(e.weapon(ally).get("can_fire",true)) or e.artillery(ally) and not e.state.units[ally].deployed:continue
     for j in d.threats:
      var target=e.unit_cell(e.state.units[j])
      if e.distance(origin,target)<=int(e.weapon(ally).range) and e.line_status(origin,target)=="ok":targets.append(target)
     if not targets.is_empty():lanes[ally]=targets
   e.set_planning_cell(n,[c.x,c.y]);var clear=true
   for ally in lanes:
    for target in lanes[ally]:
     if e.line_status(int(d.origin_links[ally].pos),target)!="ok":clear=false;break
    if not clear:break
   e.set_planning_cell(n,old)
   if clear:
    var score=loss*3.0-float(reach.costs[cell])*5.0+(50.0 if ap-int(reach.costs[cell])>=int(e.weapon(n).ap) else 0.0)+(cover-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*30.0
    if score>value:value=score;best=order
  if examined>=3:break
 return best
