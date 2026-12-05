extends "res://war_engine/ai/v75_normal_ai.gd"
# French Hard: V75 reference decisions plus narrow, native-legal safeguards.
const Relief=preload("res://war_engine/ai/french_garrison_relief.gd")
const Collective=preload("res://war_engine/ai/french_collective.gd")
const CurrentDefence=preload("res://war_engine/ai/french_defence.gd")
const CurrentSector=preload("res://war_engine/ai/french_sector_plan.gd")
const CurrentArtillery=preload("res://war_engine/ai/french_artillery.gd")
const Safety=preload("res://war_engine/ai/french_battery_safety.gd")
const Counter=preload("res://war_engine/ai/french_counterattacks.gd")
const Nieder=preload("res://war_engine/ai/french_niederwald.gd")
func current_defence(e):
 var d=CurrentDefence.new();d.prepare(e,Support.strict_networks(e,int(e.state.side)));return d
func urgent(e,d) -> Dictionary:
 var action={}
 if Collective.emergency({"state":e.state}):
  var targets=Collective.cutting_targets(e,d)
  action=Collective.counter(e,d,self,targets)
  if action.is_empty():action=Collective.headquarters(e,d)
  if action.is_empty():action=Collective.reconnect_battery(e,d)
  if action.is_empty():action=Collective.regroup(e,d)
 if action.is_empty():action=Nieder.occupy(e,d)
 if action.is_empty():action=Counter.choose(e,d,self,true)
 if action.is_empty():action=Relief.choose(e,d)
 if not action.is_empty():return action
 # Keep the specific low-crew shelter correction without importing the whole
 # V77 battery movement policy into healthy V75 batteries.
 var saved={};var injured=false
 for n in d.origin_links:
  if not e.artillery(n):continue
  var u=e.state.units[n];saved[n]=u.done
  if not Safety.needs_shelter(e,n,e.unit_cell(u)):u.done=true
  elif e.can_act(n):injured=true
 if injured:action=CurrentSector.evacuate_gun(e,d)
 for n in saved:e.state.units[n].done=saved[n]
 return action
func needs_preparation(view: Dictionary) -> bool:
 if Collective.emergency(view):return true
 if Relief.possible(view):return true
 # Only prepare optional local counters when a visible enemy is near a gun/HQ.
 for ally in view.state.units:
  if int(ally.side)!=0:continue
  var w=view.pack.weapons[ally.weapon]
  if str(w.get("unit_type",""))!="hq" and not w.get("requires_deployment",false):continue
  for foe in view.state.units:
   if int(foe.side)!=0 and absi(int(foe.cell[0])-int(ally.cell[0]))<=3 and absi(int(foe.cell[1])-int(ally.cell[1]))<=4:return true
 var wood=-1
 for goal in view.pack.objectives:
  if str(goal.id)=="niederwald":wood=int(goal.cell[1])*int(view.pack.map.width)+int(goal.cell[0])
 var occupied=false;var candidate=false
 for u in view.state.units:
  if int(u.side)!=0:continue
  var weapon=view.pack.weapons[u.weapon];var kind=str(weapon.get("unit_type",""));var gun=bool(weapon.get("requires_deployment",false))
  if gun and float(u.get("casualties",0))/maxf(1,float(u.initial_strength))>=float(view.pack.rules.morale.major_losses) and int(u.ap)>0 and not u.done:return true
  if kind in ["hq","cavalry"] or gun:continue
  var pos=int(u.cell[1])*int(view.pack.map.width)+int(u.cell[0])
  if pos==wood:occupied=true
  if not u.done and int(u.ap)>0:candidate=true
 return not occupied and candidate
func evacuate_only(e,d,n: int) -> Dictionary:
 var saved={}
 for k in d.origin_links:
  if e.artillery(k) and k!=n:saved[k]=e.state.units[k].done;e.state.units[k].done=true
 var order=CurrentSector.evacuate_gun(e,d)
 for k in saved:e.state.units[k].done=saved[k]
 return order
