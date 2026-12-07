extends "res://war_engine/ai/french_hard_v79.gd"
const Defence80=preload("res://war_engine/ai/french_defence_v80.gd")
const Logistics80=preload("res://war_engine/ai/french_logistics_v80.gd")
var source_posts: Dictionary={}

func needs_preparation(view: Dictionary) -> bool:
 return super.needs_preparation(view) or view.pack.rules.support.get("enabled",false) and view.pack.rules.support.get("strict_links",false)

func current_defence(e):
 var d=Defence80.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
 source_posts={}
 for n in d.supply_guards:source_posts[str(e.state.units[n].id)]=int(d.supply_guards[n])
 return d

func gun_fire(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n]
  if not e.artillery(n) or not e.can_act(n) or u.morale=="routed" or d.battery_exposed(e,n,e.unit_cell(u)):continue
  var deployed=bool(u.deployed);var ap=int(u.ap)
  if not deployed:
   if ap<int(e.weapon(n).deployment_ap):continue
   u.deployed=true;u.ap=e.max_ap(n)
  for j in Plan79.Fire.targets(e,n):
   var loss=Plan79.Fire.expected_loss(e,n,j);var response=Plan79.Fire.expected_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
   if loss<10.0 or response>=float(u.strength)*0.25:continue
   var score=loss*3.0-response+d.target_value(e,n,j)+(500.0 if deployed else 0.0)
   if score>value:
    value=score;best={"kind":"fire","unit":u.id,"target":e.state.units[j].id} if deployed else {"kind":"deploy","unit":u.id}
  u.deployed=deployed;u.ap=ap
 return best

func centre_reserve(e,d,anchor: int,old: int=-1) -> Dictionary:
 var saved={}
 for n in d.origin_links:
  if n==old:continue
  var u=e.state.units[n];var start=e.unit_cell(u)
  var firing_cover=float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)<=0.65 and not Plan79.Fire.targets(e,n).is_empty()
  if firing_cover or d.supply_guards.has(n):saved[n]=u.done;u.done=true
 var order=Relief.reserve(e,d,anchor,old)
 for n in saved:e.state.units[n].done=saved[n]
 return order

func major_point(e,d) -> Dictionary:
 for goal in d.goals:
  if int(goal.points)!=3 or e.objective_owner(goal)!=int(e.state.side):continue
  var anchor=e.objective_cell(goal);var occupant=e.unit_at(anchor)
  if occupant<0:return centre_reserve(e,d,anchor)
  if int(e.state.units[occupant].side)!=int(e.state.side):continue
  if Plan79.Infantry.infantry(e,occupant):
   if e.can_act(occupant) and e.entrench_status(occupant)=="ok" and (Plan79.Fire.targets(e,occupant).is_empty() or int(e.state.units[occupant].ap)>=int(e.pack.rules.entrenchment.ap)+int(e.weapon(occupant).ap)):return {"kind":"entrench","unit":e.state.units[occupant].id}
   continue
  # At setup the gun may occupy the village. Make room only when a real
  # regiment can replace it, and no productive firing lane is sacrificed.
  if not e.artillery(occupant) or not e.can_act(occupant):continue
  var gun=e.state.units[occupant];var ap=int(gun.ap);var deployed=bool(gun.deployed)
  gun.deployed=true;gun.ap=e.max_ap(occupant);var lane=Plan79.Fire.lane_value(e,occupant);gun.deployed=deployed;gun.ap=ap
  if lane>0:continue
  var replacement=centre_reserve(e,d,anchor,occupant)
  if replacement.is_empty():continue
  gun.deployed=false;gun.ap=ap-(int(e.weapon(occupant).deployment_ap) if deployed else 0)
  var reach=e.reach(occupant);var best={};var value=-INF
  for cell in reach.costs:
   if e.distance(cell,anchor)!=1 or e.unit_at(cell)>=0 or cell in replacement.path or d.battery_exposed(e,occupant,cell):continue
   var links=Support.strict_report(e,occupant,d.networks,cell)
   if not links.command_ok or not links.supply_ok or links.encircled:continue
   var score=(1.0-float(e.pack.terrains[e.pack.map.tiles[cell]].fire_received))*60.0+e.elevation(cell)*10.0-float(reach.costs[cell])*12.0
   if score>value:value=score;best=CurrentSector.move_order(e,occupant,cell,reach)
  gun.deployed=deployed;gun.ap=ap
  if not best.is_empty():
   if deployed:best.kind="limber"
   return best
 return {}

