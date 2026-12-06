extends "res://war_engine/ai/french_hard_v78.gd"
const RiflePositions=preload("res://war_engine/ai/french_rifle_positions.gd")
const Plan79=preload("res://war_engine/ai/french_plan_v79.gd")

func needs_preparation(view: Dictionary) -> bool:
 if super.needs_preparation(view):return true
 if not view.pack.rules.support.get("enabled",false) or not view.pack.rules.support.get("strict_links",false):return false
 # Cheap gate: only living, actionable friends and observed opponents exist
 # in this observation. No full-world access or persistent planning cache.
 for u in view.state.units:
  if int(u.side)!=0 or u.done or int(u.ap)<=0 or u.morale=="routed":continue
  var w=view.pack.weapons[u.weapon]
  for foe in view.state.units:
   if int(foe.side)==0:continue
   if absi(int(foe.cell[0])-int(u.cell[0]))<=6 and absi(int(foe.cell[1])-int(u.cell[1]))<=6:return true
  if str(w.get("unit_type","")) not in ["hq","cavalry"] and not w.get("requires_deployment",false):
   for goal in view.pack.objectives:
    if str(goal.id)=="elsasshausen" and int(view.state.objective_owners.get(str(goal.id),-1))==0 and absi(int(goal.cell[0])-int(u.cell[0]))<=3 and absi(int(goal.cell[1])-int(u.cell[1]))<=3:return true
 return false

func current_defence(e):
 var d=super.current_defence(e)
 if e.strict_links():Plan79.prepare(e,d)
 return d

func urgent(e,d) -> Dictionary:
 if not e.strict_links():return super.urgent(e,d)
 var action=Plan79.headquarters(e,d,true)
 if action.is_empty():action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty():action=Plan79.headquarters(e,d)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=Plan79.battery_buffer(e,d)
 if action.is_empty():action=super.urgent(e,d)
 if action.is_empty():action=Plan79.woerth(e,d)
 if action.is_empty():
  var artillery=CurrentArtillery.choose(e,d,true)
  if not artillery.is_empty() and artillery.kind in ["fire","deploy"]:action=artillery
 if action.is_empty():action=CurrentSector.cover_battery(e,d)
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Plan79.volley(e,d,profiles.hard)
 if action.is_empty():action=RiflePositions.choose(e,d)
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover
