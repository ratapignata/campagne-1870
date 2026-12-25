extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Global=preload("res://war_engine/ai/french_encirclement_v93.gd")

static func context(e) -> Dictionary:
 var wood={};var anchor=-1
 for point in e.objective_definitions():
  if str(point.id)=="niederwald":anchor=e.objective_cell(point)
 if anchor<0 or e.pack.map.tiles[anchor]!="forest":return {"cells":wood,"anchor":anchor,"guns":{}}
 var queue=[anchor];wood[anchor]=true;var head=0
 while head<queue.size():
  var at=int(queue[head]);head+=1
  for next in e.neighbours(at):
   if not wood.has(next) and e.pack.map.tiles[next]=="forest":wood[next]=true;queue.append(next)
 return {"cells":wood,"anchor":anchor,"guns":{}}

static func belongs(e,n: int,c: Dictionary) -> bool:
 return Infantry.infantry(e,n) and c.cells.has(e.unit_cell(e.state.units[n]))

# Potential fire from observed guns after deployment. The real LOS geometry,
# terrain and friendly-overhead rules are reused, not a new artillery range.
static func gun_exposure(e,d,n: int,at: int,c: Dictionary) -> float:
 var key=str(n)+":"+str(at)
 if c.guns.has(key):return float(c.guns[key])
 var u=e.state.units[n];var old=u.cell.duplicate();var occupancy=e.planning_occupants.duplicate();var dug=bool(u.entrenched)
 if at!=e.unit_cell(u):
  var cell=e.cell(at);e.set_planning_cell(n,[cell.x,cell.y]);u.entrenched=false
 var result=0.0
 for j in d.threats:
  if not e.artillery(j) or e.state.units[j].morale=="routed":continue
  if e.distance(e.unit_cell(e.state.units[j]),at)>int(e.weapon(j).range):continue
  if e.line_status(e.unit_cell(e.state.units[j]),at)=="ok":result+=Fire.expected_loss(e,j,n)
 e.set_planning_cell(n,old);u.entrenched=dug;e.planning_occupants=occupancy
 c.guns[key]=result;return result

static func imminent(e,d,n: int) -> bool:
 var u=e.state.units[n];var r=Global.report(e,d,n,e.unit_cell(u))
 return r.danger or d.needs_withdrawal(e,n,e.unit_cell(u))

static func hold(e,d,n: int,c: Dictionary) -> bool:
 if not belongs(e,n,c):return false
 var u=e.state.units[n];var at=e.unit_cell(u)
 return u.morale!="routed" and u.get("command_ok",true) and u.get("supply_ok",true) and not u.get("encircled",false) and not imminent(e,d,n) and gun_exposure(e,d,n,at,c)==0.0

static func fresh_links(e,n: int,at: int) -> Dictionary:
 var old=e.state.units[n].cell.duplicate();var occupancy=e.planning_occupants.duplicate();var cell=e.cell(at)
 e.set_planning_cell(n,[cell.x,cell.y]);var links=Support.strict_report(e,n,Support.strict_networks(e,0))
 e.set_planning_cell(n,old);e.planning_occupants=occupancy;return links

static func fortify(e,d,c: Dictionary) -> Dictionary:
 for n in d.origin_links:
  if not e.can_act(n) or not hold(e,d,n,c):continue
  var u=e.state.units[n]
  if u.entrenched:continue
  if e.formation(n)=="column" and e.formation_status(n,"line")=="ok":return {"kind":"formation","unit":u.id,"formation":"line","v94_wood_prepare":true}
  if e.entrench_status(n)=="ok":return {"kind":"entrench","unit":u.id,"v94_wood_fortify":true}
 return {}

static func reposition(e,d,c: Dictionary,only: int=-1) -> Dictionary:
 if c.cells.is_empty():return {}
 var best={};var value=-INF
 for n in d.origin_links:
  if only>=0 and n!=only or not Infantry.infantry(e,n) or not e.can_act(n):continue
  var u=e.state.units[n];var start=e.unit_cell(u);var inside=c.cells.has(start)
  if u.morale=="routed" or not inside and (e.distance(start,int(c.anchor))>3 or not e.objective_at(start).is_empty() or d.garrisons.has(n) or d.supply_guards.has(n) or d.battery_screens.has(n)):continue
  var exposure=gun_exposure(e,d,n,start,c);var alarm=imminent(e,d,n)
  if inside and exposure==0.0 and not alarm:continue
  if not inside and not Fire.targets(e,n).is_empty():continue
  var reach=e.reach(n);var ranked=[];var before=Global.report(e,d,n,start)
  for at in reach.costs:
   if at==start or not c.cells.has(at) or e.unit_at(at)>=0 or d.enemy_distance(e,at)<=1:continue
   var after=Global.report(e,d,n,at)
   if after.exits<2 or after.pressure>before.pressure and inside:continue
   var links=Support.strict_report(e,n,d.networks,at)
   if links.encircled or not links.supply_ok or u.get("command_ok",true) and not links.command_ok:continue
   var incoming=gun_exposure(e,d,n,at,c)
   if inside and exposure>0 and incoming>=exposure:continue
   if inside and exposure==0 and after.exits<=before.exits and after.projected<=before.projected:continue
   var score=300.0-incoming*8.0-float(reach.costs[at])*10.0-float(e.distance(at,int(c.anchor)))*6.0+float(mini(4,after.exits))*20.0
   if incoming==0.0:score+=200.0
   if int(u.ap)-int(reach.costs[at])>=int(e.pack.rules.entrenchment.ap):score+=70.0
   if int(u.ap)-int(reach.costs[at])>=int(e.weapon(n).ap):score+=30.0
   ranked.append({"at":at,"score":score})
  ranked.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.at<b.at)
  for target in ranked.slice(0,4):
   var links=fresh_links(e,n,int(target.at))
   if links.encircled or not links.supply_ok or u.get("command_ok",true) and not links.command_ok:continue
   if float(target.score)>value:
    value=float(target.score);best=Sector.move_order(e,n,int(target.at),reach);best.v94_wood_cover=true
   break
 return best

static func permits(e,d,n: int,a: Dictionary,c: Dictionary) -> bool:
 if not belongs(e,n,c) or a.kind not in ["move","assault"]:return true
 var at=int(a.path[-1]) if a.kind=="move" else e.unit_cell(e.state.units[e.unit_index(a.target)])
 if not c.cells.has(at):return a.kind=="move" and imminent(e,d,n)
 # Do not abandon fieldworks for another forest cell with the same exposure.
 if a.kind=="move" and hold(e,d,n,c) and not a.get("v94_wood_cover",false):return false
 return true
