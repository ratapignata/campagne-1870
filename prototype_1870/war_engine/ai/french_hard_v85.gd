extends "res://war_engine/ai/french_hard_v84.gd"
const Defence85=preload("res://war_engine/ai/french_defence_v85.gd")
const Woerth85=preload("res://war_engine/ai/french_woerth_v85.gd")

func current_defence(e):
 var d=Defence85.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
 source_posts={}
 for n in d.supply_guards:source_posts[str(e.state.units[n].id)]=int(d.supply_guards[n])
 return d

func accept(e,action: Dictionary) -> Dictionary:
 if not action.has("v85_rifle_lane"):return super.accept(e,action)
 action.erase("v85_rifle_lane")
 var n=e.unit_index(action.unit)
 relocation={"kind":"rifle_lane","unit":action.unit,"path":action.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[n].ap)-e.path_cost(action.path,n)}
 return action

func choose(view: Dictionary) -> Dictionary:
 var work=view
 for attempt in range(3):
  var action=super.choose(work)
  if action.kind!="move":return action
  var e=Rules.new(view.pack,view.state);var d=current_defence(e)
  if Woerth85.may_leave(e,d,action):return action
  relocation={}
  var n=e.unit_index(action.unit)
  # Keep a still-defensible garrison active: it can shoot, rally or dig.
  var j=Plan79.Fire.rifle_target(e,d,n,profiles.hard)
  if not j.is_empty():return accept(e,{"kind":"fire","unit":action.unit,"target":j})
  if e.entrench_status(n)=="ok":return accept(e,{"kind":"entrench","unit":action.unit})
  work=work.duplicate(true)
  for u in work.state.units:
   if str(u.id)==str(action.unit):u.done=true
 return {"kind":"end"}

func urgent(e,d) -> Dictionary:
 if not e.strict_links():return super.urgent(e,d)
 # Complete a vacant strongpoint occupation before optional moves or fire.
 # Recomputed from the board after loading; no mandatory new saved field.
 var action=Woerth85.occupy(e,d)
 if action.is_empty():action=Plan79.headquarters(e,d,true)
 if action.is_empty():action=Logistics80.counter(e,d,self)
 if action.is_empty():action=Positions84.fallback(e,d)
 if action.is_empty():action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty() and Collective.emergency({"state":e.state}):action=Collective.reconnect_battery(e,d)
 if action.is_empty():action=Screen82.choose(e,d)
 if action.is_empty():action=Counter.choose(e,d,self,true)
 if action.is_empty():action=Batteries83.choose(e,d,true)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=CurrentSector.rescue(e,d)
 if action.is_empty():action=withdrawal(e,d)
 if action.is_empty():action=Positions84.relief(e,d)
 if action.is_empty():action=Relief.choose(e,d)
 # A safe, productive battery fires before optional buffer/rear movement.
 if action.is_empty():action=gun_fire(e,d)
 if action.is_empty():action=CurrentSector.cover_battery(e,d)
 if action.is_empty():action=Plan79.battery_buffer(e,d)
 if action.is_empty():action=Positions84.support(e,d)
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Positions84.counter(e,d,self)
 # Use each payable rifle opportunity before optional reserve/repositioning.
 if action.is_empty():action=rifle_fire(e,d)
 if action.is_empty():action=gun_fire(e,d,true)
 if action.is_empty():action=Batteries83.choose(e,d)
 if action.is_empty():
  action=Plan79.Fire.infantry_lane(e,d)
  if not action.is_empty():action.v85_rifle_lane=true
 if action.is_empty():action=Reserves83.support(e,d)
 if action.is_empty():action=major_point(e,d)
 if action.is_empty():action=Counter.choose(e,d,self)
 if action.is_empty():action=Logistics80.guard(e,d)
 if action.is_empty():action=Plan79.Fire.relocation(e,d)
 if action.is_empty():action=super.urgent(e,d)
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover
