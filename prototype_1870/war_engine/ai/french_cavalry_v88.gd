extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")

static func stage(e,d) -> Dictionary:
 var anchors=[]
 for j in d.threats:
  if e.artillery(j) and not e.state.units[j].deployed:anchors.append({"pos":e.unit_cell(e.state.units[j]),"battery":true})
 if anchors.is_empty():
  for point in d.goals:
   if str(point.id)=="niederwald" and e.objective_owner(point)==int(e.state.side):anchors.append({"pos":e.objective_cell(point),"battery":false})
 var best={};var value=-INF
 for target in anchors:
  var candidates=[]
  for n in d.origin_links:
   var u=e.state.units[n];var at=e.unit_cell(u)
   if e.cavalry(n) and u.morale=="stable" and u.get("command_ok",true) and u.get("supply_ok",true) and e.objective_at(at).is_empty():candidates.append(n)
  candidates.sort_custom(func(a,b):return e.distance(int(d.origin_links[a].pos),int(target.pos))<e.distance(int(d.origin_links[b].pos),int(target.pos)))
  # Only two mobile reserves per observed axis, not every mounted regiment.
  for n in candidates.slice(0,2):
   var u=e.state.units[n];var start=e.unit_cell(u)
   if not e.can_act(n) or int(u.ap)<e.assault_cost(n) or d.needs_withdrawal(e,n,start):continue
   var before=e.distance(start,int(target.pos));var desired=3 if target.battery else 2
   if before<=desired:continue
   var reach=e.reach(n)
   for cell in reach.costs:
    var gap=e.distance(cell,int(target.pos))
    if cell==start or e.unit_at(cell)>=0 or not e.objective_at(cell).is_empty() or e.pack.map.tiles[cell] not in ["plain","cultivated"]:continue
    if gap<desired or gap>=before or d.enemy_distance(e,cell)<=2 or d.safe_exits(e,n,cell)<2:continue
    var links=Support.strict_report(e,n,d.networks,cell)
    if not links.command_ok or not links.supply_ok or links.encircled:continue
    var old=u.cell.duplicate();var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y]);var incoming=Fire.incoming_fire(e,n);e.set_planning_cell(n,old)
    if incoming>float(u.strength)*0.25:continue
    var score=float(before-gap)*30.0-float(reach.costs[cell])*6.0-absf(float(gap-desired))*10.0
    if target.battery:score+=60.0
    if score>value:value=score;best=Sector.move_order(e,n,cell,reach);best.v88_cavalry_stage=true
 return best
