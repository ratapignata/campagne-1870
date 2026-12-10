extends "res://war_engine/ai/french_hard_v82.gd"
const Defence83=preload("res://war_engine/ai/french_defence_v83.gd")
const Batteries83=preload("res://war_engine/ai/french_batteries_v83.gd")
const Reserves83=preload("res://war_engine/ai/french_reserves_v83.gd")

func current_defence(e):
 var d=Defence83.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
 source_posts={}
 for n in d.supply_guards:source_posts[str(e.state.units[n].id)]=int(d.supply_guards[n])
 return d

func urgent(e,d) -> Dictionary:
 if not e.strict_links():return super.urgent(e,d)
 var action=Plan79.headquarters(e,d,true)
 if action.is_empty():action=Logistics80.counter(e,d,self)
 # Closing forest corridors are acted on before optional screening or fire.
 if action.is_empty():action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty():action=Screen82.choose(e,d)
 if action.is_empty():action=CurrentSector.cover_battery(e,d)
 if action.is_empty():action=Batteries83.choose(e,d,true)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=CurrentSector.rescue(e,d)
 if action.is_empty():action=withdrawal(e,d)
 if action.is_empty() and Collective.emergency({"state":e.state}):action=Collective.reconnect_battery(e,d)
 if action.is_empty():action=Relief.choose(e,d)
 if action.is_empty():action=Counter.choose(e,d,self,true)
 if action.is_empty():action=CurrentSector.occupy_woerth(e,d)
 if action.is_empty():action=gun_fire(e,d)
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=Batteries83.choose(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Reserves83.counter(e,d,self)
 if action.is_empty():action=Reserves83.support(e,d)
 if action.is_empty():action=rifle_fire(e,d)
 if action.is_empty():action=gun_fire(e,d,true)
 if action.is_empty():action=Relief.choose(e,d)
 if action.is_empty():action=major_point(e,d)
 if action.is_empty():action=Counter.choose(e,d,self)
 if action.is_empty():action=Logistics80.guard(e,d)
 if action.is_empty():action=Plan79.Fire.relocation(e,d)
 if action.is_empty():action=super.urgent(e,d)
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover
