extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")

static func infantry(e,n: int) -> bool:
 # The screen selector excludes formations below 35% strength. Extraction
 # and regrouping must also protect those badly depleted survivors.
 return e.alive(n) and not e.artillery(n) and not e.cavalry(n) and not e.headquarters(n)

# Private observation forecasts only. Native costs, ZOC and isolation are not
# changed. Enemy activation budgets are integer quarters, never UI PA values.
static func prepare(e,d):
 if d.networks.is_empty():return
 var source=e.pack.rules.support.supply_sources[int(e.state.side)][0]
 d.rally88=e.index(Vector2i(int(source[0]),int(source[1])))
 var relevant=[]
 for j in d.threats:
  if e.artillery(j) or e.headquarters(j):continue
  var close=false
  for n in d.origin_links:
   if infantry(e,n) and e.distance(e.unit_cell(e.state.units[j]),int(d.origin_links[n].pos))<=5:close=true;break
  if close:relevant.append(j)
 for j in relevant:
  var foe=e.state.units[j];var ap=int(foe.ap);var done=bool(foe.done);var side=e.state.side;var halt=bool(foe.get("river_halt",false));var had_halt=foe.has("river_halt")
  foe.ap=e.action_budget(foe);foe.done=false;foe.river_halt=false;e.state.side=int(foe.side)
  d.mobility88[j]=e.reach(j).costs
  foe.ap=ap;foe.done=done;foe.river_halt=halt;e.state.side=side
  if not had_halt:foe.erase("river_halt")
 for n in d.origin_links:
  if not infantry(e,n) or e.state.units[n].morale=="routed":continue
  var u=e.state.units[n];var pos=int(d.origin_links[n].pos)
  if not u.get("command_ok",true) and not u.get("supply_ok",true):
   var point=e.objective_at(pos)
   # Preserve the existing first-count guard for a prepared major point
   # whose supposed encirclement has no observed supporting evidence.
   if not point.is_empty() and int(point.points)>=3 and u.get("entrenched",false) and int(u.get("isolation_turns",0))<2 and not u.get("encircled",false) and d.enemy_distance(e,pos)>5:continue
   d.alerts88[n]=true;continue
  var near=0;var flank=0
  for j in relevant:
   var at=e.unit_cell(e.state.units[j])
   if e.distance(pos,at)>5:continue
   near+=1
   # The real supply entry, not an arbitrary rear map row, defines a flank.
   if e.distance(at,d.rally88)<e.distance(pos,d.rally88)-1:flank+=1
  if near<2 or flank==0:continue
  var exits=[];var threatened=0
  for next in e.neighbours(pos):
   var occupant=e.unit_at(next)
   if occupant>=0 and int(e.state.units[occupant].side)!=int(e.state.side):continue
   if d.blockers.has(next) or not d.networks.supply.has(next) or e.step_cost(n,pos,next)<0:continue
   exits.append(next)
   var danger=false
   for j in relevant:
    if d.mobility88[j].has(next):danger=true;break
    for adj in e.neighbours(next):
     if d.mobility88[j].has(adj):danger=true;break
    if danger:break
   if danger:threatened+=1
  # Reachable enemy cells are alternatives, not simultaneous enemy units.
  # Only an already narrowed route and an observed flank release a post.
  if exits.size()<=2 and threatened==exits.size() and (flank>=2 or not u.get("supply_ok",true) or not u.get("command_ok",true)):
   d.alerts88[n]=true
 for n in d.alerts88:d.corridor_alerts[n]=true
 d.risks.clear()

static func route_field(e,d,n: int) -> Dictionary:
 var key=str(e.state.units[n].weapon)+":"+str(e.formation(n))
 if d.routes88.has(key):return d.routes88[key]
 var field={};var queue=[];var head=0
 # Several native sources are supported, even though this scenario has one.
 for c in e.pack.rules.support.supply_sources[int(e.state.side)]:
  var pos=e.index(Vector2i(int(c[0]),int(c[1])));var occupant=e.unit_at(pos)
  if pos>=0 and e.cost(pos)>=0 and (occupant<0 or int(e.state.units[occupant].side)==int(e.state.side)):field[pos]=0;queue.append(pos)
 while head<queue.size():
  var current=int(queue[head]);head+=1
  for next in e.neighbours(current):
   var occupant=e.unit_at(next)
   if occupant>=0 and int(e.state.units[occupant].side)!=int(e.state.side):continue
   var step=e.step_cost(n,next,current)
   if step<0:continue
   # Ordinary movement can cross contested ground. Prefer the existing safe
   # corridor, but do not require instant reconnection at every paid step.
   var cost=int(field[current])+step+(e.action_budget(e.state.units[n]) if d.blockers.has(next) else 0)
   if not field.has(next) or cost<int(field[next]):field[next]=cost;queue.append(next)
 d.routes88[key]=field
 return field

