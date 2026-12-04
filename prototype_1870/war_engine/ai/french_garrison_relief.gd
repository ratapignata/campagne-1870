extends RefCounted
# Replace an exhausted infantry garrison with a fresh nearby reserve.
# Both moves are ordinary paid native orders, recovered from the visible board
# rather than an unsaved private continuation or a change to the scenario.
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Prepared=preload("res://war_engine/ai/v75_normal_french_prepared_defence.gd")

static func small_or_worn(u: Dictionary,rules: Dictionary) -> bool:
 return float(u.strength)<1000.0 or float(u.casualties)>=float(u.initial_strength)*float(rules.morale.major_losses) or str(u.morale)=="shaken"

static func infantry_view(u: Dictionary,pack: Dictionary) -> bool:
 var w=pack.weapons[u.weapon]
 return str(w.get("unit_type","")) not in ["hq","cavalry"] and not bool(w.get("requires_deployment",false))

static func possible(view: Dictionary) -> bool:
 # Cheap eligibility test avoids preparing a second plan on every ordinary
 # V75 activation. Full hex distance, routes and links are checked below.
 for objective in view.pack.objectives:
  if int(view.state.objective_owners.get(str(objective.id),-1))!=0:continue
  var old={};var vacant=true;var nearby=false
  for u in view.state.units:
   if float(u.strength)<=0:continue
   if int(u.cell[0])==int(objective.cell[0]) and int(u.cell[1])==int(objective.cell[1]):old=u;vacant=false
   if int(u.side)==0 and infantry_view(u,view.pack) and small_or_worn(u,view.pack.rules) and absi(int(u.cell[0])-int(objective.cell[0]))<=2 and absi(int(u.cell[1])-int(objective.cell[1]))<=2:nearby=true
  if not vacant and (int(old.side)!=0 or not infantry_view(old,view.pack) or not small_or_worn(old,view.pack.rules) or int(old.ap)<=0 or old.done or old.morale=="routed"):continue
  if vacant and not nearby:continue
  for u in view.state.units:
   if int(u.side)!=0 or not infantry_view(u,view.pack) or float(u.strength)<1000.0 or str(u.morale)!="stable" or int(u.ap)<=int(view.pack.rules.entrenchment.ap) or u.done:continue
   if not u.get("command_ok",true) or not u.get("supply_ok",true):continue
   if absi(int(u.cell[0])-int(objective.cell[0]))<=3 and absi(int(u.cell[1])-int(objective.cell[1]))<=3:return true
 return false

static func exhausted(e,n: int) -> bool:
 return Infantry.infantry(e,n) and e.alive(n) and small_or_worn(e.state.units[n],e.pack.rules)

static func reserve(e,d,goal: int,old: int=-1) -> Dictionary:
 var best={};var value=-INF;var saved=0
 if old>=0:
  if not d.origin_links[old].supply_ok:return {}
  saved=e.state.units[old].strength;e.state.units[old].strength=0;e.planning_occupants.erase(goal)
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if n==old or not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or e.formation(n)=="column":continue
  if old>=0 and d.origin_links[old].get("unknown_command",false) and str(u.get("command_group",""))==str(e.state.units[old].get("command_group","")):continue
  if old>=0 and float(u.strength)<float(saved)*1.5:continue
  if float(u.strength)<maxf(1000.0,float(u.initial_strength)*(1.0-float(e.pack.rules.morale.major_losses))) or not u.get("command_ok",true) or not u.get("supply_ok",true):continue
  if not e.objective_at(start).is_empty() or e.distance(start,goal)>3:continue
  if d.battery_screens.has(n) and e.distance(goal,int(d.battery_screens[n]))>1:continue
  var reach=e.reach(n)
  if not reach.costs.has(goal) or int(u.ap)-int(reach.costs[goal])<int(e.pack.rules.entrenchment.ap):continue
  var cell=e.cell(goal);e.set_planning_cell(n,[cell.x,cell.y])
  var links=Support.strict_report(e,n,Support.strict_networks(e,int(e.state.side)))
  e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
  if not links.command_ok or not links.supply_ok or links.encircled:continue
  var score=float(u.strength)-float(reach.costs[goal])*40.0
  if u.get("entrenched",false):score-=300.0
  if score>value:value=score;best=Sector.move_order(e,n,goal,reach)
 if old>=0:e.state.units[old].strength=saved;e.planning_occupants[goal]=old
 return best

static func choose(e,d) -> Dictionary:
 var best={};var value=-INF
 for objective in d.goals:
  var goal=e.objective_cell(objective)
  if int(e.state.objective_owners.get(str(objective.id),-1))!=int(e.state.side):continue
  var old=e.unit_at(goal);var candidate={}
  if old<0:
   # An exhausted former defender next to its now-vacant objective is also
   # visible after saving/reloading between the two normal moves.
   var former=false
   for n in d.origin_links:
    if exhausted(e,n) and d.origin_links[n].supply_ok and e.distance(e.unit_cell(e.state.units[n]),goal)<=2:former=true;break
   if former:candidate=reserve(e,d,goal)
  elif int(e.state.units[old].side)==int(e.state.side) and exhausted(e,old) and e.can_act(old):
   var replacement=reserve(e,d,goal,old)
   if replacement.is_empty():continue
   var reach=e.reach(old);var retreat={};var safety=-INF
   for cell in reach.costs:
    if cell==goal or e.unit_at(cell)>=0 or e.distance(goal,cell)>2 or cell in replacement.path or not e.objective_at(cell).is_empty():continue
    if d.enemy_distance(e,cell)<=1 or Prepared.assault_danger(e,d,cell):continue
    var links=Support.strict_report(e,old,d.networks,cell)
    if not links.command_ok or not links.supply_ok or links.encircled:continue
    var cover=float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received)
    var score=-cover*100.0-float(reach.costs[cell])*10.0+float(mini(6,d.enemy_distance(e,cell)))*20.0
    if score>safety:safety=score;retreat=Sector.move_order(e,old,cell,reach)
   candidate=retreat
  if not candidate.is_empty():
   var score=float(objective.points)*1000.0
   if old<0:score+=100.0
   if score>value:value=score;best=candidate
 return best
