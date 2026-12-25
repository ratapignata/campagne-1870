extends RefCounted
# Presentation only: a separate engine forecasts deployment with a fresh
# native activation budget. It never grants AP or changes the live unit.
const Rules=preload("res://war_engine/core/engine.gd")

static func after_deployment(e,n: int) -> Dictionary:
	if not e.alive(n) or not e.artillery(n):return {}
	var u=e.state.units[n]
	if u.deployed or u.morale=="routed" or u.get("pending",false) or int(u.side)!=int(e.state.side) or e.state.finished:return {}
	var preview=Rules.new(e.pack,e.state)
	# Freeze the actual player's visibility before the hypothetical deployment.
	# A forecast must not discover a hidden blocking unit or light its counter.
	if not e.vision_cache.is_empty():preview.vision_cache=e.vision_cache.duplicate(true)
	else:
		for j in range(preview.state.units.size()):preview.visible_to(int(u.side),j)
	preview.state.units[n].deployed=true
	preview.state.units[n].ap=preview.max_ap(n)
	preview.state.units[n].done=false
	return preview.artillery_fire_cells(n)
