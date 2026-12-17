extends "res://war_engine/ai/french_hard_v88.gd"
const Defence89=preload("res://war_engine/ai/french_defence_v89.gd")
const Posts89=preload("res://war_engine/ai/french_positions_v89.gd")

func create_defence():return Defence89.new()
func keep_post(e,d,n: int) -> bool:return Posts89.holding(e,d,n) or super.keep_post(e,d,n)
func prepare_positions(e,d) -> Dictionary:
 # Reinforce a garrison under concentrated fire before optional digging.
 var support=Positions84.support(e,d)
 return support if not support.is_empty() else Posts89.prepare(e,d)

func needs_preparation(view: Dictionary) -> bool:
 for u in view.state.units:
  if int(u.side)!=0 or u.done or int(u.ap)<int(view.pack.rules.entrenchment.ap) or u.get("entrenched",false) or u.morale!="stable":continue
  if str(view.pack.weapons[u.weapon].get("unit_type",""))!="infantry":continue
  var at=int(u.cell[1])*int(view.pack.map.width)+int(u.cell[0])
  if view.pack.map.tiles[at] in ["forest","village"]:return true
 return super.needs_preparation(view)

func ordinary_urgent(e,d) -> Dictionary:
 # Act before a garrison/reserve assignment spends the last exit's PA.
 if not d.alerts89.is_empty():
  var escape=Corridors88.escape(e,d)
  if not escape.is_empty():return escape
 return super.ordinary_urgent(e,d)

func optional_order(e,d,order: Callable) -> Dictionary:
 var saved={}
 for n in d.origin_links:
  if Posts89.holding(e,d,n):saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=order.call()
 for n in saved:e.state.units[n].done=saved[n]
 return action
