extends "res://war_engine/ai/french_hard_v87.gd"
const Defence88=preload("res://war_engine/ai/french_defence_v88.gd")
const Corridors88=preload("res://war_engine/ai/french_corridors_v88.gd")
const Posts88=preload("res://war_engine/ai/french_posts_v88.gd")
const Cavalry88=preload("res://war_engine/ai/french_cavalry_v88.gd")
var source_routes88: Dictionary={}

func choose(view: Dictionary) -> Dictionary:
 source_routes88={}
 return super.choose(view)

func current_defence(e):
 var d=Defence88.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
 source_posts={};source_routes88={}
 for n in d.supply_guards:source_posts[str(e.state.units[n].id)]=int(d.supply_guards[n])
 for n in d.alerts88:
  if e.can_act(n):source_routes88[str(e.state.units[n].id)]={"start":e.unit_cell(e.state.units[n]),"field":Corridors88.route_field(e,d,n)}
 if not held_posts_assessed:
  held_posts_assessed=true
  for n in d.origin_links:
   if e.can_act(n) and not d.alerts88.has(n) and Fields87.keep_position(e,d,n):held_posts[str(e.state.units[n].id)]=true
 return d

func progressing(action: Dictionary) -> bool:
 if action.kind!="move" or not source_routes88.has(str(action.get("unit",""))):return true
 var route=source_routes88[str(action.unit)];var dest=int(action.path[-1])
 # A blocked source has no invented route; retain native emergency logic.
 if not route.field.has(route.start):return true
 return route.field.has(dest) and int(route.field[dest])<int(route.field[route.start])

func offer(action: Dictionary,score: float,assault_target: String=""):
 if assault_target.is_empty() and not progressing(action):return
 super.offer(action,score,assault_target)

func withdrawal(e,d) -> Dictionary:
 var action=super.withdrawal(e,d)
 if not action.is_empty() and not progressing(action):return Corridors88.escape(e,d)
 return action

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
 if action.is_empty():action=Corridors88.escape(e,d)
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
 if action.is_empty():action=Posts88.fortify(e,d)
 if action.is_empty():action=Tactics86.cavalry(e,d,self)
 if action.is_empty():action=Tactics86.earthworks(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Tactics86.local_counter(e,d,self)
 if action.is_empty():action=rifle_fire(e,d)
 if action.is_empty():action=gun_fire(e,d,true)
 if action.is_empty():action=Corridors88.headquarters(e,d)
 if action.is_empty():action=Posts88.woods(e,d)
 if action.is_empty():action=Cavalry88.stage(e,d)
 if action.is_empty():action=Corridors88.regroup(e,d)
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
