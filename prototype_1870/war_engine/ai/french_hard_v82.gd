extends "res://war_engine/ai/french_hard_v80.gd"
const Screen82=preload("res://war_engine/ai/french_screen_v82.gd")
const Prior81=preload("res://war_engine/ai/french_hard_v80.gd")

# Retain a proven V81 escape when the more restrictive supported-gun or
# collective-corridor planner cannot propose one. Only the endangered unit
# is actionable in this private copy; recheck the route against current
# public danger rather than trusting a movement score alone.
func withdrawal(e,d) -> Dictionary:
 for n in d.origin_links:
  var u=e.state.units[n];var start=e.unit_cell(u)
  if not e.can_act(n) or e.headquarters(n) or e.cavalry(n) or not d.needs_withdrawal(e,n,start):continue
  if not e.artillery(n) and not d.corridor_alerts.has(n) and d.safe_exits(e,n,start)>1 and (u.get("command_ok",true) or u.get("supply_ok",true)):continue
  var work=e.state.duplicate(true)
  for k in range(work.units.size()):
   if k!=n and int(work.units[k].side)==int(work.side):work.units[k].done=true
  var prior=Prior81.new();prior.profiles=profiles
  var action=prior.choose({"pack":e.pack,"state":work})
  if action.get("unit","")!=u.id or action.kind not in ["move","limber"]:continue
  var dest=int(action.path[-1])
  if e.artillery(n):
   if d.battery_exposed(e,n,dest) or d.battery_route_exposure(e,n,action.path)<0:continue
  else:
   var links=Support.strict_report(e,n,d.networks,dest)
   if links.encircled or d.origin_links[n].supply_ok and not links.supply_ok or d.origin_links[n].command_ok and not links.command_ok:continue
   if d.encirclement_risk(e,n,dest)>=d.encirclement_risk(e,n,start):continue
  return action
 return {}

# Native legality is the firing gate. In particular a fourth-band shot,
# depleted ammunition or a small surviving formation is not silently discarded
# because its expected result is below an AI damage or exchange-ratio floor.
func rifle_fire(e,d) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n]
  if not e.can_act(n) or e.artillery(n) or e.cavalry(n) or e.headquarters(n):continue
  var target=Plan79.Fire.rifle_target(e,d,n,profiles.hard)
  if target.is_empty():continue
  var j=e.unit_index(target);var loss=Plan79.Fire.expected_loss(e,n,j)
  var response=Plan79.Fire.expected_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
  var score=loss-response+d.target_value(e,n,j)
  var distance=e.distance(e.unit_cell(u),e.unit_cell(e.state.units[j]))
  if distance<=2:score+=20.0
  if score>value:
   value=score;best={"kind":"fire","unit":u.id,"target":target}
   # Close contact needs protection, but never consume the last firing PA
   # on digging. Long-range opportunities remain immediate volleys.
   if distance<=2 and float(e.pack.terrains[e.pack.map.tiles[e.unit_cell(u)]].fire_received)<=0.65 and e.entrench_status(n)=="ok" and int(u.ap)>=int(e.pack.rules.entrenchment.ap)+int(e.weapon(n).ap):best={"kind":"entrench","unit":u.id}
   # Repeated firing must not strand a marching column in its native weaker
   # firing/more exposed formation. Reuse V75's existing formation choice,
   # pay it, and retain the complete real volley budget in this activation.
   if e.formation(n)=="column" and int(u.ap)>=int(e.pack.rules.formations.change_ap)+int(e.weapon(n).ap):
    var desired=Legacy.new().desired_formation(e,n,d.goal(n))
    if float(e.pack.terrains[e.pack.map.tiles[e.unit_cell(u)]].fire_received)<=0.65:desired="line"
    if e.formation_status(n,desired)=="ok":best={"kind":"formation","unit":u.id,"formation":desired}
 return best

func gun_fire(e,d,last_stand: bool=false) -> Dictionary:
 var best={};var value=-INF
 for n in d.origin_links:
  var u=e.state.units[n]
  if not e.artillery(n) or not e.can_act(n) or u.morale=="routed":continue
  if not last_stand and d.battery_exposed(e,n,e.unit_cell(u)):continue
  var deployed=bool(u.deployed);var ap=int(u.ap)
  if not deployed:
   if ap<int(e.weapon(n).deployment_ap):continue
   u.deployed=true;u.ap=e.max_ap(n)
  for j in Plan79.Fire.targets(e,n):
   var loss=Plan79.Fire.expected_loss(e,n,j)
   var response=Plan79.Fire.expected_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
   var score=loss*3.0-response+d.target_value(e,n,j)+(500.0 if deployed else 0.0)
   if score>value:
    value=score;best={"kind":"fire","unit":u.id,"target":e.state.units[j].id} if deployed else {"kind":"deploy","unit":u.id}
  u.deployed=deployed;u.ap=ap
 return best

func urgent(e,d) -> Dictionary:
 if not e.strict_links():return super.urgent(e,d)
 var action=Plan79.headquarters(e,d,true)
 if action.is_empty():action=Logistics80.counter(e,d,self)
 # A paid infantry move may remove the real assault route and let the gun
 # keep firing. Otherwise evacuate while limbering/movement can still be paid.
 if action.is_empty():action=Screen82.choose(e,d)
 if action.is_empty():action=CurrentSector.cover_battery(e,d)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=CurrentSector.rescue(e,d)
 if action.is_empty():action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty():action=withdrawal(e,d)
 if action.is_empty() and Collective.emergency({"state":e.state}):action=Collective.reconnect_battery(e,d)
 if action.is_empty():action=Relief.choose(e,d)
 if action.is_empty():action=Counter.choose(e,d,self,true)
 # Discovery can interrupt the native route before the village is reached.
 # Complete the still-legal assigned garrison approach before spending its
 # remaining movement budget on newly revealed firing opportunities.
 if action.is_empty():action=CurrentSector.occupy_woerth(e,d)
 if action.is_empty():action=gun_fire(e,d)
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=rifle_fire(e,d)
 # No paid safe escape/screen existed for an exposed gun: a legal last volley
 # is preferable to silently ending its turn. No defensive rule is bypassed.
 if action.is_empty():action=gun_fire(e,d,true)
 if action.is_empty():action=Relief.choose(e,d)
 if action.is_empty():action=major_point(e,d)
 if action.is_empty():action=CurrentSector.cover_battery(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Counter.choose(e,d,self)
 if action.is_empty():action=Logistics80.guard(e,d)
 if action.is_empty():action=Plan79.Fire.relocation(e,d)
 if action.is_empty():action=super.urgent(e,d)
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover
