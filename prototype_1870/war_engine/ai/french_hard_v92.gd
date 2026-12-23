extends "res://war_engine/ai/french_hard_v91_1.gd"
# French Hard decisions only. Native rules and Normal remain unchanged.
const Safe92=preload("res://war_engine/ai/french_sortie_safety_v92.gd")
const Groups92=preload("res://war_engine/ai/french_coordination_v92.gd")
const Help92=preload("res://war_engine/ai/french_support_v92.gd")
const Productive92=preload("res://war_engine/ai/french_batteries_v90.gd")
func sortie_rules():return Safe92
func current_defence(e):
 var d=super.current_defence(e)
 protected_posts.merge(Groups92.screens(e,d))
 return d
func urgent(e,d) -> Dictionary:
 var extraction=Safe92.extract_order(e)
 if not extraction.is_empty():return extraction
 return super.urgent(e,d)

func v85_with_acquis(e,d) -> Dictionary:
 if not e.strict_links():return base_urgent(e,d)
 # Complete a vacant strongpoint occupation before optional moves or fire.
 # Recomputed from the board after loading; no mandatory new saved field.
 var action=Woerth85.occupy(e,d)
 if action.is_empty():action=Plan79.headquarters(e,d,true)
 if action.is_empty():action=Logistics80.counter(e,d,self)
 if action.is_empty():action=Groups92.withdrawal(e,d)
 if action.is_empty():action=Positions84.fallback(e,d)
 if action.is_empty():action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty() and Collective.emergency({"state":e.state}):action=Collective.reconnect_battery(e,d)
 if action.is_empty():action=Screen82.choose(e,d)
 if action.is_empty():action=Counter.choose(e,d,self,true)
 if action.is_empty():action=Batteries83.choose(e,d,true)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=CurrentSector.rescue(e,d)
 if action.is_empty():action=withdrawal(e,d)
 if action.is_empty():action=Help92.early_relief(e,d)
 if action.is_empty():action=Positions84.relief(e,d)
 if action.is_empty():action=Relief.choose(e,d)
 # A safe, productive battery fires before optional buffer/rear movement.
 if action.is_empty():action=gun_fire(e,d)
 if action.is_empty():
  var edge=Eastern.context(e,d)
  if edge.is_empty():action=Charges.cavalry(e,d,self)
  else:
   action=Eastern.activate(e,d,self,edge,true)
   if action.is_empty():action=Eastern.other_charges(e,d,self,edge)
 if action.is_empty():action=Help92.escort(e,d)
 if action.is_empty():action=optional_posts(e,CurrentSector.cover_battery.bind(e,d))
 if action.is_empty():action=optional_posts(e,Plan79.battery_buffer.bind(e,d))
 if action.is_empty():action=optional_posts(e,Positions84.support.bind(e,d))
 if action.is_empty():
  action=Posts88.fortify(e,d)
  if not action.is_empty():action.v91_fortify=true
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Positions84.counter(e,d,self)
 if action.is_empty():action=Charges.local_counter(e,d,self)
 # Use each payable rifle opportunity before optional reserve/repositioning.
 if action.is_empty():action=rifle_fire(e,d)
 if action.is_empty():action=gun_fire(e,d,true)
 if action.is_empty():
  action=Corridors88.headquarters(e,d)
  if not action.is_empty():action.v91_hq_support=true
 if action.is_empty():action=optional_posts(e,Productive92.choose.bind(e,d))
 if action.is_empty():action=optional_posts(e,Batteries83.choose.bind(e,d))
 if action.is_empty():action=Groups92.source_watch(e,d)
 if action.is_empty():action=optional_posts(e,Reserves83.support.bind(e,d))
 if action.is_empty():
  action=Plan79.Fire.infantry_lane(e,d)
  if not action.is_empty():action.v85_rifle_lane=true
 if action.is_empty():
  action=Posts88.woods(e,d)
  if not action.is_empty():action.v91_woods=true
 if action.is_empty():
  var edge=Eastern.context(e,d)
  if not edge.is_empty():action=Eastern.activate(e,d,self,edge,false)
 if action.is_empty():action=optional_posts(e,major_point.bind(e,d))
 if action.is_empty():action=Counter.choose(e,d,self)
 if action.is_empty():action=optional_posts(e,Logistics80.guard.bind(e,d))
 if action.is_empty():action=optional_posts(e,Plan79.Fire.relocation.bind(e,d))
 if action.is_empty():action=optional_posts(e,base_urgent.bind(e,d))
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover
