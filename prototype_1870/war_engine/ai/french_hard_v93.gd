extends "res://war_engine/ai/french_hard_v91.gd"
# Restore the measured V85/V88 decision order. V92's broad optional
# reprioritization is not imported. Global safety is a narrow planning layer.
const Global93=preload("res://war_engine/ai/french_encirclement_v93.gd")
const Defence93=preload("res://war_engine/ai/french_defence_v93.gd")
const Cavalry93=preload("res://war_engine/ai/french_sortie_safety_v92.gd")
const Relief93=preload("res://war_engine/ai/french_relief_v93.gd")

func current_defence(e):
 var d=Defence93.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
 source_posts={}
 for n in d.supply_guards:source_posts[str(e.state.units[n].id)]=int(d.supply_guards[n])
 for n in d.origin_links:
  if e.can_act(n) and retained_post(e,d,n):
   protected_posts[str(e.state.units[n].id)]=true
   if e.artillery(n):protected_guns[str(e.state.units[n].id)]=true
 var edge=Eastern.context(e,d)
 if not edge.is_empty():
  for n in edge.reserves:
   if Eastern.holding(e,d,n,edge):eastern_held[str(e.state.units[n].id)]=true
 return d

func v85_with_acquis(e,d) -> Dictionary:
 if not e.strict_links():return super.v85_with_acquis(e,d)
 var occupation=Woerth85.occupy(e,d)
 if not occupation.is_empty():occupation.v93_relief_occupy=true;return occupation
 var headquarters_escape=Plan79.headquarters(e,d,true)
 if not headquarters_escape.is_empty():return headquarters_escape
 var relief=Relief93.choose(e,d)
 if not relief.is_empty():return relief
 var extraction=Cavalry93.extract_order(e)
 if not extraction.is_empty():return extraction
 # Preserve V85's covered local second line before the new distant-outpost
 # fallback; anticipation must not throw away a firing position near the goal.
 var local_escape=Positions84.fallback(e,d)
 if not local_escape.is_empty():return local_escape
 var escape=Global93.retreat(e,d)
 if not escape.is_empty():return escape
 return super.v85_with_acquis(e,d)

func choose(view: Dictionary) -> Dictionary:
 var work=view;var e=null;var d=null
 for attempt in range(view.state.units.size()+1):
  var action=super.choose(work)
  if action.kind not in ["move","assault"]:return action
  if e==null:e=Rules.new(view.pack,view.state);d=current_defence(e)
  var n=e.unit_index(str(action.get("unit","")))
  var coordinated=action.get("v93_coordinated_relief",false) or action.get("v93_relief_stage",false) or action.get("v93_relief_occupy",false)
  var allowed=coordinated or Global93.permits(e,d,n,action)
  if allowed and e.cavalry(n):allowed=Cavalry93.permits(e,n,action,relocation)
  if allowed:return action
  if action.kind=="move" and Cavalry93.emergency_escape(e,d,n,action,relocation):action.v911_existing_withdrawal=true;return action
  relocation={}
  if e.cavalry(n) and hold_rejected_cavalry(e,d,n):
   work=work.duplicate(true)
   for held in work.state.units:
    if str(held.id)==str(action.unit):held.done=true
   continue
  if e.cavalry(n):
   var safe=Cavalry93.fallback(e,n)
   if not safe.is_empty():return accept(e,safe)
  var escape=Global93.retreat(e,d,n)
  if not escape.is_empty():return accept(e,escape)
  var target=Plan79.Fire.rifle_target(e,d,n,profiles.hard) if not e.cavalry(n) else ""
  if not target.is_empty():return accept(e,{"kind":"fire","unit":action.unit,"target":target})
  if e.entrench_status(n)=="ok" and e.pack.map.tiles[e.unit_cell(e.state.units[n])] in ["forest","village"]:return accept(e,{"kind":"entrench","unit":action.unit})
  if e.rally_status(n)=="ok":return accept(e,{"kind":"rally","unit":action.unit})
  # Temporary planning exclusion only. AP, save state and live done are intact.
  work=work.duplicate(true)
  for u in work.state.units:
   if str(u.id)==str(action.unit):u.done=true
 return {"kind":"end"}

# Default false preserves the archived V93 policy. Only a newer controller
# can retain an already safe cavalry post after an unsafe order is declined.
func hold_rejected_cavalry(_e,_d,_n: int) -> bool:
 return false
