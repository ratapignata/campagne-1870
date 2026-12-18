extends "res://war_engine/ai/french_hard_v89.gd"
const Defence90=preload("res://war_engine/ai/french_defence_v90.gd")
const Retreat90=preload("res://war_engine/ai/french_retreat_v90.gd")
const Depth90=preload("res://war_engine/ai/french_depth_v90.gd")
const Batteries90=preload("res://war_engine/ai/french_batteries_v90.gd")
func create_defence():return Defence90.new()
func keep_post(e,d,n: int) -> bool:return d.screens90.has(n) or d.depth90.has(n) or super.keep_post(e,d,n)
func prepare_positions(e,d) -> Dictionary:
 var action=Positions84.support(e,d)
 if action.is_empty():action=Depth90.choose(e,d)
 return Posts89.prepare(e,d) if action.is_empty() else action
func restore_fire(e,d) -> Dictionary:return Batteries90.choose(e,d)
func ordinary_urgent(e,d) -> Dictionary:
 var action=Retreat90.choose(e,d)
 return super.ordinary_urgent(e,d) if action.is_empty() else action
func optional_order(e,d,order: Callable) -> Dictionary:
 var saved={}
 for n in d.origin_links:
  if d.screens90.has(n) or d.depth90.has(n):saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=super.optional_order(e,d,order)
 for n in saved:e.state.units[n].done=saved[n]
 return action
