extends RefCounted
const Corridors=preload("res://war_engine/ai/french_corridors_v88.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")

# Decide from the sanitized observation and native movement forecasts only.
# A forecast is a warning, not a simultaneous move of every reachable enemy.
static func forecast(e,d):
 if d.rally88<0:return
 for n in d.origin_links:
  var u=e.state.units[n];var start=int(d.origin_links[n].pos)
  if not Corridors.infantry(e,n) or u.morale=="routed" or d.alerts88.has(n):continue
  if not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("encircled",false):continue
  var foes=[];var flank=false;var pressure=0.0;var defence=d.holding_power(e,n,-1,start)
  for j in d.mobility88:
   var at=e.unit_cell(e.state.units[j])
   if e.distance(start,at)>5:continue
   foes.append(j);pressure+=e.attack_power_against(j,n)
   if e.distance(at,d.rally88)<e.distance(start,d.rally88)-1:flank=true
  if foes.size()<2 or not flank:continue
  for ally in d.origin_links:
   if ally!=n and Corridors.infantry(e,ally) and e.state.units[ally].morale!="routed" and e.distance(start,int(d.origin_links[ally].pos))<=2:defence+=d.holding_power(e,ally,-1,int(d.origin_links[ally].pos))
  # Use the same force threshold as the existing early-corridor assessment.
  if pressure<defence*0.9:continue
  var field=Corridors.route_field(e,d,n)
  if not field.has(start):continue
  var exits=[];var screened=false
  for at in e.neighbours(start):
   if d.blockers.has(at) or not d.networks.supply.has(at) or e.step_cost(n,start,at)<0 or not field.has(at) or int(field[at])>=int(field[start]):continue
   var occupant=e.unit_at(at)
   if occupant>=0:
    if int(e.state.units[occupant].side)==int(e.state.side) and Corridors.infantry(e,occupant) and e.state.units[occupant].morale=="stable":screened=true
    continue
   exits.append(at)
  if screened or exits.is_empty() or exits.size()>3:continue
  var closed=0;var threats={}
  for at in exits:
   var threatened=false
   for j in foes:
    var reaches=d.mobility88[j];var can_close=reaches.has(at)
    if not can_close:
     for adj in e.neighbours(at):
      if reaches.has(adj):can_close=true;break
    if can_close:threatened=true;threats[j]=true
   if threatened:closed+=1
  if closed==exits.size() and threats.size()>=2:
   d.alerts89[n]=true;d.alerts88[n]=true;d.corridor_alerts[n]=true
 d.risks.clear()

static func viable_post(e,d,n: int) -> bool:
 var u=e.state.units[n];var at=e.unit_cell(u)
 if not Corridors.infantry(e,n) or u.morale!="stable" or e.pack.map.tiles[at] not in ["forest","village"]:return false
 if not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("encircled",false) or d.needs_withdrawal(e,n,at):return false
 if d.safe_exits(e,n,at)<2:return false
 if d.garrisons.has(n) and int(d.garrisons[n])!=at:return false
 if d.battery_screens.has(n) and int(d.battery_screens[n])!=at:return false
 if d.guards.has(n) and e.distance(at,int(d.guards[n]))>1:return false
 if d.supply_guards.has(n) and e.distance(at,int(d.supply_guards[n]))>3:return false
 # Prepare a coherent rear line too, not only the old objective radius.
 if not e.objective_at(at).is_empty() or not Fire.targets(e,n).is_empty():return true
 for ally in d.origin_links:
  if ally!=n and Corridors.infantry(e,ally) and e.state.units[ally].morale!="routed" and e.distance(at,int(d.origin_links[ally].pos))<=2:return true
 return false

static func holding(e,d,n: int) -> bool:
 return e.state.units[n].get("entrenched",false) and viable_post(e,d,n)

static func prepare(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  if e.entrench_status(n)!="ok" or not viable_post(e,d,n):continue
  var u=e.state.units[n];var targets=Fire.targets(e,n)
  if not targets.is_empty() and int(u.ap)<int(e.pack.rules.entrenchment.ap)+int(e.weapon(n).ap):continue
  if e.formation(n)=="column":
   if not targets.is_empty() or e.formation_status(n,"line")!="ok":continue
   return {"kind":"formation","unit":u.id,"formation":"line"}
  var point=e.objective_at(e.unit_cell(u));var score=float(u.strength)*0.01
  if not point.is_empty():score+=float(point.points)*30.0
  if not targets.is_empty():score+=20.0
  if score>value:value=score;best={"kind":"entrench","unit":u.id,"v89_preparation":true}
 return best
