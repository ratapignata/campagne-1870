extends "res://war_engine/ai/french_defence_v85.gd"
const Fire87=preload("res://war_engine/ai/french_fire_plan.gd")

func battery_needs_shelter(e,n: int,pos: int) -> bool:
 if not super.battery_needs_shelter(e,n,pos):return false
 var u=e.state.units[n]
 # Historical attrition alone must not uproot a still-productive gun. The
 # existing half-strength boundary keeps badly depleted crews on the old
 # shelter policy. Actual assault/fire danger and liaison loss still escape.
 if pos!=e.unit_cell(u) or u.morale!="stable" or float(u.strength)<=float(u.initial_strength)*0.5:return true
 if not u.get("command_ok",true) or not u.get("supply_ok",true) or u.get("encircled",false) or battery_exposed(e,n,pos):return true
 var ap=int(u.ap);var deployed=bool(u.deployed);var done=bool(u.done)
 u.ap=e.max_ap(n);u.deployed=true;u.done=false
 var useful=not Fire87.targets(e,n).is_empty()
 u.ap=ap;u.deployed=deployed;u.done=done
 return not useful