func accept(e,action: Dictionary) -> Dictionary:
 relocation={}
 if action.has("counter_target"):
  var n=e.unit_index(action.unit);var target=str(action.counter_target);action.erase("counter_target")
  relocation={"kind":"defensive_counter","unit":action.unit,"target":target,"path":action.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[n].ap)-e.path_cost(action.path,n)}
 if action.kind=="limber":
  var n=e.unit_index(action.unit)
  relocation={"unit":action.unit,"path":action.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[n].ap)-int(e.weapon(n).deployment_ap)}
 return action
func choose(view: Dictionary) -> Dictionary:
 settings=profiles.hard;offensive=false;hard_planning=true;hard_defensive=true;hard_offensive=false
 var e=null;var d=null
 var pending=not relocation.is_empty() and int(relocation.get("turn",-1))==int(view.state.turn) and int(relocation.get("side",-1))==int(view.state.side)
 if needs_preparation(view) and (not pending or Collective.emergency(view)):
  e=Rules.new(view.pack,view.state);d=current_defence(e)
  var guarded=urgent(e,d)
  if not guarded.is_empty():defence=d;return accept(e,guarded)
 var action=super.choose(view)
 var gun_order=false
 if action.kind in ["limber","move"]:
  for u in view.state.units:
   if str(u.id)==str(action.unit):gun_order=bool(view.pack.weapons[u.weapon].get("requires_deployment",false));break
 if gun_order:
  if e==null:e=Rules.new(view.pack,view.state);d=current_defence(e)
  var n=e.unit_index(action.unit);var start=e.unit_cell(e.state.units[n])
  if e.artillery(n):
   if d.battery_exposed(e,n,start) and (d.battery_exposed(e,n,int(action.path[-1])) or d.battery_route_exposure(e,n,action.path)<0):
    var safe=evacuate_only(e,d,n)
    if not safe.is_empty():return accept(e,safe)
   if action.kind=="limber" and not Safety.assault_exposed(e,d,n,start) and not Safety.smallarms_exposed(e,d,n,start) and not Safety.needs_shelter(e,n,start):
    var shot=CurrentArtillery.choose(e,d,true)
    if not shot.is_empty() and shot.kind=="fire" and shot.unit==action.unit:return accept(e,shot)

 return action

func continue_relocation(e) -> Dictionary:
 if str(relocation.get("kind",""))!="defensive_counter":
  if not relocation.is_empty():
   var n=e.unit_index(str(relocation.unit))
   if n>=0 and e.artillery(n) and int(relocation.get("turn",-1))==int(e.state.turn) and int(relocation.get("side",-1))==int(e.state.side):
    var d=current_defence(e);var destination=int(relocation.path[-1])
    if d.battery_exposed(e,n,destination) or d.battery_route_exposure(e,n,relocation.path)<0:
     relocation={};return {}
  return super.continue_relocation(e)
 var plan=relocation;relocation={};var n=e.unit_index(str(plan.unit));var target=e.unit_index(str(plan.target))
 if n<0 or target<0 or not e.can_act(n) or int(e.state.turn)!=int(plan.turn) or int(e.state.side)!=int(plan.side):return {}
 var u=e.state.units[n]
 if not u.get("command_ok",true) or not u.get("supply_ok",true) or e.unit_cell(u)!=int(plan.path[-1]) or int(u.ap)!=int(plan.ap) or e.assault_status(n,target)!="ok" or defence.needs_withdrawal(e,n,e.unit_cell(u)) or Counter.relevance(e,defence,target)<=0:return {}
 var forecast=assault_forecast(e,n,target)
 if float(forecast.ratio)>=float(forecast.minimum) and float(forecast.response)+e.defence_power_against(target,n)*float(e.pack.rules.assault.loss_rate)<=float(u.strength)*0.25:return {"kind":"assault","unit":u.id,"target":e.state.units[target].id}
 return {}
