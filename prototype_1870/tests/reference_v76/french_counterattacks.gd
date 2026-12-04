extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://tests/reference_v76/french_sector_plan.gd")
const Batteries=preload("res://tests/reference_v76/french_batteries.gd")
# Local defensive opportunities only. The existing forecast, native reaction,
# real movement/assault costs and authorized enemy estimates stay in force.
static func relevance(e,d,j: int,urgent: bool=false) -> float:
 var pos=e.unit_cell(e.state.units[j]);var value=0.0
 for n in d.origin_links:
  if not e.artillery(n) and not e.headquarters(n):continue
  var protected=int(d.origin_links[n].pos)
  if e.distance(pos,protected)<=2:value=maxf(value,180.0)
  elif e.distance(pos,protected)<=3:
   if not d.assault_zones.has(j):d.assault_zones[j]=Sector.assault_zone(e,j)
   if d.assault_zones[j].has(protected):value=maxf(value,180.0)
 if urgent:return value
 if d.rear_targets.has(j):value=maxf(value,160.0)
 for goal in d.goals:
  var gap=e.distance(pos,e.objective_cell(goal))
  if gap<=2:value=maxf(value,100.0+float(goal.points)*15.0)
 return value

static func choose(e,d,brain,urgent: bool=false) -> Dictionary:
 var best={};var value=-INF;var priorities={}
 for j in d.threats:
  var importance=relevance(e,d,j,urgent)
  if importance>0:priorities[j]=importance
 if priorities.is_empty():return {}
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Batteries.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or e.formation(n)=="column":continue
  if float(u.strength)<float(u.initial_strength)*0.5 or int(u.ap)<e.assault_cost(n):continue
  if d.garrisons.has(n) or not e.objective_at(start).is_empty() or d.needs_withdrawal(e,n,start):continue
  if not u.get("command_ok",true) or not u.get("supply_ok",true):continue
  var close=false
  for j in priorities:
   if e.distance(start,e.unit_cell(e.state.units[j]))<=3:close=true;break
  if not close:continue
  var reach=e.reach(n);var ap=int(u.ap);var dug=bool(u.get("entrenched",false))
  for j in priorities:
   var importance=float(priorities[j])
   if importance<=0 or e.distance(start,e.unit_cell(e.state.units[j]))>3:continue
   for cell in reach.costs:
    if int(reach.costs[cell])+e.assault_cost(n)>ap or e.unit_at(cell)>=0 and cell!=start:continue
    if e.distance(cell,e.unit_cell(e.state.units[j]))!=1:continue
    if d.battery_screens.has(n) and e.distance(cell,int(d.battery_screens[n]))>1:continue
    var order=Sector.move_order(e,n,cell,reach);var river=false
    for k in range(1,order.path.size()):
     if e.open_river(int(order.path[k-1]),int(order.path[k])):river=true;break
    if river:continue
    var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y]);u.ap=ap-int(reach.costs[cell]);u.entrenched=false
    var allowed=e.assault_status(n,j)=="ok"
    var links=Support.strict_report(e,n,d.networks,cell) if not d.networks.is_empty() else {}
    if not links.is_empty() and (not links.command_ok or not links.supply_ok or links.encircled):allowed=false
    if allowed:
     var forecast=brain.assault_forecast(e,n,j)
     var casualty=float(forecast.response)+e.defence_power_against(j,n)*float(e.pack.rules.assault.loss_rate)
     if float(forecast.ratio)>=float(forecast.minimum) and casualty<=float(u.strength)*0.25:
      var score=importance+minf(3.0,float(forecast.ratio))*25.0-casualty*0.2-float(reach.costs[cell])*8.0
      if cell==start:score+=30.0
      if score>value:
       value=score;best={"kind":"assault","unit":u.id,"target":e.state.units[j].id} if cell==start else order.duplicate(true)
       if cell!=start:best.counter_target=str(e.state.units[j].id)
    e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y]);u.ap=ap;u.entrenched=dug
 return best
