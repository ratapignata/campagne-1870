extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Batteries=preload("res://war_engine/ai/french_batteries_v83.gd")

static func choose(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.artillery(n) or not e.can_act(n) or u.morale!="stable" or d.battery_exposed(e,n,start) or d.battery_needs_shelter(e,n,start):continue
  # A productive safe battery stays put. Existing gun_fire handles both
  # deployment and firing, including native ammunition penalties.
  if Batteries.lane(e,n)>0:continue
  if d.origin_links[n].unknown_supply or d.origin_links[n].unknown_command:continue
  var ap=int(u.ap);var deployed=bool(u.deployed);var done=bool(u.done);var setup=int(e.weapon(n).deployment_ap);var limber=setup if deployed else 0
  if ap<=limber+setup:continue
  u.deployed=false;u.ap=ap-limber-setup
  var reach=e.reach(n);var full=e.reach(n,true);var ranked=[]
  for at in full.costs:
   if at==start or e.unit_at(at)>=0 or int(full.costs[at])>ap-limber-setup+e.max_ap(n):continue
   var near=false
   for j in d.threats:
    var target=e.unit_cell(e.state.units[j])
    if e.distance(at,target)<=int(e.weapon(n).range) and e.line_status(at,target)=="ok":near=true;break
   if not near or not d.shielded(e,n,at):continue
   var links=Support.strict_report(e,n,d.networks,at)
   if not links.command_ok or not links.supply_ok or links.encircled:continue
   var score=-float(full.costs[at])*12.0+(1.0-float(e.pack.terrains[e.pack.map.tiles[at]].fire_received))*50.0
   ranked.append({"at":at,"score":score})
  ranked.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.at<b.at)
  # Bound expensive native forecasts to the six best screened candidates.
  for candidate in ranked.slice(0,6):
   var at=int(candidate.at)
   if d.battery_exposed(e,n,at):continue
   var c=e.cell(at);e.set_planning_cell(n,[c.x,c.y]);var output=Batteries.lane(e,n)
   e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
   if output<=0:continue
   var route=Sector.move_order(e,n,at,full).path;var stop=-1
   for k in range(1,route.size()):
    if not reach.costs.has(route[k]):break
    if e.unit_at(route[k])<0:stop=k
   if stop<1:continue
   var prefix=route.slice(0,stop+1);var dest=int(prefix[-1]);var local=Support.strict_report(e,n,d.networks,dest)
   if not local.command_ok or not local.supply_ok or local.encircled or d.battery_exposed(e,n,dest) or d.battery_route_exposure(e,n,prefix)<0:continue
   var score=float(candidate.score)+output*3.0
   if dest==at:score+=40.0
   if score>value:
    value=score;best=Sector.move_order(e,n,dest,reach);best.v90_battery_return=true
    if deployed:best.kind="limber"
  u.ap=ap;u.deployed=deployed;u.done=done
 return best
