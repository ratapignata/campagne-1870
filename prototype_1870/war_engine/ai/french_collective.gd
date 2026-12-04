extends RefCounted
const Support=preload("res://war_engine/core/support.gd")
const Prepared=preload("res://war_engine/ai/v75_normal_french_prepared_defence.gd")
const Sector=preload("res://war_engine/ai/v75_normal_french_sector_plan.gd")
const Batteries=preload("res://war_engine/ai/v75_normal_french_batteries.gd")

static func emergency(view: Dictionary) -> bool:
 var cut=0
 for u in view.state.units:
  if int(u.side)==0 and (not u.get("command_ok",true) or not u.get("supply_ok",true)):cut+=1
 return cut>=2

# Removing a visible raider is a counterfactual in a private planning copy.
# Only a known cut reproduced by the observed world can earn rescue value.
# Unknown causes never disappear merely because they are absent from fog.
static func cutting_targets(e,d) -> Dictionary:
 var candidates=[];var result={};var before={}
 for n in d.origin_links:before[n]=Support.strict_report(e,n,d.networks)
 for j in d.threats:
  if e.headquarters(j) or e.artillery(j):continue
  var close=false
  for n in d.origin_links:
   if (not d.origin_links[n].command_ok or not d.origin_links[n].supply_ok) and e.distance(e.unit_cell(e.state.units[j]),int(d.origin_links[n].pos))<=4:close=true;break
  if close:candidates.append(j)
 candidates.sort_custom(func(a,b):return float(e.state.units[a].strength)<float(e.state.units[b].strength))
 for j in candidates.slice(0,4):
  var foe=e.state.units[j];var strength=foe.strength;var pos=e.unit_cell(foe)
  foe.strength=0;e.planning_occupants.erase(pos)
  var after=Support.strict_networks(e,int(e.state.side));var benefit=0.0
  for n in d.origin_links:
   var links=Support.strict_report(e,n,after);var origin=d.origin_links[n]
   if not origin.command_ok and not before[n].command_ok and links.command_ok or not origin.supply_ok and not before[n].supply_ok and links.supply_ok:
    benefit+=float(e.state.units[n].strength)*(2.0 if e.artillery(n) else 1.0)
  foe.strength=strength;e.planning_occupants[pos]=j
  if benefit>0:result[j]=benefit
 return result

# Command-only interruption still leaves the native three-PA assault legal.
# Never override the native prohibition on attacks during a double cut.
static func counter(e,d,brain,targets: Dictionary) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n]
  if not Batteries.infantry(e,n) or not e.can_act(n) or u.morale!="stable" or e.formation(n)=="column":continue
  if d.garrisons.has(n) or not e.objective_at(e.unit_cell(u)).is_empty() or float(u.strength)<float(u.initial_strength)*0.5:continue
  for j in targets:
   if e.assault_status(n,j)!="ok":continue
   var forecast=brain.assault_forecast(e,n,j)
   var loss=float(forecast.response)+e.defence_power_against(j,n)*float(e.pack.rules.assault.loss_rate)
   if float(forecast.ratio)<float(forecast.minimum) or loss>float(u.strength)*0.25:continue
   var score=float(targets[j])-loss*2.0
   if score>value:value=score;best={"kind":"assault","unit":u.id,"target":e.state.units[j].id}
 # A real legal volley may remove the blocker without leaving a strongpoint.
 if not best.is_empty():return best
 for n in d.origin_links:
  if not e.can_act(n) or e.headquarters(n) or e.cavalry(n):continue
  for j in targets:
   if e.fire_status(n,j)!="ok":continue
   var loss=brain.mean_loss(e,n,j)
   if loss<=0:continue
   var score=loss+minf(100.0,float(targets[j])/50.0)
   if score>value:value=score;best={"kind":"fire","unit":e.state.units[n].id,"target":e.state.units[j].id}
 return best

# A safe HQ destination must serve its actual command group. Running to the
# rear edge has no independent reward. Every step uses native paid reach.
static func headquarters(e,d) -> Dictionary:
 var best={};var value=0.0
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.headquarters(n) or not e.can_act(n) or u.morale=="routed":continue
  var group=str(u.get("command_group",""));var members=[];var current=0.0;var affected=0
  for ally in d.origin_links:
   if ally==n or str(e.state.units[ally].get("command_group",""))!=group:continue
   members.append(ally)
   if d.origin_links[ally].command_ok:current+=float(e.state.units[ally].strength)
   else:affected+=1
  var threatened=Prepared.assault_danger(e,d,start)
  if not threatened and affected<2:continue
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or d.enemy_distance(e,cell)<3 or Prepared.assault_danger(e,d,cell):continue
   var report=Support.strict_report(e,n,d.networks,cell)
   if report.encircled or not report.supply_ok:continue
   var near=100
   for ally in d.origin_links:
    if Batteries.infantry(e,ally):near=mini(near,e.distance(cell,int(d.origin_links[ally].pos)))
   if near>3:continue
   var order=Sector.move_order(e,n,cell,reach)
   var exposure=Prepared.headquarters_exposure(e,d,n,order.path)
   if exposure<0:continue
   var c=e.cell(cell);e.set_planning_cell(n,[c.x,c.y])
   var net=Support.strict_networks(e,int(e.state.side));var covered=0.0
   for ally in members:
    if Support.strict_report(e,ally,net).command_ok and not d.origin_links[ally].unknown_command:covered+=float(e.state.units[ally].strength)
   e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y])
   if not threatened and covered<current+1000.0:continue
   var score=covered/10.0-current/10.0-float(reach.costs[cell])*8.0-float(exposure)*40.0
   if threatened:score+=1200.0
   if score>value:value=score;best=order
 return best

