extends RefCounted
const Safety=preload("res://war_engine/ai/french_battery_safety.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Support=preload("res://war_engine/core/support.gd")

# A screen is useful only if it actually closes the observed enemy's native
# move-plus-assault route. Distance to the gun alone is not protection.
static func choose(e,d) -> Dictionary:
 var cache=d.assault_zones.duplicate(true);var checked=0
 for gun in d.origin_links:
  if not e.artillery(gun):continue
  var pos=e.unit_cell(e.state.units[gun])
  if not Safety.assault_exposed(e,d,gun,pos):continue
  var lanes=Fire.targets(e,gun);var candidates=[]
  for n in d.origin_links:
   var u=e.state.units[n];var start=e.unit_cell(u)
   if not e.can_act(n) or e.artillery(n) or e.cavalry(n) or e.headquarters(n) or u.morale!="stable" or float(u.strength)<500:continue
   if not e.objective_at(start).is_empty() or d.garrisons.has(n) or d.supply_guards.has(n) or u.get("entrenched",false):continue
   if e.distance(start,pos)>3:continue
   candidates.append({"n":n,"gap":e.distance(start,pos)})
  candidates.sort_custom(func(a,b):return a.gap<b.gap if a.gap!=b.gap else a.n<b.n)
  for candidate in candidates.slice(0,3):
   var n=int(candidate.n);var u=e.state.units[n];var old=u.cell.duplicate();var start=e.unit_cell(u);var reach=e.reach(n)
   for cell in e.neighbours(pos):
    if cell==start or e.unit_at(cell)>=0 or not reach.costs.has(cell):continue
    if int(reach.costs[cell])+int(e.weapon(n).ap)>int(u.ap):continue
    checked+=1
    if checked>24:d.assault_zones=cache;return {}
    var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y]);d.assault_zones={}
    var safe=not Safety.assault_exposed(e,d,gun,pos)
    for j in lanes:
     if e.fire_status(gun,j)!="ok":safe=false;break
    if safe:
     var links=Support.strict_report(e,n,Support.strict_networks(e,int(e.state.side)))
     safe=links.command_ok and links.supply_ok and not links.encircled
    e.set_planning_cell(n,old);d.assault_zones=cache
    if safe:return Sector.move_order(e,n,int(cell),reach)
 d.assault_zones=cache
 return {}
