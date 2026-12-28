extends "res://war_engine/ai/french_hard_v93.gd"
const Wood94=preload("res://war_engine/ai/french_woodland_v94.gd")
const Corridor94=preload("res://war_engine/ai/french_corridor_v94.gd")
var woodland94: Dictionary={}

func hold_rejected_cavalry(e,d,n: int) -> bool:
 if not d.origin_links.has(n) or e.state.units[n].morale!="stable":return false
 var links=d.origin_links[n]
 if not links.command_ok or not links.supply_ok or links.encircled:return false
 var current=Global93.report(e,d,n,e.unit_cell(e.state.units[n]))
 return not current.danger and current.exits>=2 and Cavalry93.fire_safe(e,n)

func current_defence(e):
 var d=super.current_defence(e);woodland94=Wood94.context(e);return d

func needs_preparation(view: Dictionary) -> bool:
 for u in view.state.units:
  if int(u.side)==0 and not u.done and int(u.ap)>0 and u.morale!="routed":return true
 return super.needs_preparation(view)

func urgent_retreat(e,d) -> Dictionary:
 var saved={}
 for n in d.origin_links:
  if not Global93.combat_unit(e,n) or not e.can_act(n):continue
  if not Wood94.imminent(e,d,n):saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=Global93.retreat(e,d)
 for n in saved:e.state.units[n].done=saved[n]
 return action

func v85_with_acquis(e,d) -> Dictionary:
 if not e.strict_links():return super.v85_with_acquis(e,d)
 var action=Woerth85.occupy(e,d)
 if not action.is_empty():action.v93_relief_occupy=true;return action
 action=Plan79.headquarters(e,d,true)
 if not action.is_empty():return action
 action=Relief93.choose(e,d)
 if not action.is_empty():return action
 action=Cavalry93.extract_order(e)
 if not action.is_empty():return action
 action=Corridor94.reconnect_group(e,d)
 if not action.is_empty():return action
 action=Positions84.fallback(e,d)
 if not action.is_empty():return action
 # Prefer a linked covered step inside the forest before a general retreat.
 action=woodland_reposition(e,d)
 if not action.is_empty():return action
 action=urgent_retreat(e,d)
 if not action.is_empty():return action
 action=Corridor94.clear_source(e,d,self)
 if not action.is_empty():return action
 # Native gun emergencies precede optional fire. Healthy productive guns
 # and rifle volleys precede reserve travel and routine rear-area movement.
 action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty() and Collective.emergency({"state":e.state}):action=Collective.reconnect_battery(e,d)
 if action.is_empty():action=Counter.choose(e,d,self,true)
 if action.is_empty():action=Screen82.choose(e,d)
 if action.is_empty():action=Batteries83.choose(e,d,true)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=CurrentSector.rescue(e,d)
 if action.is_empty():action=withdrawal(e,d)
 if action.is_empty():action=Positions84.relief(e,d)
 if action.is_empty():action=Relief.choose(e,d)
 if not action.is_empty():return action
 action=gun_fire(e,d)
 if not action.is_empty():return action
 action=Plan79.Fire.clear_lane(e,d)
 if not action.is_empty():return action
 action=optional_posts(e,CurrentSector.cover_battery.bind(e,d))
 if not action.is_empty():return action
 action=optional_posts(e,Positions84.support.bind(e,d))
 if not action.is_empty():return action
 action=stationed_fire(e,d)
 if not action.is_empty():return action
 action=Wood94.fortify(e,d,woodland94)
 if not action.is_empty():return action
 action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Positions84.counter(e,d,self)
 if action.is_empty():action=Charges.local_counter(e,d,self)
 if not action.is_empty():return action
 action=rifle_fire(e,d)
 if not action.is_empty():return action
 action=gun_fire(e,d,true)
 if not action.is_empty():return action
 action=Corridors88.headquarters(e,d)
 if action.is_empty():action=Corridor94.guard(e,d)
 if not action.is_empty():return action
 return super.v85_with_acquis(e,d)

func choose(view: Dictionary) -> Dictionary:
 var work=view;var e=null;var d=null
 for attempt in range(view.state.units.size()+1):
  var action=super.choose(work)
  if action.kind not in ["move","assault"]:return action
  if e==null:e=Rules.new(view.pack,view.state);d=current_defence(e)
  var n=e.unit_index(str(action.get("unit","")))
  var coordinated=action.get("v93_coordinated_relief",false) or action.get("v93_relief_stage",false) or action.get("v93_relief_occupy",false)
  if coordinated or Corridor94.permits(e,d,n,action) and Wood94.permits(e,d,n,action,woodland94):return action
  relocation={}
  var cover=woodland_reposition(e,d,n)
  if not cover.is_empty():return accept(e,cover)
  var target=Plan79.Fire.rifle_target(e,d,n,profiles.hard) if n>=0 and not e.cavalry(n) else ""
  if not target.is_empty():return accept(e,{"kind":"fire","unit":action.unit,"target":target})
  if e.entrench_status(n)=="ok":return accept(e,{"kind":"entrench","unit":action.unit})
  if e.rally_status(n)=="ok":return accept(e,{"kind":"rally","unit":action.unit})
  work=work.duplicate(true)
  for u in work.state.units:
   if str(u.id)==str(action.unit):u.done=true
 return {"kind":"end"}

# Extension point for the local V94.2 approach; V94 retains its old policy.
func woodland_reposition(e,d,only: int=-1) -> Dictionary:
 return Wood94.reposition(e,d,woodland94,only)

# Archived policies retain their existing priority order; V95 opts in.
func stationed_fire(_e,_d) -> Dictionary:
 return {}
