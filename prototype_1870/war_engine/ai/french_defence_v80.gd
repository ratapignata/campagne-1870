extends "res://war_engine/ai/french_defence.gd"
const Logistics80=preload("res://war_engine/ai/french_logistics_v80.gd")
var supply_guards: Dictionary={}
var supply_targets: Dictionary={}

func prepare(e,links: Dictionary={}):
 super.prepare(e,links)
 # A healthy local regiment, rather than a small battalion, is the first
 # candidate for the vacant three-star point. Actual other garrisons remain.
 for goal in goals:
  if int(goal.points)!=3 or e.objective_owner(goal)!=int(e.state.side):continue
  var anchor=e.objective_cell(goal);var occupant=e.unit_at(anchor);var chosen=-1;var value=-INF
  if occupant>=0 and Batteries.infantry(e,occupant):continue
  for n in origin_links:
   var u=e.state.units[n];var pos=e.unit_cell(u)
   if not Batteries.infantry(e,n) or u.morale!="stable" or float(u.strength)<1000 or not u.get("command_ok",true) or not u.get("supply_ok",true):continue
   if not e.objective_at(pos).is_empty() or e.distance(pos,anchor)>3 or battery_screens.has(n):continue
   var score=float(u.strength)-float(e.distance(pos,anchor))*200.0
   if score>value:value=score;chosen=n
  if chosen>=0:
   for n in garrisons.keys():
    if int(garrisons[n])==anchor and e.unit_cell(e.state.units[n])!=anchor:garrisons.erase(n)
   garrisons[chosen]=anchor;assignments[chosen]=anchor;reserves[chosen]=false
 Logistics80.assign(e,self)

func battery_exposed(e,n: int,pos: int) -> bool:
 if BatterySafety.assault_exposed(e,self,n,pos) or BatterySafety.lethal_fire(e,self,n,pos):return true
 # A possible rifle lane is not by itself a compulsory limbering order.
 # Use the native loss forecast and the existing 25% defensive risk bound.
 if not BatterySafety.smallarms_exposed(e,self,n,pos):return false
 var start=e.unit_cell(e.state.units[n]);var dug=bool(e.state.units[n].get("entrenched",false))
 if start!=pos:
  if e.unit_at(pos)>=0:return true
  var c=e.cell(pos);e.set_planning_cell(n,[c.x,c.y]);e.state.units[n].entrenched=false
 var incoming=0.0;var fire=load("res://war_engine/ai/french_fire_plan.gd")
 for j in threats:
  var foe=e.state.units[j];var weapon=e.weapon(j)
  if not bool(weapon.get("can_fire",true)) or e.artillery(j) and not foe.deployed:continue
  if e.distance(e.unit_cell(foe),pos)>int(weapon.range) or e.line_status(e.unit_cell(foe),pos)!="ok":continue
  # Count only volleys payable from the existing public activation budget;
  # enemy AP remain zero in the sanitized observation after this forecast.
  var salvos=maxi(1,e.action_budget(foe)/maxi(1,int(weapon.ap)))
  incoming+=fire.expected_loss(e,j,n)*salvos
 if start!=pos:e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
 e.state.units[n].entrenched=dug
 return incoming>=float(e.state.units[n].strength)*0.25

func target_value(e,n: int,j: int) -> float:
 var urgent=false
 for source in Logistics80.sources(e):
  if e.distance(source,e.unit_cell(e.state.units[j]))<=2:urgent=true;break
 return super.target_value(e,n,j)+(float(supply_targets.get(j,0.0)) if urgent else 0.0)
