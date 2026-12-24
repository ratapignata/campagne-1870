extends RefCounted
# French Hard only. Forecasts use observed enemies, native terrain/AP and
# existing retreat networks. They never add a ZOC or change a combat rule.
const Infantry=preload("res://war_engine/ai/french_batteries.gd")
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")

static func combat_unit(e,n: int) -> bool:
 return n>=0 and int(e.state.units[n].side)==0 and not e.artillery(n) and not e.headquarters(n) and e.state.units[n].morale!="routed"

static func report(e,d,n: int,pos: int) -> Dictionary:
 var key=str(n)+":"+str(pos)
 if d.forecasts93.has(key):return d.forecasts93[key]
 var u=e.state.units[n];var rear=int(e.pack.rules.support.rear_rows[0]);var pressure=0.0;var count=0;var behind=0;var friends=0;var nearest=100
 var old=u.cell.duplicate();var origin=e.unit_cell(u);var dug=bool(u.get("entrenched",false));var occupancy=e.planning_occupants.duplicate()
 var snapshot_origin=int(d.origin_links[n].pos) if d.origin_links.has(n) else origin
 if pos!=origin:
  var at=e.cell(pos);e.set_planning_cell(n,[at.x,at.y]);u.entrenched=false
 var defence=d.holding_power(e,n,-1,pos)
 for ally in d.origin_links:
  if ally==n or not Infantry.infantry(e,ally) or e.state.units[ally].morale=="routed":continue
  var at=e.unit_cell(e.state.units[ally]);var gap=e.distance(pos,at);nearest=mini(nearest,gap)
  if gap<=2:friends+=1;defence+=d.holding_power(e,ally,-1,at)
 for j in d.threats:
  if e.artillery(j) or e.headquarters(j) or e.state.units[j].morale=="routed":continue
  var at=e.unit_cell(e.state.units[j])
  if e.distance(pos,at)>4:continue
  count+=1;pressure+=e.attack_power_against(j,n)
  if absi(e.cell(at).y-rear)<absi(e.cell(pos).y-rear):behind+=1
 # Friends can be traversed by native movement. Do not mistake a supported
 # woodland line for a pocket merely because adjacent stopping cells are full.
 var exits=0;var projected=0
 for next in e.neighbours(pos):
  if e.step_cost(n,pos,next)<0:continue
  var occupant=e.unit_at(next)
  if occupant>=0 and int(e.state.units[occupant].side)!=int(u.side):continue
  if not d.blockers.has(next) and d.networks.get("escape",{}).has(next):exits+=1
  if not d.blockers.has(next) and d.projected_escape.has(next):projected+=1
 var real_cut=pos==snapshot_origin and (u.get("encircled",false) or not u.get("command_ok",true) and not u.get("supply_ok",true))
 var unsupported=nearest>3
 var pincer=count>=2 and behind>0 and pressure>=defence*0.9
 var point=e.objective_at(pos)
 if not point.is_empty() and int(point.points)>=3 and int(u.get("isolation_turns",0))<2 and not u.get("encircled",false) and not pincer:real_cut=false
 var covered=e.pack.map.tiles[pos] in ["forest","village"]
 var detached=unsupported and (not covered or projected<=2)
 var danger=real_cut or pincer and ((exits<=3 and projected<=2) or detached)
 # Preserve V85's healthy major strongpoint while real links and multiple
 # corridors still work. A lost link, attrition or narrowing corridor releases
 # it; a pessimistic combined movement envelope alone is not an evacuation.
 var healthy_major=not point.is_empty() and int(point.points)>=3 and pos==snapshot_origin and u.morale=="stable" and dug and u.get("command_ok",true) and u.get("supply_ok",true) and not u.get("encircled",false) and float(u.get("casualties",0))<float(u.initial_strength)*float(e.pack.rules.morale.major_losses)
 if healthy_major and exits>=2:danger=false
 var value={"danger":danger,"cut":real_cut,"foes":count,"behind":behind,"friends":friends,"nearest":nearest,"pressure":pressure,"defence":defence,"exits":exits,"projected":projected,"unsupported":unsupported}
 e.set_planning_cell(n,old);u.entrenched=dug;e.planning_occupants=occupancy
 d.forecasts93[key]=value
 return value

