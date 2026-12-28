extends "res://war_engine/ai/french_hard_v942.gd"
const Fire95=preload("res://war_engine/ai/french_fire_v95.gd")

func stationed_fire(e,d) -> Dictionary:
 return Fire95.ready(e,d,self,woodland94)

func woodland_reposition(e,d,only: int=-1) -> Dictionary:
 var action=super.woodland_reposition(e,d,only)
 if action.get("v942_eastern_wood",false):
  var n=e.unit_index(str(action.unit))
  if Fire95.safe_station(e,d,n,woodland94) and not Fire95.Fire.targets(e,n).is_empty():return {}
 return action

func choose(view: Dictionary) -> Dictionary:
 var work=view
 for attempt in range(view.state.units.size()+1):
  var action=super.choose(work)
  if action.kind not in ["move","limber"] or not action.has("path"):return action
  var gun=false
  for u in view.state.units:
   if str(u.id)==str(action.unit):gun=bool(view.pack.weapons[u.weapon].get("requires_deployment",false));break
  if not gun:return action
  var e=Rules.new(work.pack,work.state);var d=current_defence(e);var n=e.unit_index(str(action.unit))
  if Fire95.permits_gun_travel(e,d,n,action,self):return action
  relocation={}
  var shot=stationed_fire(e,d)
  if not shot.is_empty():return accept(e,shot)
  work=work.duplicate(true)
  for u in work.state.units:
   if str(u.id)==str(action.unit):u.done=true
 return {"kind":"end"}