func urgent(e,d) -> Dictionary:
 if not e.strict_links():return super.urgent(e,d)
 var action=Plan79.headquarters(e,d,true)
 if action.is_empty():action=Logistics80.counter(e,d,self)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty() and Collective.emergency({"state":e.state}):action=Collective.reconnect_battery(e,d)
 if action.is_empty():action=Relief.choose(e,d)
 if action.is_empty():action=gun_fire(e,d)
 if action.is_empty():action=major_point(e,d)
 if action.is_empty():action=CurrentSector.cover_battery(e,d)
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Counter.choose(e,d,self)
 if action.is_empty():action=Plan79.volley(e,d,profiles.hard)
 if action.is_empty():action=Logistics80.guard(e,d)
 if action.is_empty():action=Plan79.Fire.relocation(e,d)
 if action.is_empty():action=super.urgent(e,d)
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover

func accept(e,action: Dictionary) -> Dictionary:
 if not action.has("logistics_target"):return super.accept(e,action)
 var n=e.unit_index(action.unit)
 relocation={"kind":"logistics_counter","unit":action.unit,"target":action.logistics_target,"path":action.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[n].ap)-e.path_cost(action.path,n)}
 action.erase("logistics_target");return action

func continue_relocation(e) -> Dictionary:
 if str(relocation.get("kind",""))!="logistics_counter":return super.continue_relocation(e)
 var plan=relocation;relocation={};var n=e.unit_index(str(plan.unit));var j=e.unit_index(str(plan.target))
 if n<0 or j<0 or int(e.state.turn)!=int(plan.turn) or int(e.state.side)!=int(plan.side) or e.unit_cell(e.state.units[n])!=int(plan.path[-1]) or int(e.state.units[n].ap)!=int(plan.ap) or e.assault_status(n,j)!="ok":return {}
 var d=current_defence(e)
 if not d.supply_targets.has(j):return {}
 var forecast=assault_forecast(e,n,j);var loss=float(forecast.response)+e.defence_power_against(j,n)*float(e.pack.rules.assault.loss_rate)
 if float(forecast.ratio)>=float(forecast.minimum) and loss<=float(e.state.units[n].strength)*0.25:return {"kind":"assault","unit":e.state.units[n].id,"target":e.state.units[j].id}
 return {}

func choose(view: Dictionary) -> Dictionary:
 source_posts={}
 var work=view
 for attempt in range(3):
  var action=super.choose(work)
  if action.kind!="move" or not source_posts.has(str(action.unit)):return action
  var width=int(view.pack.map.width);var pos=int(action.path[-1]);var destination=[pos%width,pos/width];var source=int(source_posts[str(action.unit)])
  var e=Rules.new(view.pack,view.state)
  if e.distance(pos,source)<=3 or not d_guard_safe(e,action.unit):return action
  # Reject only an unrelated fallback mission that strips a healthy rear
  # post. The duplicate is a planning input; no native PA or done flag changes.
  work=work.duplicate(true)
  for u in work.state.units:
   if source_posts.has(str(u.id)):u.done=true
  relocation={}
 return {"kind":"end"}

func d_guard_safe(e,id: String) -> bool:
 var n=e.unit_index(id);var u=e.state.units[n]
 return u.morale=="stable" and u.get("command_ok",true) and u.get("supply_ok",true) and not u.get("encircled",false)