static func permits(e,d,n: int,action: Dictionary) -> bool:
 if not e.strict_links() or not combat_unit(e,n) or action.kind not in ["move","assault"]:return true
 var start=e.unit_cell(e.state.units[n]);var at=int(action.path[-1]) if action.kind=="move" else e.unit_cell(e.state.units[e.unit_index(action.target)])
 var before=report(e,d,n,start);var after=report(e,d,n,at)
 if not after.danger:
  # A forest/village sortie must not expose an unsupported regiment to an
  # observed superior group, even before that group reaches its rear.
  if Infantry.infantry(e,n) and e.pack.map.tiles[start] in ["forest","village"] and e.pack.map.tiles[at] not in ["forest","village"] and after.foes>=2 and after.friends==0 and after.pressure>after.defence:return false
  return true
 if action.kind=="assault":return false
 # A paid improving evacuation must remain possible when no perfect square
 # exists. Do not require another regiment within four hexes of the outpost.
 return before.danger and (after.exits>before.exits or after.projected>before.projected or after.nearest<before.nearest) and after.pressure<=before.pressure and not after.cut

static func retreat(e,d,only: int=-1) -> Dictionary:
 var candidates=[]
 for n in d.origin_links:
  if only>=0 and n!=only or not combat_unit(e,n) or not e.can_act(n):continue
  var at=e.unit_cell(e.state.units[n]);var r=report(e,d,n,at)
  if r.danger:candidates.append({"n":n,"priority":int(r.cut)*100+int(r.unsupported)*20+int(e.state.units[n].get("isolation_turns",0))*20-r.exits})
 candidates.sort_custom(func(a,b):return a.priority>b.priority if a.priority!=b.priority else a.n<b.n)
 for candidate in candidates:
  var n=int(candidate.n);var u=e.state.units[n];var start=e.unit_cell(u);var before=report(e,d,n,start);var reach=e.reach(n);var ranked=[]
  for at in reach.costs:
   if at==start or e.unit_at(at)>=0 or d.enemy_distance(e,at)<=1:continue
   var after=report(e,d,n,at)
   if after.foes>before.foes or after.pressure>before.pressure or after.exits<2:continue
   if after.danger and after.nearest>=before.nearest and after.projected<=before.projected and after.exits<=before.exits:continue
   var link=Support.strict_report(e,n,d.networks,at)
   if link.encircled or not link.supply_ok or u.get("command_ok",true) and not link.command_ok:continue
   var cover=1.0-float(e.pack.terrains[e.pack.map.tiles[at]].fire_received)
   var score=cover*120.0-float(reach.costs[at])*10.0-float(mini(12,after.nearest))*15.0+float(mini(3,after.exits))*20.0
   # Retain V85/V88's local wooded second line when it genuinely opens more
   # native exits. Residual forecast pressure is preferable to discarding
   # usable cover merely for an empty, still-exposed plain square.
   if e.pack.map.tiles[at] in ["forest","village"] and e.distance(start,at)<=2 and after.exits>before.exits:score+=80.0
   if not after.danger:score+=120.0
   if int(u.ap)-int(reach.costs[at])>=int(e.weapon(n).ap):score+=50.0
   # Retain useful local depth near held objectives; no fixed turn or map edge.
   var anchor=d.anchor(e,n)
   if anchor>=0:score-=float(e.distance(at,anchor))*12.0
   ranked.append({"at":at,"score":score})
  ranked.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.at<b.at)
  for destination in ranked.slice(0,8):
   var at=int(destination.at);var old=u.cell.duplicate();var c=e.cell(at);e.set_planning_cell(n,[c.x,c.y])
   var link=Support.strict_report(e,n,Support.strict_networks(e,0));e.set_planning_cell(n,old)
   if not link.supply_ok or link.encircled or u.get("command_ok",true) and not link.command_ok:continue
   var action=Sector.move_order(e,n,at,reach);action.v93_anticipatory_retreat=true;return action
 return {}
