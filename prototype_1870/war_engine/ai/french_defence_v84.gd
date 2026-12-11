extends "res://war_engine/ai/french_defence_v83.gd"
const Fire84=preload("res://war_engine/ai/french_fire_plan.gd")

func anchor(e,n: int) -> int:
 var start=int(origin_links[n].pos);var best=-1;var value=-INF
 for point in goals:
  if e.objective_owner(point)!=int(e.state.side):continue
  var pos=e.objective_cell(point);var score=float(point.points)*8.0-float(e.distance(start,pos))*4.0
  if score>value:value=score;best=pos
 return best if best>=0 else goal(n)

func incoming(e,n: int) -> float:
 var total=0.0;var pos=e.unit_cell(e.state.units[n])
 for j in threats:
  var foe=e.state.units[j];var w=e.weapon(j)
  if not bool(w.get("can_fire",true)) or e.artillery(j) and not foe.deployed:continue
  if e.distance(e.unit_cell(foe),pos)>int(w.range) or e.line_status(e.unit_cell(foe),pos)!="ok":continue
  total+=Fire84.expected_loss(e,j,n)*maxi(1,e.action_budget(foe)/maxi(1,int(w.ap)))
 return total

func prepare(e,links: Dictionary={}):
 super.prepare(e,links)
 # The old nearest/worn defender must not be sent straight back after a
 # paid relief. A healthy nearby formation gets the vacant Wœrth mission.
 for point in goals:
  if str(point.id)!="elsasshausen" or e.objective_owner(point)!=int(e.state.side):continue
  var at=e.objective_cell(point)
  if e.unit_at(at)>=0:continue
  var chosen=-1;var value=-INF
  for n in origin_links:
   var u=e.state.units[n];var start=e.unit_cell(u)
   if not Batteries.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or float(u.strength)<1000.0:continue
   if not u.get("command_ok",true) or not u.get("supply_ok",true) or not e.objective_at(start).is_empty() or e.distance(start,at)>3:continue
   if battery_screens.has(n) or supply_guards.has(n):continue
   var score=float(u.strength)-float(e.distance(start,at))*180.0-float(u.casualties)*0.2
   if score>value:value=score;chosen=n
  if chosen>=0:
   for n in garrisons.keys():
    if int(garrisons[n])==at:garrisons.erase(n)
   garrisons[chosen]=at;assignments[chosen]=at;reserves[chosen]=false

func shielded(e,n: int,pos: int) -> bool:
 var nearest_foe=-1;var gap=10000
 for j in threats:
  if e.headquarters(j) or e.artillery(j):continue
  var dist=e.distance(pos,e.unit_cell(e.state.units[j]))
  if dist<gap:gap=dist;nearest_foe=j
 if nearest_foe<0:return true
 var enemy=e.unit_cell(e.state.units[nearest_foe])
 for ally in origin_links:
  var u=e.state.units[ally]
  if not Batteries.infantry(e,ally) or u.morale=="routed" or float(u.strength)<500.0:continue
  var at=int(origin_links[ally].pos)
  if e.distance(pos,at)<=3 and e.distance(at,enemy)<gap:return true
 return false

func battery_exposed(e,n: int,pos: int) -> bool:
 if super.battery_exposed(e,n,pos):return true
 if not origin_links.has(n) or int(origin_links[n].pos)==pos:return false
 # A distant gun must still be able to stage toward its infantry. Require
 # the screen at the firing line, not before it has reached its own range.
 if enemy_distance(e,pos)>int(e.weapon(n).range):return false
 # A projected gun move cannot advance beyond its infantry merely because
 # it opens a firing lane. A safe current firing position is still retained.
 return enemy_distance(e,pos)<enemy_distance(e,int(origin_links[n].pos)) and not shielded(e,n,pos)

