extends "res://war_engine/ai/french_hard_v91.gd"
const Sortie=preload("res://war_engine/ai/french_sortie_safety.gd")

func sortie_rules():return Sortie
func declined_sortie(_e,_n):pass

func choose(view: Dictionary) -> Dictionary:
 var work=view;var e=null;var d=null;var safety=sortie_rules()
 for attempt in range(view.state.units.size()+1):
  var action=super.choose(work)
  if action.kind not in ["move","assault","fire","entrench","rest"]:return action
  if e==null:e=Rules.new(view.pack,view.state)
  var n=e.unit_index(str(action.get("unit","")))
  if not safety.local(e,n) and (not action.has("path") or not safety.local(e,n,int(action.path[-1]))):return action
  var threatened=safety.local(e,n) and e.pack.map.tiles[e.unit_cell(e.state.units[n])] not in ["forest","village"] and not safety.position_safe(e,n)
  if safety.permits(e,n,action,relocation) and (not threatened or action.kind in ["move","assault"]):return action
  if action.kind=="move":
   if d==null:d=current_defence(e)
   if safety.emergency_escape(e,d,n,action,relocation):action.v911_existing_withdrawal=true;return action
  relocation={}
  if threatened:
   var retreat=safety.fallback(e,n)
   if not retreat.is_empty():return accept(e,retreat)
  if d==null:d=current_defence(e)
  var target=Plan79.Fire.rifle_target(e,d,n,profiles.hard) if not e.cavalry(n) else ""
  if not target.is_empty():return accept(e,{"kind":"fire","unit":action.unit,"target":target})
  if e.entrench_status(n)=="ok" and e.pack.map.tiles[e.unit_cell(e.state.units[n])] in ["forest","village"]:return accept(e,{"kind":"entrench","unit":action.unit})
  if e.rally_status(n)=="ok":return accept(e,{"kind":"rally","unit":action.unit})
  declined_sortie(e,n)
  # Planning-only exclusion preserves real AP, state and other units' turns.
  work=work.duplicate(true)
  for u in work.state.units:
   if str(u.id)==str(action.unit):u.done=true
 return {"kind":"end"}