# Rejoin a genuinely connected formation after the first broken link. Keep
# a firing budget whenever a short move can both reconnect and retain fire.
static func regroup(e,d) -> Dictionary:
 var best={};var value=0.0;var groups={}
 for n in d.origin_links:
  var u=e.state.units[n];var key=str(u.get("command_group",""))
  if not d.origin_links[n].command_ok or not d.origin_links[n].supply_ok:groups[key]=int(groups.get(key,0))+1
 for n in d.origin_links:
  var u=e.state.units[n];var origin=d.origin_links[n];var start=int(origin.pos)
  if not Batteries.infantry(e,n) or not e.can_act(n) or u.morale=="routed" or origin.command_ok and origin.supply_ok:continue
  if int(groups.get(str(u.get("command_group","")),0))<2:continue
  # Do not abandon a defensible objective for a command-only inconvenience.
  if d.garrisons.has(n) and origin.supply_ok and not origin.encircled:continue
  var reach=e.reach(n)
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or d.enemy_distance(e,cell)<=1:continue
   var links=Support.strict_report(e,n,d.networks,cell)
   if not links.command_ok or not links.supply_ok or links.encircled:continue
   if origin.unknown_command or origin.unknown_supply:continue
   var anchor=100
   for ally in d.origin_links:
    if ally!=n and Batteries.infantry(e,ally) and d.origin_links[ally].command_ok and d.origin_links[ally].supply_ok:anchor=mini(anchor,e.distance(cell,int(d.origin_links[ally].pos)))
   if anchor>2 or d.safe_exits(e,n,cell)<2:continue
   var score=500.0+float(u.strength)/20.0-float(reach.costs[cell])*15.0-float(anchor)*20.0
   if int(u.ap)-int(reach.costs[cell])>=int(e.weapon(n).ap):score+=100.0
   score+=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*60.0
   if score>value:value=score;best=Sector.move_order(e,n,cell,reach)
 return best

# A gun with a first broken link still has time to limber and withdraw.
# Do not evacuate a productive, supplied gun solely for a distant HQ: require
# visible rear pressure, or an actual supply interruption. No free deployment.
static func reconnect_battery(e,d) -> Dictionary:
 var best={};var value=0.0
 for n in d.origin_links:
  var u=e.state.units[n];var origin=d.origin_links[n];var start=int(origin.pos)
  if not e.artillery(n) or not e.can_act(n) or u.morale=="routed" or origin.command_ok and origin.supply_ok:continue
  if origin.unknown_command or origin.unknown_supply:continue
  var pressure=not origin.supply_ok
  for j in d.threats:
   if not e.headquarters(j) and not e.artillery(j) and e.distance(start,e.unit_cell(e.state.units[j]))<=5 and e.cell(e.unit_cell(e.state.units[j])).y<e.cell(start).y:pressure=true
  if not pressure:continue
  var ap=int(u.ap);var deployed=bool(u.deployed);var payment=int(e.weapon(n).deployment_ap) if deployed else 0
  if ap<=payment:continue
  u.ap=ap-payment;u.deployed=false
  var reach=e.reach(n)
  u.ap=ap;u.deployed=deployed
  for cell in reach.costs:
   if cell==start or e.unit_at(cell)>=0 or Prepared.assault_danger(e,d,cell):continue
   var report=Support.strict_report(e,n,d.networks,cell)
   if not report.command_ok or not report.supply_ok or report.encircled:continue
   var escort=100
   for ally in d.origin_links:
    if Batteries.infantry(e,ally) and d.origin_links[ally].supply_ok and d.origin_links[ally].command_ok:escort=mini(escort,e.distance(cell,int(d.origin_links[ally].pos)))
   if escort>2:continue
   var score=600.0-float(reach.costs[cell])*10.0-float(escort)*25.0+(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*60.0
   if score>value:
    value=score;best=Sector.move_order(e,n,cell,reach)
    if deployed:best.kind="limber"
 return best
