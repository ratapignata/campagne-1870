extends "res://war_engine/ai/french_hard_v91_1.gd"
# French Hard decisions only. Native rules and Normal remain unchanged.
const Safe92=preload("res://war_engine/ai/french_sortie_safety_v92.gd")
const Groups92=preload("res://war_engine/ai/french_coordination_v92.gd")
const Help92=preload("res://war_engine/ai/french_support_v92.gd")
const Productive92=preload("res://war_engine/ai/french_batteries_v90.gd")
func sortie_rules():return Safe92
# Holding a regiment is a planning choice, not a live done/AP mutation.
# Reopen it for changed observed threats, native links/exits, an affordable
# volley, preparations or Wœrth relief. No enemy outside the view is consulted.
var held_sorties: Dictionary={}
var held_phase: String=""
var held_enemy: String=""
func sortie_context(e,n: int) -> String:
 var u=e.state.units[n];var at=e.unit_cell(u);var exits=[];var escape=e.retreat_escape(n)
 for next in e.neighbours(at):
  if escape.has(next) and e.unit_at(next)<0 and e.step_cost(n,at,next)>=0:exits.append(next)
 exits.sort()
 return JSON.stringify([u.cell,u.ap,u.strength,u.morale,u.cohesion,u.get("command_ok",true),u.get("supply_ok",true),u.get("encircled",false),exits])
func held_targets(e,n: int) -> String:
 var ids=[]
 if not e.cavalry(n):
  for j in Plan79.Fire.targets(e,n):ids.append(str(e.state.units[j].id))
 ids.sort();return JSON.stringify(ids)
func declined_sortie(e,n):held_sorties[str(e.state.units[n].id)]={"context":sortie_context(e,n),"targets":held_targets(e,n)}
func choose(view: Dictionary) -> Dictionary:
 var phase=str(view.state.turn)+":"+str(view.state.side);var foes=[]
 for u in view.state.units:
  if int(u.side)!=int(view.state.side):foes.append(u)
 var enemy=JSON.stringify(foes)
 if phase!=held_phase or enemy!=held_enemy:held_sorties={}
 held_phase=phase;held_enemy=enemy
 if held_sorties.is_empty():return super.choose(view)
 var e=Rules.new(view.pack,view.state);var work=view.duplicate(true)
 for id in held_sorties.keys():
  var n=e.unit_index(id)
  if n<0 or not e.can_act(n) or sortie_context(e,n)!=str(held_sorties[id].context):held_sorties.erase(id);continue
  var reopen=held_targets(e,n)!=str(held_sorties[id].targets)
  reopen=reopen or e.rally_status(n)=="ok" or e.entrench_status(n)=="ok" and e.pack.map.tiles[e.unit_cell(e.state.units[n])] in ["forest","village"]
  if not reopen:
   for goal in e.objective_definitions():
    if str(goal.id)!="elsasshausen" or e.objective_owner(goal)!=int(e.state.side) or e.unit_at(e.objective_cell(goal))>=0 or e.distance(e.unit_cell(e.state.units[n]),e.objective_cell(goal))>4:continue
    if e.reach(n).costs.has(e.objective_cell(goal)):reopen=true;break
  if reopen:held_sorties.erase(id)
  else:work.state.units[n].done=true
 return super.choose(work)

func current_defence(e):
 var d=super.current_defence(e)
 protected_posts.merge(Groups92.screens(e,d))
 return d
func urgent(e,d) -> Dictionary:
 var extraction=Safe92.extract_order(e)
 if not extraction.is_empty():return extraction
 return super.urgent(e,d)

func v85_with_acquis(e,d) -> Dictionary:
 if not e.strict_links():return base_urgent(e,d)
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
 if action.is_empty():action=Groups92.withdrawal(e,d)
 if action.is_empty():action=Help92.early_relief(e,d)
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
 if action.is_empty():action=Help92.escort(e,d)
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
 if action.is_empty():action=Groups92.source_watch(e,d)
 if action.is_empty():action=optional_posts(e,Reserves83.support.bind(e,d))
 if action.is_empty():
  action=Plan79.Fire.infantry_lane(e,d)
  if not action.is_empty():action.v85_rifle_lane=true
 if action.is_empty():
  action=Posts88.woods(e,d)
  if not action.is_empty():action.v91_woods=true
 if action.is_empty():
  var edge=Eastern.context(e,d)
  if not edge.is_empty():action=Eastern.activate(e,d,self,edge,false)
 if action.is_empty():action=optional_posts(e,major_point.bind(e,d))
 if action.is_empty():action=Counter.choose(e,d,self)
 if action.is_empty():action=optional_posts(e,Logistics80.guard.bind(e,d))
 if action.is_empty():action=optional_posts(e,Plan79.Fire.relocation.bind(e,d))
 if action.is_empty():action=optional_posts(e,base_urgent.bind(e,d))
 if action.is_empty():action=late_batteries(e,d)
 if action.has("logistics_target"):return action
 var cover=Plan79.covering_volley(e,d,action)
 return action if cover.is_empty() else cover

# Productive return supplements the existing planner; it must not replace
# an established V85 position or chase a target on the arrival activation.
func late_batteries(e,d) -> Dictionary:
 var saved={}
 for n in d.origin_links:
  if e.artillery(n) and int(e.state.turn)<=int(e.state.units[n].get("arrival_turn",1)):
   saved[n]=e.state.units[n].done;e.state.units[n].done=true
 var action=optional_posts(e,Productive92.choose.bind(e,d))
 for n in saved:e.state.units[n].done=saved[n]
 return action
