extends "res://war_engine/ai/french_defence_v84.gd"
var early_corridors: Dictionary={}

func prepare(e,links: Dictionary={}):
 super.prepare(e,links);early_corridors={}
 var rear=int(e.pack.rules.support.rear_rows[int(e.state.side)])
 for n in origin_links:
  if not Batteries.infantry(e,n) or e.state.units[n].morale=="routed":continue
  var start=int(origin_links[n].pos);var behind=0;var count=0;var pressure=0.0;var defence=holding_power(e,n,-1,start)
  var u=e.state.units[n];var point=e.objective_at(start)
  # Keep the established healthy, dug-in three-star defence. Friendly
  # occupied exits can make the projection pessimistic while real links
  # still work. A real liaison loss or major attrition releases this guard.
  if not point.is_empty() and int(point.points)>=3 and u.get("entrenched",false) and u.morale=="stable" and origin_links[n].command_ok and origin_links[n].supply_ok and not u.get("encircled",false) and float(u.casualties)<float(u.initial_strength)*float(e.pack.rules.morale.major_losses):continue
  for ally in origin_links:
   if ally!=n and Batteries.infantry(e,ally) and e.state.units[ally].morale!="routed" and e.distance(start,int(origin_links[ally].pos))<=2:defence+=holding_power(e,ally,-1,int(origin_links[ally].pos))
  for j in threats:
   if e.artillery(j) or e.headquarters(j) or e.distance(start,e.unit_cell(e.state.units[j]))>4:continue
   count+=1;pressure+=e.attack_power_against(j,n)
   if absi(e.cell(e.unit_cell(e.state.units[j])).y-rear)<absi(e.cell(start).y-rear):behind+=1
  # React to an observed pincer while two projected exits still remain.
  # A single frontal opponent never releases a garrison.
  if count>=2 and behind>0 and safe_exits(e,n,start)<=3 and Prepared.projected_exits(e,self,n,start)<=2 and pressure>=defence*0.9:
   early_corridors[n]=true;corridor_alerts[n]=true
 risks.clear()

func needs_withdrawal(e,n: int,pos: int) -> bool:
 if early_corridors.has(n) and safe_exits(e,n,pos)<=3 and Prepared.projected_exits(e,self,n,pos)<=2:return true
 return super.needs_withdrawal(e,n,pos)

func battery_exposed(e,n: int,pos: int) -> bool:
 var u=e.state.units[n];var start=e.unit_cell(u);var old=u.cell.duplicate();var dug=bool(u.get("entrenched",false))
 if pos!=start and e.unit_at(pos)>=0:return true
 if pos!=start:
  var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y]);u.entrenched=false
 # Rifle proximity alone must not expel a viable gun across an impassable
 # assault edge. Still leave before a native move-and-assault or major fire.
 var danger=BatterySafety.assault_exposed(e,self,n,pos)
 if not danger:danger=incoming(e,n)>=float(u.strength)*float(e.pack.rules.morale.major_losses)
 e.set_planning_cell(n,old);u.entrenched=dug
 if danger:return true
 if origin_links.has(n) and pos!=int(origin_links[n].pos) and enemy_distance(e,pos)<=int(e.weapon(n).range):
  if enemy_distance(e,pos)<enemy_distance(e,int(origin_links[n].pos)) and not shielded(e,n,pos):return true
 return false
