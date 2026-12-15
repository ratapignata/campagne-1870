extends "res://war_engine/ai/french_hard_v86.gd"
const Defence87=preload("res://war_engine/ai/french_defence_v87.gd")
const Fields87=preload("res://war_engine/ai/french_positions_v87.gd")

var held_posts: Dictionary={}
var held_posts_assessed=false

func current_defence(e):
 var d=Defence87.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
 source_posts={}
 for n in d.supply_guards:source_posts[str(e.state.units[n].id)]=int(d.supply_guards[n])
 if not held_posts_assessed:
  held_posts_assessed=true
  for n in d.origin_links:
   if e.can_act(n) and Fields87.keep_position(e,d,n):held_posts[str(e.state.units[n].id)]=true
 return d

func choose(view: Dictionary) -> Dictionary:
 # Reuse the board assessment already required by the urgent planner.
 # No full-plan retry and no second independent network preparation.
 held_posts={};held_posts_assessed=false
 return super.choose(view)

func offer(action: Dictionary,score: float,assault_target: String=""):
 if action.kind in ["move","limber"] and assault_target.is_empty() and held_posts.has(str(action.get("unit",""))):return
 super.offer(action,score,assault_target)

func urgent(e,d) -> Dictionary:
 if not e.strict_links():return super.urgent(e,d)
 var action=Woerth85.occupy(e,d)
 if action.is_empty():action=Plan79.headquarters(e,d,true)
 if action.is_empty():action=Logistics80.counter(e,d,self)
 if action.is_empty():action=Positions84.fallback(e,d)
 if action.is_empty():action=Plan79.Prepared.corridor_escape(e,d)
 if action.is_empty() and Collective.emergency({"state":e.state}):action=Collective.reconnect_battery(e,d)
 if action.is_empty():action=Screen82.choose(e,d)
 if action.is_empty():action=Counter.choose(e,d,self,true)
 if action.is_empty():action=Batteries83.choose(e,d,true)
 if action.is_empty():action=CurrentSector.evacuate_gun(e,d)
 if action.is_empty():action=CurrentSector.rescue(e,d)
 if action.is_empty():action=withdrawal(e,d)
 if action.is_empty():action=Positions84.relief(e,d)
 if action.is_empty():action=Relief.choose(e,d)
 # Protect actual emergency escapes above; spend ready salvos before optional
 # travel and establish the major-point reserve while its links still work.
 if action.is_empty():action=gun_fire(e,d)
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=CurrentSector.cover_battery(e,d)
 if action.is_empty():action=Plan79.battery_buffer(e,d)
 if action.is_empty():action=major_point(e,d)
 if action.is_empty():action=Tactics86.major_support(e,d)
 if action.is_empty():action=Positions84.support(e,d)
 if action.is_empty():action=Fields87.prepare(e,d)
 if action.is_empty():action=Tactics86.cavalry(e,d,self)
 if action.is_empty():action=Tactics86.earthworks(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Tactics86.local_counter(e,d,self)
 if action.is_empty():action=rifle_fire(e,d)
 if action.is_empty():action=gun_fire(e,d,true)
 # Reuse real, screened firing positions before optional rear/reserve work.
 if action.is_empty():action=Plan79.Fire.relocation(e,d)
 if action.is_empty():action=Batteries83.choose(e,d)
 if action.is_empty():
  action=Tactics86.rifle_lane(e,d)
  if not action.is_empty():action.v85_rifle_lane=true
 if action.is_empty():
  action=RiflePositions.choose(e,d)
  if not action.is_empty():action.v85_rifle_lane=true
 if action.is_empty():action=Reserves83.support(e,d)
 if action.is_empty():action=major_point(e,d)
 if action.is_empty():action=Logistics80.guard(e,d)
 if action.is_empty():action=super.urgent(e,d)
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover
