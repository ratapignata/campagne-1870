extends "res://war_engine/ai/french_hard_v94.gd"
const EasternWood=preload("res://war_engine/ai/french_woodland_v942.gd")

func woodland_reposition(e,d,only: int=-1) -> Dictionary:
 # Resolve exposed positions already in the wood before admitting local spares.
 var action=super.woodland_reposition(e,d,only)
 if action.is_empty():action=EasternWood.enter(e,d,woodland94,only)
 return action