static func escape(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.alerts88:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.can_act(n) or u.morale=="routed":continue
  var field=route_field(e,d,n)
  if not field.has(start):continue
  var reach=e.reach(n);var before=d.encirclement_risk(e,n,start)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or not field.has(cell) or int(field[cell])>=int(field[start]):continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if links.encircled and not u.get("encircled",false):continue
   if d.origin_links[n].supply_ok and not links.supply_ok or d.origin_links[n].command_ok and not links.command_ok:continue
   var risk=d.encirclement_risk(e,n,cell)
   if risk>before+0.01:continue
   # Do not trade a viable strongpoint for an exposed step toward the source.
   if u.get("command_ok",true) and u.get("supply_ok",true) and d.enemy_distance(e,cell)<=1:continue
   var progress=int(field[start])-int(field[cell]);var score=600.0+float(progress)*12.0-float(reach.costs[cell])*8.0+(before-risk)*30.0
   score+=float(int(links.command_ok)+int(links.supply_ok))*70.0+float(u.get("isolation_turns",0))*100.0
   score+=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*50.0
   if int(u.ap)-int(reach.costs[cell])>=int(e.weapon(n).ap):score+=45.0
   if score>value:value=score;best=Sector.move_order(e,n,cell,reach);best.v88_escape=true
 return best

static func regroup(e,d) -> Dictionary:
 if int(e.state.turn)<13 or d.rally88<0 or d.enemy_distance(e,d.rally88)<=3:return {}
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not infantry(e,n) or not e.can_act(n) or u.morale=="routed" or not e.objective_at(start).is_empty():continue
  if float(u.strength)>float(u.initial_strength)*0.4 or e.distance(start,d.rally88)<=3:continue
  if not load("res://war_engine/ai/french_fire_plan.gd").targets(e,n).is_empty():continue
  var field=route_field(e,d,n)
  if not field.has(start):continue
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or cell==d.rally88 or e.unit_at(cell)>=0 or not field.has(cell) or int(field[cell])>=int(field[start]) or d.enemy_distance(e,cell)<=2:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if not links.supply_ok or links.encircled:continue
   var score=float(int(field[start])-int(field[cell]))*10.0-float(reach.costs[cell])*4.0
   if score>value:value=score;best=Sector.move_order(e,n,cell,reach);best.v88_regroup=true
 return best

static func headquarters(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.headquarters(n) or not e.can_act(n) or u.morale!="stable":continue
  var members=[];var served=0
  for ally in d.origin_links:
   if infantry(e,ally) and e.state.units[ally].morale!="routed" and str(e.state.units[ally].command_group)==str(u.command_group):
    members.append(ally)
    if d.origin_links[ally].command_ok:served+=1
  if members.size()-served<2:continue
  var reach=e.reach(n);var candidates=[]
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or e.distance(start,cell)>3 or d.enemy_distance(e,cell)<4:continue
   var nearby=0
   for ally in members:
    if e.distance(cell,int(d.origin_links[ally].pos))<=int(e.pack.rules.support.command_radius):nearby+=1
   if nearby>served:candidates.append({"cell":cell,"gain":nearby-served,"cost":reach.costs[cell]})
  candidates.sort_custom(func(a,b):return int(a.gain)>int(b.gain) if int(a.gain)!=int(b.gain) else int(a.cost)<int(b.cost))
  for candidate in candidates.slice(0,4):
   var cell=int(candidate.cell);var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y]);var net=Support.strict_networks(e,int(e.state.side));var links=Support.strict_report(e,n,net);var connected=0
   for ally in members:
    if Support.strict_report(e,ally,net).command_ok:connected+=1
   e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
   if connected<=served or not links.supply_ok or links.encircled:continue
   var order=Sector.move_order(e,n,cell,reach)
   if load("res://war_engine/ai/french_prepared_defence.gd").headquarters_exposure(e,d,n,order.path)<0:continue
   var score=float(connected-served)*100.0-float(reach.costs[cell])*10.0
   if score>value:value=score;best=order;best.v88_group_hq=true
 return best
