extends "res://war_engine/ai/french_hard_v85.gd"
const Tactics86=preload("res://war_engine/ai/french_tactics_v86.gd")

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
 if not Tactics86.charge_forecast(e,d,self,n,j).allowed:return {}
 return {"kind":"assault","unit":e.state.units[n].id,"target":e.state.units[j].id}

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
