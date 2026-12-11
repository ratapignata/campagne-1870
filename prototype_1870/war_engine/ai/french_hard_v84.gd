extends "res://war_engine/ai/french_hard_v83.gd"
const Defence84=preload("res://war_engine/ai/french_defence_v84.gd")
const Positions84=preload("res://war_engine/ai/french_positions_v84.gd")

func current_defence(e):
 var d=Defence84.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
 source_posts={}
 for n in d.supply_guards:source_posts[str(e.state.units[n].id)]=int(d.supply_guards[n])
 return d

func choose(view: Dictionary) -> Dictionary:
 var work=view
 # The inherited V75 fallback prepares its own frozen defence. Validate its
 # final gun orders too, so it cannot bypass the V84 infantry-screen gate.
 for attempt in range(7):
  var action=super.choose(work)
  if action.kind not in ["move","limber"] or not action.has("path"):return action
  var gun=false
  for u in view.state.units:
   if str(u.id)==str(action.unit):gun=bool(view.pack.weapons[u.weapon].get("requires_deployment",false));break
  if not gun:return action
  var e=Rules.new(view.pack,view.state);var n=e.unit_index(str(action.unit));var d=current_defence(e)
  if not d.battery_exposed(e,n,int(action.path[-1])) and d.battery_route_exposure(e,n,action.path)>=0:return action
  relocation={}
  var volley=gun_fire(e,d)
  if volley.is_empty():volley=gun_fire(e,d,true)
  if not volley.is_empty():return accept(e,volley)
  # Planning exclusion only; actual done/AP fields and the observation stay
  # untouched. Other real units may still act before the phase ends.
  work=work.duplicate(true)
  for u in work.state.units:
   if str(u.id)==str(action.unit):u.done=true
 return {"kind":"end"}

func urgent(e,d) -> Dictionary:
 if not e.strict_links():return super.urgent(e,d)
 var action=Plan79.headquarters(e,d,true)
 if action.is_empty():action=Logistics80.counter(e,d,self)
 if action.is_empty():action=Positions84.fallback(e,d)
 if action.is_empty():action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty():action=Screen82.choose(e,d)
 # A real favorable counter can save the gun before it is sent away.
 if action.is_empty():action=Counter.choose(e,d,self,true)
 if action.is_empty():action=CurrentSector.cover_battery(e,d)
 if action.is_empty():action=Plan79.battery_buffer(e,d)
 if action.is_empty():action=Batteries83.choose(e,d,true)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=CurrentSector.rescue(e,d)
 if action.is_empty():action=withdrawal(e,d)
 if action.is_empty():action=Positions84.relief(e,d)
 if action.is_empty() and Collective.emergency({"state":e.state}):action=Collective.reconnect_battery(e,d)
 if action.is_empty():action=Relief.choose(e,d)
 if action.is_empty():action=Plan79.woerth(e,d)
 if action.is_empty():action=CurrentSector.occupy_woerth(e,d)
 if action.is_empty():action=Positions84.support(e,d)
 if action.is_empty():action=gun_fire(e,d)
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=Batteries83.choose(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Positions84.counter(e,d,self)
 if action.is_empty():action=Reserves83.support(e,d)
 if action.is_empty():action=rifle_fire(e,d)
 if action.is_empty():action=gun_fire(e,d,true)
 if action.is_empty():action=major_point(e,d)
 if action.is_empty():action=Counter.choose(e,d,self)
 if action.is_empty():action=Logistics80.guard(e,d)
 if action.is_empty():action=Plan79.Fire.relocation(e,d)
 if action.is_empty():action=super.urgent(e,d)
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover
