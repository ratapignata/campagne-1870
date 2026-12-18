extends RefCounted
const Corridors=preload("res://war_engine/ai/french_corridors_v88.gd")
const Support=preload("res://war_engine/core/support.gd")
const Fire=preload("res://war_engine/ai/french_fire_plan.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")

static func prepare(e,d):
 for n in d.origin_links:
  var u=e.state.units[n];var start=int(d.origin_links[n].pos)
  if not Corridors.infantry(e,n) or u.morale=="routed":continue
  var warning=d.needs_withdrawal(e,n,start)
  if warning:d.withdraw90[n]=true
  # Native supply_interrupted remains latched through this activation,
  # unlike isolation_turns which resets immediately on reconnection. Use
  # only this own-unit information; no new persistent save field is needed.
  var regrouping=false
  if int(u.ap)<e.max_ap(n) and not u.get("entrenched",false):
   var near=0
   for foe in d.mobility88:
    if e.distance(start,e.unit_cell(e.state.units[foe]))<=int(e.weapon(n).range):near+=1
   regrouping=near>=2
  if not warning and int(u.get("isolation_turns",0))==0 and not u.get("supply_interrupted",false) and not regrouping:continue
  var field=Corridors.route_field(e,d,n)
  if not field.has(start):continue
  var best=-1;var score=-INF
  for ally in d.origin_links:
   var guard=e.state.units[ally];var at=int(d.origin_links[ally].pos)
   if ally==n or not Corridors.infantry(e,ally) or guard.morale!="stable" or e.distance(start,at)>int(e.weapon(ally).range):continue
   if not guard.get("command_ok",true) or not guard.get("supply_ok",true) or int(guard.get("isolation_turns",0))>0:continue
   if d.needs_withdrawal(e,ally,at) or not field.has(at) or int(field[at])>=int(field[start]):continue
   var value=float(guard.strength)*0.01-float(e.distance(start,at))*10.0
   if guard.get("entrenched",false):value+=20.0
   if value>score:score=value;best=ally
  if best>=0:d.screens90[best]=true
 # Shared, observation-only support footprints. Avoid rescanning every allied
 # regiment for every candidate hex in a full 95-unit battle.
 for ally in d.origin_links:
  if not Corridors.infantry(e,ally) or e.state.units[ally].morale!="stable" or d.withdraw90.has(ally):continue
  var at=int(d.origin_links[ally].pos);var cells={at:true}
  for near in e.neighbours(at):
   cells[near]=true
   for next in e.neighbours(near):cells[next]=true
  for cell in cells:
   if not d.support90.has(cell):d.support90[cell]={"count":0,"screen":false}
   d.support90[cell].count+=1
   if d.screens90.has(ally):d.support90[cell].screen=true

static func choose(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.withdraw90:
  if not e.can_act(n):continue
  var u=e.state.units[n];var start=e.unit_cell(u);var field=Corridors.route_field(e,d,n)
  if not field.has(start):continue
  var reach=e.reach(n);var before=d.encirclement_risk(e,n,start)
  for at in reach.costs:
   if at==start or e.unit_at(at)>=0 or not field.has(at) or int(field[at])>=int(field[start]):continue
   var entry=d.support90.get(at,{"count":0,"screen":false});var support=int(entry.count);var screen=bool(entry.screen)
   if support==0:continue
   var covered=e.pack.map.tiles[at] in ["forest","village"]
   if not covered and support<2 and not screen:continue
   var links=Support.strict_report(e,n,d.networks,at)
   if not links.command_ok or not links.supply_ok or links.encircled or d.safe_exits(e,n,at)<2:continue
   if d.enemy_distance(e,at)<=1 or d.encirclement_risk(e,n,at)>before:continue
   var threatened={}
   for j in d.mobility88:
    if e.distance(at,e.unit_cell(e.state.units[j]))>5:continue
    if d.mobility88[j].has(at):threatened[j]=true
    for near in e.neighbours(at):
     if d.mobility88[j].has(near):threatened[j]=true;break
   if threatened.size()>=2 and d.safe_exits(e,n,at)<3:continue
   var score=float(support)*55.0+(100.0 if screen else 0.0)+(80.0 if covered else 0.0)
   score+=minf(8.0,float(int(field[start])-int(field[at])))*10.0-float(reach.costs[at])*6.0
   if int(u.ap)-int(reach.costs[at])>=int(e.weapon(n).ap):score+=70.0
   if score>value:value=score;best=Sector.move_order(e,n,at,reach);best.v90_group_retreat=true
 return best
