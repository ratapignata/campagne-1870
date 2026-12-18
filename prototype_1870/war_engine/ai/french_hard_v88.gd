extends "res://war_engine/ai/french_hard_v87.gd"
const Defence88=preload("res://war_engine/ai/french_defence_v88.gd")
const Corridors88=preload("res://war_engine/ai/french_corridors_v88.gd")
const Posts88=preload("res://war_engine/ai/french_posts_v88.gd")
const Cavalry88=preload("res://war_engine/ai/french_cavalry_v88.gd")
const EasternCavalry=preload("res://war_engine/ai/french_cavalry_eastern_edge.gd")
var source_routes88: Dictionary={}
var eastern_held: Dictionary={}

func choose(view: Dictionary) -> Dictionary:
 source_routes88={};eastern_held={}
 return super.choose(view)

func needs_preparation(view: Dictionary) -> bool:
 if int(view.state.objective_owners.get("niederwald",-1))==0 and "forest" in view.pack.map.tiles:
  for u in view.state.units:
   if int(u.side)==0 and not u.done and int(u.ap)>0 and str(view.pack.weapons[u.weapon].get("unit_type",""))=="cavalry":return true
 return super.needs_preparation(view)

func create_defence():return Defence88.new()
func keep_post(e,d,n: int) -> bool:return Fields87.keep_position(e,d,n)
func prepare_positions(_e,_d) -> Dictionary:return {}
func restore_fire(_e,_d) -> Dictionary:return {}
func optional_order(_e,_d,order: Callable) -> Dictionary:return order.call()
func fallback_urgent(e,d) -> Dictionary:return super.urgent(e,d)

func current_defence(e):
 var d=create_defence();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
 source_posts={};source_routes88={}
 for n in d.supply_guards:source_posts[str(e.state.units[n].id)]=int(d.supply_guards[n])
 for n in d.alerts88:
  if e.can_act(n):source_routes88[str(e.state.units[n].id)]={"start":e.unit_cell(e.state.units[n]),"field":Corridors88.route_field(e,d,n)}
 if not held_posts_assessed:
  held_posts_assessed=true
  for n in d.origin_links:
   if e.can_act(n) and not d.alerts88.has(n) and keep_post(e,d,n):held_posts[str(e.state.units[n].id)]=true
 var edge=EasternCavalry.context(e,d)
 if not edge.is_empty():
  for n in edge.reserves:
   if EasternCavalry.holding(e,d,n,edge):eastern_held[str(e.state.units[n].id)]=true
 return d

func progressing(action: Dictionary) -> bool:
 if action.kind!="move" or not source_routes88.has(str(action.get("unit",""))):return true
 var route=source_routes88[str(action.unit)];var dest=int(action.path[-1])
 # A blocked source has no invented route; retain native emergency logic.
 if not route.field.has(route.start):return true
 return route.field.has(dest) and int(route.field[dest])<int(route.field[route.start])

func offer(action: Dictionary,score: float,assault_target: String=""):
 if action.kind in ["move","assault","limber"] and eastern_held.has(str(action.get("unit",""))):return
 if assault_target.is_empty() and not progressing(action):return
 super.offer(action,score,assault_target)

func withdrawal(e,d) -> Dictionary:
 var action=super.withdrawal(e,d)
 if not action.is_empty() and not progressing(action):return Corridors88.escape(e,d)
 return action

func urgent(e,d) -> Dictionary:
 var edge=EasternCavalry.context(e,d)
 if edge.is_empty():return ordinary_urgent(e,d)
 # Safe waiting is intentional. Keep all other units' old priorities, but
 # do not send these two reserves back to central raids between decisions.
 var saved={}
 for n in edge.reserves:
  if EasternCavalry.holding(e,d,n,edge):saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=ordinary_urgent(e,d)
 for n in saved:e.state.units[n].done=saved[n]
 return action

func ordinary_urgent(e,d) -> Dictionary:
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
 if action.is_empty():action=prepare_positions(e,d)
 if action.is_empty():action=optional_order(e,d,CurrentSector.cover_battery.bind(e,d))
 if action.is_empty():action=optional_order(e,d,Plan79.battery_buffer.bind(e,d))
 if action.is_empty():action=optional_order(e,d,major_point.bind(e,d))
 if action.is_empty():action=optional_order(e,d,Tactics86.major_support.bind(e,d))
 if action.is_empty():action=optional_order(e,d,Positions84.support.bind(e,d))
 if action.is_empty():action=Posts88.fortify(e,d)
 if action.is_empty():
  var edge=EasternCavalry.context(e,d)
  if edge.is_empty():action=Tactics86.cavalry(e,d,self)
  else:
   action=EasternCavalry.activate(e,d,self,edge,true)
   if action.is_empty():action=EasternCavalry.other_charges(e,d,self,edge)
 if action.is_empty():action=Tactics86.earthworks(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Tactics86.local_counter(e,d,self)
 if action.is_empty():action=rifle_fire(e,d)
 if action.is_empty():action=gun_fire(e,d,true)
 if action.is_empty():action=Corridors88.headquarters(e,d)
 if action.is_empty():action=optional_order(e,d,Posts88.woods.bind(e,d))
 if action.is_empty() and not EasternCavalry.context(e,d).is_empty():action=Nieder.occupy(e,d)
 if action.is_empty():
  var edge=EasternCavalry.context(e,d)
  action=Cavalry88.stage(e,d) if edge.is_empty() else EasternCavalry.activate(e,d,self,edge,false)
 if action.is_empty():action=optional_order(e,d,Corridors88.regroup.bind(e,d))
 # Reuse real, screened firing positions before optional rear/reserve work.
 if action.is_empty():action=optional_order(e,d,Plan79.Fire.relocation.bind(e,d))
 if action.is_empty():action=restore_fire(e,d)
 if action.is_empty():action=Batteries83.choose(e,d)
 if action.is_empty():
  action=Tactics86.rifle_lane(e,d)
  if not action.is_empty():action.v85_rifle_lane=true
 if action.is_empty():
  action=RiflePositions.choose(e,d)
  if not action.is_empty():action.v85_rifle_lane=true
 if action.is_empty():action=optional_order(e,d,Reserves83.support.bind(e,d))
 if action.is_empty():action=optional_order(e,d,major_point.bind(e,d))
 if action.is_empty():action=optional_order(e,d,Logistics80.guard.bind(e,d))
 if action.is_empty():action=optional_order(e,d,fallback_urgent.bind(e,d))
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover
