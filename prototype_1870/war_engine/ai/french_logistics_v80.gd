extends RefCounted
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Support=preload("res://war_engine/core/support.gd")

# The source is public own-side geography, not an extra objective or a new
# logistics rule. Only observed opponents may trigger interception or fire.
static func sources(e) -> Array:
 var result=[]
 for c in e.pack.rules.support.supply_sources[int(e.state.side)]:result.append(e.index(Vector2i(int(c[0]),int(c[1]))))
 return result

static func targets(e,d) -> Dictionary:
 var result={}
 for j in d.threats:
  for source in sources(e):
   var gap=e.distance(e.unit_cell(e.state.units[j]),source)
   if gap<=4:result[j]=maxf(float(result.get(j,0.0)),100.0+float(5-gap)*40.0)
 return result

static func assign(e,d):
 d.supply_guards={};d.supply_targets=targets(e,d)
 for source in sources(e):
  var candidates=[];var threat=0
  for j in d.supply_targets:
   if e.distance(e.unit_cell(e.state.units[j]),source)<=4:threat+=1
  for n in d.origin_links:
   var u=e.state.units[n];var pos=e.unit_cell(u)
   if not Infantry.infantry(e,n) or u.morale!="stable" or float(u.strength)<maxf(700.0,float(u.initial_strength)*0.5):continue
   if not e.objective_at(pos).is_empty() or d.garrisons.has(n) or d.battery_screens.has(n) or d.supply_guards.has(n):continue
   if not u.get("command_ok",true) and not u.get("supply_ok",true):continue
   var gap=e.distance(pos,source)
   if gap<=5:candidates.append({"n":n,"score":float(gap)*100.0-float(u.strength)*0.015})
  candidates.sort_custom(func(a,b):return a.score<b.score if a.score!=b.score else str(e.state.units[a.n].id)<str(e.state.units[b.n].id))
  # One real formation watches the entry before contact, at most two when
  # a visible penetration approaches. Actual occupied garrisons stay put.
  for candidate in candidates.slice(0,2 if threat>0 else 1):
   var n=int(candidate.n);d.supply_guards[n]=source;d.guards[n]=source;d.assignments[n]=source;d.reserves[n]=false

static func guard(e,d) -> Dictionary:
 for n in d.supply_guards:
  var u=e.state.units[n];var source=int(d.supply_guards[n]);var start=e.unit_cell(u)
  if not e.can_act(n) or u.morale=="routed":continue
  if e.formation(n)=="column" and e.formation_status(n,"line")=="ok":return {"kind":"formation","unit":u.id,"formation":"line"}
  # A supported post covers the approaches rather than sitting on the seed,
  # which cannot relay through an enemy zone under the existing strict rules.
  var near=e.distance(start,source)<=3
  if near and not d.needs_withdrawal(e,n,start):
   if e.entrench_status(n)=="ok":return {"kind":"entrench","unit":u.id}
   continue
  var reach=e.reach(n);var best={};var value=-INF
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or e.distance(cell,source)>3 or e.distance(cell,source)<1:continue
   if not e.objective_at(cell).is_empty() or d.enemy_distance(e,cell)<=1:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if links.encircled or u.get("command_ok",true) and not links.command_ok or u.get("supply_ok",true) and not links.supply_ok:continue
   var score=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*60.0-float(reach.costs[cell])*12.0
   score-=absf(float(e.distance(cell,source))-2.0)*20.0
   if score>value:value=score;best=Sector.move_order(e,n,cell,reach)
  if not best.is_empty():return best
 return {}

static func counter(e,d,brain) -> Dictionary:
 var best={};var value=-INF
 for j in d.supply_targets:
  var target=e.unit_cell(e.state.units[j]);var critical=false
  for source in sources(e):
   if e.distance(target,source)<=2:critical=true;break
  if not critical:continue
  for n in d.origin_links:
   var u=e.state.units[n];var start=e.unit_cell(u)
   if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or e.formation(n)=="column" or float(u.strength)<float(u.initial_strength)*0.5:continue
   if not e.objective_at(start).is_empty() or d.garrisons.has(n) or int(u.ap)<e.assault_cost(n) or e.distance(start,target)>3:continue
   # Supply-only cuts must not prevent a legal attempt to reopen the source.
   # Native assault_status still forbids double-cut offensive actions.
   var reach=e.reach(n);var ap=int(u.ap);var dug=bool(u.get("entrenched",false))
   for cell in reach.costs:
    if int(reach.costs[cell])+e.assault_cost(n)>ap or cell!=start and e.unit_at(cell)>=0 or e.distance(cell,target)!=1:continue
    var path=Sector.move_order(e,n,cell,reach).path;var river=false
    for k in range(1,path.size()):
     if e.open_river(path[k-1],path[k]):river=true;break
    if river:continue
    var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y]);u.ap=ap-int(reach.costs[cell]);u.entrenched=dug if cell==start else false
    if e.assault_status(n,j)=="ok":
     var forecast=brain.assault_forecast(e,n,j);var loss=float(forecast.response)+e.defence_power_against(j,n)*float(e.pack.rules.assault.loss_rate)
     if float(forecast.ratio)>=float(forecast.minimum) and loss<=float(u.strength)*0.25:
      var score=float(d.supply_targets[j])+minf(3.0,float(forecast.ratio))*30.0-loss*0.2-float(reach.costs[cell])*12.0
      if score>value:
       value=score;best={"kind":"assault","unit":u.id,"target":e.state.units[j].id} if cell==start else {"kind":"move","unit":u.id,"path":path,"logistics_target":e.state.units[j].id}
    e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y]);u.ap=ap;u.entrenched=dug
 return best
