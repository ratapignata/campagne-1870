extends "res://war_engine/ai/french_defence_v80.gd"
# Anticipate a closing flank at Niederwald while both real links still work.
# This is a private forecast, never a new isolation/ZOC rule.
var flank_alerts: Dictionary={}

func prepare(e,links: Dictionary={}):
 super.prepare(e,links)
 flank_alerts={}
 if networks.is_empty():return
 var wood=Niederwald.objective(e)
 if wood.is_empty():return
 var anchor=e.objective_cell(wood);var rear=int(e.pack.rules.support.rear_rows[int(e.state.side)])
 for n in origin_links:
  if not Batteries.infantry(e,n):continue
  var u=e.state.units[n];var start=e.unit_cell(u)
  if e.distance(start,anchor)>6 or u.morale=="routed":continue
  var nearby=0;var behind=0;var pressure=0.0;var defence=holding_power(e,n,-1,start)
  for ally in origin_links:
   if ally!=n and Batteries.infantry(e,ally) and e.state.units[ally].morale!="routed" and e.distance(start,int(origin_links[ally].pos))<=2:defence+=holding_power(e,ally,-1,int(origin_links[ally].pos))
  for j in threats:
   if e.headquarters(j) or e.artillery(j) or float(e.state.units[j].strength)<float(e.state.units[j].initial_strength)*0.35:continue
   var pos=e.unit_cell(e.state.units[j])
   if e.distance(start,pos)>4:continue
   nearby+=1
   pressure+=e.attack_power_against(j,n)
   if absi(e.cell(pos).y-rear)<absi(e.cell(start).y-rear):behind+=1
  if nearby<2 or behind==0 or pressure<defence*1.15 or safe_exits(e,n,start)>3 or Prepared.projected_exits(e,self,n,start)>1:continue
  flank_alerts[n]=true;corridor_alerts[n]=true
 risks.clear()

func needs_withdrawal(e,n: int,pos: int) -> bool:
 if flank_alerts.has(n) and Prepared.projected_exits(e,self,n,pos)<=1:return true
 return super.needs_withdrawal(e,n,pos)
