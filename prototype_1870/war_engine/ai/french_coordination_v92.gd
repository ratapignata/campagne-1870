extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Sector=preload("res://war_engine/ai/french_sector_plan.gd")
const Infantry=preload("res://war_engine/ai/french_batteries.gd")

static func warned(e,d,n: int) -> bool:
 var u=e.state.units[n];var at=e.unit_cell(u)
 if not Infantry.infantry(e,n):return false
 if not u.get("command_ok",true) and not u.get("supply_ok",true) or d.needs_withdrawal(e,n,at):return true
 if not e.objective_at(at).is_empty():return false
 var pressure=0.0;var count=0;var behind=0;var rear=int(e.pack.rules.support.rear_rows[0])
 for j in d.threats:
  if e.artillery(j) or e.headquarters(j) or e.state.units[j].morale=="routed":continue
  var enemy=e.unit_cell(e.state.units[j])
  if e.distance(at,enemy)>4:continue
  count+=1;pressure+=e.attack_power_against(j,n)
  if absi(e.cell(enemy).y-rear)<absi(e.cell(at).y-rear):behind+=1
 var defence=d.holding_power(e,n,-1,at)
 # Match the existing V85 collective estimate: nearby regiments contribute
 # real native holding power. Occupied friendly exits alone are not a rout.
 for ally in d.origin_links:
  if ally!=n and Infantry.infantry(e,ally) and e.state.units[ally].morale!="routed" and e.distance(at,e.unit_cell(e.state.units[ally]))<=2:defence+=d.holding_power(e,ally,-1,e.unit_cell(e.state.units[ally]))
 return count>=2 and behind>0 and d.safe_exits(e,n,at)<=3 and pressure>=defence

static func alarms(e,d) -> Dictionary:
 var result={}
 for n in d.origin_links:result[n]=warned(e,d,n)
 return result

static func screens(e,d) -> Dictionary:
 var result={};var alerts=alarms(e,d)
 for n in d.origin_links:
  if not alerts[n]:continue
  var at=e.unit_cell(e.state.units[n]);var best=-1;var value=-INF
  for ally in d.origin_links:
   var u=e.state.units[ally];var pos=e.unit_cell(u)
   if ally==n or not Infantry.infantry(e,ally) or u.morale!="stable" or alerts[ally]:continue
   if not u.get("command_ok",true) or not u.get("supply_ok",true) or e.distance(at,pos)>3:continue
   var score=float(u.strength)*0.01-float(e.distance(at,pos))*10.0
   if u.get("entrenched",false):score+=30.0
   if score>value:value=score;best=ally
  if best>=0:result[str(e.state.units[best].id)]=true
 return result

static func withdrawal(e,d) -> Dictionary:
 var choices=[];var alerts=alarms(e,d)
 for n in d.origin_links:
  if not e.can_act(n) or not alerts[n]:continue
  var u=e.state.units[n];var group=str(u.command_group);var companions=0
  for ally in d.origin_links:
   if ally!=n and Infantry.infantry(e,ally) and str(e.state.units[ally].command_group)==group and e.distance(e.unit_cell(u),e.unit_cell(e.state.units[ally]))<=4:companions+=1
  if companions==0:continue
  choices.append({"n":n,"priority":int(not u.get("command_ok",true) and not u.get("supply_ok",true))*100+int(u.get("isolation_turns",0))*20-d.safe_exits(e,n,e.unit_cell(u))})
 choices.sort_custom(func(a,b):return a.priority>b.priority if a.priority!=b.priority else a.n<b.n)
 for choice in choices:
  var n=int(choice.n);var u=e.state.units[n];var start=e.unit_cell(u);var reach=e.reach(n);var ranked=[];var source=e.pack.rules.support.supply_sources[0][0];var entry=e.index(Vector2i(source[0],source[1]));var before=d.encirclement_risk(e,n,start);var anchor=d.anchor(e,n)
  for at in reach.costs:
   if at==start or e.unit_at(at)>=0 or d.enemy_distance(e,at)<=1:continue
   if e.distance(at,entry)>e.distance(start,entry):continue
   # Preserve V84/V85 local depth while links still work. A real double cut
   # may use a longer paid escape to a supplied screen.
   if d.origin_links[n].command_ok and d.origin_links[n].supply_ok and anchor>=0 and e.distance(at,anchor)>3:continue
   var nearby=0;var same_group=0
   for ally in d.origin_links:
    if ally==n or not Infantry.infantry(e,ally) or alerts[ally] or e.distance(at,e.unit_cell(e.state.units[ally]))>2:continue
    nearby+=1
    if str(e.state.units[ally].command_group)==str(u.command_group):same_group+=1
   var covered=e.pack.map.tiles[at] in ["forest","village"]
   if nearby==0 or not covered and nearby<2:continue
   var score=nearby*35.0+same_group*25.0+(60.0 if covered else 0.0)-float(reach.costs[at])*8.0-float(e.distance(at,entry))*3.0
   if int(u.ap)-int(reach.costs[at])>=int(e.weapon(n).ap):score+=40.0
   ranked.append({"at":at,"score":score})
  ranked.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.at<b.at)
  for candidate in ranked.slice(0,8):
   var at=int(candidate.at);var old=u.cell.duplicate();var c=e.cell(at);e.set_planning_cell(n,[c.x,c.y]);var links=Support.strict_report(e,n,Support.strict_networks(e,0));e.set_planning_cell(n,old)
   if not links.supply_ok or links.encircled or d.origin_links[n].command_ok and not links.command_ok:continue
   if d.encirclement_risk(e,n,at)>before:continue
   var action=Sector.move_order(e,n,at,reach);action.v92_group_withdrawal=true;return action
 return {}

static func source_watch(e,d) -> Dictionary:
 var source=e.pack.rules.support.supply_sources[0][0];var entry=e.index(Vector2i(source[0],source[1]));var danger=0;var guards=0
 for j in d.threats:
  if not e.artillery(j) and not e.headquarters(j) and e.distance(entry,e.unit_cell(e.state.units[j]))<=5:danger+=1
 if danger==0:return {}
 for n in d.origin_links:
  if Infantry.infantry(e,n) and e.state.units[n].morale=="stable" and e.distance(entry,e.unit_cell(e.state.units[n]))<=2:guards+=1
 if guards>=2:return {}
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not Infantry.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or u.get("entrenched",false) or not e.objective_at(start).is_empty():continue
  if e.distance(entry,start)>5 or d.garrisons.has(n) or d.battery_screens.has(n) or warned(e,d,n):continue
  var reach=e.reach(n)
  for at in reach.costs:
   if at==start or e.unit_at(at)>=0 or e.distance(entry,at)>2 or e.distance(entry,at)<1 or e.cell(at).y==int(source[1]) or d.enemy_distance(e,at)<=1:continue
   if int(reach.costs[at])+int(e.weapon(n).ap)>int(u.ap):continue
   var link=Support.strict_report(e,n,d.networks,at)
   if not link.command_ok or not link.supply_ok or link.encircled:continue
   var score=-float(reach.costs[at])*10.0+(30.0 if e.pack.map.tiles[at] in ["forest","village"] else 0.0)
   if score>value:value=score;best=Sector.move_order(e,n,at,reach);best.v92_source_watch=true
 return best
