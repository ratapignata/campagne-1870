extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")

# Forecast a future normal activation, restoring every field. Deployment and
# firing are still separate paid native orders after the real move.
static func lane(e,n: int) -> float:
 var u=e.state.units[n];var deployed=bool(u.deployed);var ap=int(u.ap);var done=bool(u.done)
 u.deployed=true;u.ap=e.max_ap(n);u.done=false
 var result=Fire.lane_value(e,n)
 u.deployed=deployed;u.ap=ap;u.done=done
 return result

static func choose(e,d,escape: bool=false) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.artillery(n) or not e.can_act(n) or u.morale=="routed":continue
  var danger=d.battery_exposed(e,n,start);var shelter=d.battery_needs_shelter(e,n,start)
  if escape!=bool(danger or shelter):continue
  # Never abandon an already productive, safe position just for a better score.
  if not escape and lane(e,n)>0:continue
  var ap=int(u.ap);var deployed=bool(u.deployed);var done=bool(u.done)
  var limber=int(e.weapon(n).deployment_ap) if deployed else 0
  if ap<=limber:continue
  u.deployed=false;u.ap=ap-limber
  var reach=e.reach(n);var full=reach if escape else e.reach(n,true);var candidates=[]
  for cell in full.costs:
   if cell==start or e.unit_at(cell)>=0:continue
   if int(full.costs[cell])>ap-limber+e.max_ap(n):continue
   var near=false
   for j in d.threats:
    if e.distance(cell,e.unit_cell(e.state.units[j]))<=int(e.weapon(n).range):near=true;break
   if not near:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if links.encircled or not links.supply_ok or d.origin_links[n].command_ok and not links.command_ok:continue
   if d.origin_links[n].unknown_supply or d.origin_links[n].unknown_command:continue
   if d.battery_exposed(e,n,cell):continue
   if shelter and float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)>0.65:continue
   var support=0
   for ally in d.origin_links:
    if Infantry.infantry(e,ally) and e.state.units[ally].morale!="routed" and e.distance(cell,int(d.origin_links[ally].pos))<=3:support+=1
   if support==0:continue
   var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y])
   var output=lane(e,n)
   e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
   if output<=0:continue
   # A useful position may require a second activation. Only return a paid
   # prefix; future deployment and the observed target are rechecked later.
   var route=Sector.move_order(e,n,cell,full).path;var stop=start
   for k in range(1,route.size()):
    if not reach.costs.has(route[k]):break
    if e.unit_at(route[k])<0:stop=int(route[k])
   if stop==start or d.battery_exposed(e,n,stop):continue
   var local=Support.strict_report(e,n,d.networks,stop)
   if local.encircled or not local.supply_ok or d.origin_links[n].command_ok and not local.command_ok:continue
   var score=output*3.0-float(full.costs[cell])*12.0-float(e.distance(start,cell))*12.0
   score+=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*35.0
   if stop==cell and ap-limber-int(reach.costs[stop])>=int(e.weapon(n).deployment_ap):score+=30.0
   candidates.append({"cell":stop,"score":score})
  candidates.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.cell<b.cell)
  # Route validation is expensive; test ranked productive destinations first.
  for candidate in candidates:
   var order=Sector.move_order(e,n,int(candidate.cell),reach)
   var exposure=d.battery_route_exposure(e,n,order.path)
   if exposure<0:continue
   var score=float(candidate.score)-float(exposure)*25.0
   if score>value:
    value=score;best=order
    if deployed:best.kind="limber"
   break
  u.ap=ap;u.deployed=deployed;u.done=done
 return best
