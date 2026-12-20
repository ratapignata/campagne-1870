extends "res://war_engine/ai/french_hard_v85.gd"
# V85's decision order and defence model, with selected V88 acquisitions.
# No V86/V87 broad reprioritization, V89 posts or V90 group-withdrawal layer.
const ProductiveGunModel=preload("res://war_engine/ai/french_defence_v87.gd")
const Posts88=preload("res://war_engine/ai/french_posts_v88.gd")
const Corridors88=preload("res://war_engine/ai/french_corridors_v88.gd")
const Eastern=preload("res://war_engine/ai/french_cavalry_eastern_edge.gd")
const Fields87=preload("res://war_engine/ai/french_positions_v87.gd")
const Charges=preload("res://war_engine/ai/french_tactics_v86.gd")
var protected_guns: Dictionary={}
var protected_posts: Dictionary={}
var eastern_held: Dictionary={}

func choose(view: Dictionary) -> Dictionary:
 eastern_held={};protected_guns={};protected_posts={}
 return super.choose(view)

func needs_preparation(view: Dictionary) -> bool:
 if int(view.state.objective_owners.get("niederwald",-1))==0 and "forest" in view.pack.map.tiles:
  for u in view.state.units:
   if int(u.side)==0 and not u.done and int(u.ap)>0 and str(view.pack.weapons[u.weapon].get("unit_type",""))=="cavalry":return true
 return super.needs_preparation(view)

func current_defence(e):
 var d=ProductiveGunModel.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));Plan79.prepare(e,d)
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

func offer(action: Dictionary,score: float,assault_target: String=""):
 if action.kind in ["move","assault","limber"] and eastern_held.has(str(action.get("unit",""))):return
 if action.kind in ["move","limber"] and assault_target.is_empty() and protected_posts.has(str(action.get("unit",""))):return
 super.offer(action,score,assault_target)

func urgent(e,d) -> Dictionary:
 var edge=Eastern.context(e,d);var saved={}
 if not edge.is_empty():
  for n in edge.reserves:
   if Eastern.holding(e,d,n,edge):saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=v85_with_acquis(e,d)
 for n in saved:e.state.units[n].done=saved[n]
 return action

func v85_with_acquis(e,d) -> Dictionary:
 if not e.strict_links():return super.urgent(e,d)
 # Complete a vacant strongpoint occupation before optional moves or fire.
 # Recomputed from the board after loading; no mandatory new saved field.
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
 # A safe, productive battery fires before optional buffer/rear movement.
 if action.is_empty():action=gun_fire(e,d)
 if action.is_empty():
  var edge=Eastern.context(e,d)
  if edge.is_empty():action=Charges.cavalry(e,d,self)
  else:
   action=Eastern.activate(e,d,self,edge,true)
   if action.is_empty():action=Eastern.other_charges(e,d,self,edge)
 if action.is_empty():action=optional_posts(e,CurrentSector.cover_battery.bind(e,d))
 if action.is_empty():action=optional_posts(e,Plan79.battery_buffer.bind(e,d))
 if action.is_empty():action=optional_posts(e,Positions84.support.bind(e,d))
 if action.is_empty():
  action=Posts88.fortify(e,d)
  if not action.is_empty():action.v91_fortify=true
 if action.is_empty():action=Plan79.Fire.clear_lane(e,d)
 if action.is_empty():action=Plan79.recapture(e,d,self)
 if action.is_empty():action=Positions84.counter(e,d,self)
 if action.is_empty():action=Charges.local_counter(e,d,self)
 # Use each payable rifle opportunity before optional reserve/repositioning.
 if action.is_empty():action=rifle_fire(e,d)
 if action.is_empty():action=gun_fire(e,d,true)
 if action.is_empty():
  action=Corridors88.headquarters(e,d)
  if not action.is_empty():action.v91_hq_support=true
 if action.is_empty():action=optional_posts(e,Batteries83.choose.bind(e,d))
 if action.is_empty():
  action=Plan79.Fire.infantry_lane(e,d)
  if not action.is_empty():action.v85_rifle_lane=true
 if action.is_empty():
  action=Posts88.woods(e,d)
  if not action.is_empty():action.v91_woods=true
 if action.is_empty():
  var edge=Eastern.context(e,d)
  if not edge.is_empty():action=Eastern.activate(e,d,self,edge,false)
 if action.is_empty():action=optional_posts(e,Reserves83.support.bind(e,d))
 if action.is_empty():action=optional_posts(e,major_point.bind(e,d))
 if action.is_empty():action=Counter.choose(e,d,self)
 if action.is_empty():action=optional_posts(e,Logistics80.guard.bind(e,d))
 if action.is_empty():action=optional_posts(e,Plan79.Fire.relocation.bind(e,d))
 if action.is_empty():action=optional_posts(e,base_urgent.bind(e,d))
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover

func optional_posts(e,order: Callable) -> Dictionary:
 var saved={}
 for n in range(e.state.units.size()):
  if protected_posts.has(str(e.state.units[n].id)):saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=order.call()
 for n in saved:e.state.units[n].done=saved[n]
 return action

func base_urgent(e,d) -> Dictionary:return super.urgent(e,d)

# Keep the V88 paid approach -> existing charge continuation without importing
# V86's entire decision order or changing the native charge movement rules.
func accept(e,action: Dictionary) -> Dictionary:
 if not action.has("v86_charge_target"):return super.accept(e,action)
 var n=e.unit_index(action.unit);var target=str(action.v86_charge_target);action.erase("v86_charge_target")
 relocation={"kind":"v86_battery_charge","unit":action.unit,"target":target,"path":action.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[n].ap)-e.path_cost(action.path,n)}
 return action

func continue_relocation(e) -> Dictionary:
 if str(relocation.get("kind",""))!="v86_battery_charge":return super.continue_relocation(e)
 var plan=relocation;relocation={};var n=e.unit_index(str(plan.unit));var j=e.unit_index(str(plan.target))
 if n<0 or j<0 or int(plan.turn)!=int(e.state.turn) or int(plan.side)!=int(e.state.side) or e.unit_cell(e.state.units[n])!=int(plan.path[-1]) or int(e.state.units[n].ap)!=int(plan.ap):return {}
 var d=current_defence(e)
 if not Charges.charge_forecast(e,d,self,n,j).allowed:return {}
 return {"kind":"assault","unit":e.state.units[n].id,"target":e.state.units[j].id}

func retained_post(e,d,n: int) -> bool:
 if not Fields87.keep_position(e,d,n):return false
 if e.artillery(n) or not e.objective_at(e.unit_cell(e.state.units[n])).is_empty():return true
 # A calm covered post prepares for future contact. A near observed enemy
 # behind a blocked lane must not freeze V85's paid move into useful range.
 if d.enemy_distance(e,e.unit_cell(e.state.units[n]))>int(e.weapon(n).range):return true
 var u=e.state.units[n];var ap=int(u.ap);var done=bool(u.done)
 u.ap=e.max_ap(n);u.done=false
 var useful=not Plan79.Fire.targets(e,n).is_empty()
 u.ap=ap;u.done=done
 return useful
