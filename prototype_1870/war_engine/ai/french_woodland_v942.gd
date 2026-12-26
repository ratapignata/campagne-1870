extends RefCounted
const Wood=preload("res://war_engine/ai/french_woodland_v94.gd")
const Positions=preload("res://war_engine/ai/french_positions.gd")

# Recruit only the infantry in the short eastern strip by Albrechtshäuser.
# The scenario deployment, cavalry, batteries and central garrisons are intact.
static func eastern_strip(e,n: int,c: Dictionary) -> bool:
 if c.cells.is_empty() or not Wood.Infantry.infantry(e,n):return false
 var start=e.unit_cell(e.state.units[n]);var village=-1
 if c.cells.has(start):return false
 for label in e.pack.map.get("labels",[]):
  if str(label.get("text","")).begins_with("Albrecht"):
   village=e.index(Vector2i(int(label.cell[0]),int(label.cell[1])));break
 if village<0 or e.cell(start).x<=e.cell(int(c.anchor)).x or e.distance(start,village)>3:return false
 var gap=100
 for at in c.cells:gap=mini(gap,e.distance(start,at))
 return gap<=2

static func enter(e,d,c: Dictionary,only: int=-1) -> Dictionary:
 var best={};var value=-INF;var lanes=Positions.battery_lanes(e)
 for n in d.origin_links:
  if only>=0 and n!=only or not e.can_act(n) or not eastern_strip(e,n,c):continue
  var u=e.state.units[n];var start=e.unit_cell(u)
  if u.morale!="stable" or u.entrenched or not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("encircled",false):continue
  if not e.objective_at(start).is_empty() or d.garrisons.has(n) or d.supply_guards.has(n) or d.battery_screens.has(n):continue
  # Actual emergencies retain the inherited retreat planner, not this staging.
  if Wood.imminent(e,d,n):continue
  var before=Wood.Global.report(e,d,n,start);var reach=e.reach(n);var ranked=[]
  var current_guns=Wood.gun_exposure(e,d,n,start,c)
  for at in reach.costs:
   if not c.cells.has(at) or e.unit_at(at)>=0 or d.enemy_distance(e,at)<=1:continue
   if not Positions.retains_lanes(e,n,at,lanes):continue
   var after=Wood.Global.report(e,d,n,at)
   if after.danger or after.exits<2 or after.projected<2 or after.pressure>before.pressure:continue
   var links=Wood.Support.strict_report(e,n,d.networks,at)
   if links.encircled or not links.command_ok or not links.supply_ok:continue
   var incoming=Wood.gun_exposure(e,d,n,at,c)
   if incoming>current_guns:continue
   var cost=int(reach.costs[at]);var ready=int(u.ap)-cost
   var score=300.0-float(cost)*12.0-incoming*8.0+float(mini(4,after.exits))*15.0
   # Prefer masked depth, then a short approach which can still dig this turn.
   if incoming==0.0:score+=200.0
   if ready>=int(e.pack.rules.entrenchment.ap):score+=80.0
   if ready>=int(e.pack.rules.entrenchment.ap)+int(e.pack.rules.formations.change_ap) and e.formation(n)=="column":score+=40.0
   score-=float(e.distance(at,int(c.anchor)))*4.0
   ranked.append({"at":at,"score":score})
  ranked.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.at<b.at)
  for target in ranked.slice(0,6):
   var links=Wood.fresh_links(e,n,int(target.at))
   if links.encircled or not links.command_ok or not links.supply_ok:continue
   if float(target.score)>value:
    value=float(target.score);best=Wood.Sector.move_order(e,n,int(target.at),reach);best.v942_eastern_wood=true
   break
 return best
