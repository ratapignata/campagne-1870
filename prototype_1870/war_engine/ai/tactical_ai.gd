extends RefCounted
# Decisions consume a sanitized observation only. No access to the live engine.
const Rules=preload("res://war_engine/ai/planning_engine.gd")
const FrenchHard942=preload("res://war_engine/ai/french_hard_v942.gd")
const FrenchCounter=preload("res://war_engine/ai/french_counterattacks.gd")
const FrenchNiederwald=preload("res://war_engine/ai/french_niederwald.gd")
const FrenchPrepared=preload("res://war_engine/ai/french_prepared_defence.gd")
const FrenchSectorPlan=preload("res://war_engine/ai/french_sector_plan.gd")
const FrenchFirePlan=preload("res://war_engine/ai/french_fire_plan.gd")
const FrenchBatteries=preload("res://war_engine/ai/french_batteries.gd")
const FrenchArtillery=preload("res://war_engine/ai/french_artillery.gd")
const FrenchNormal75=preload("res://war_engine/ai/v75_normal_ai.gd")
const FrenchDefence=preload("res://war_engine/ai/french_defence.gd")
const Normal4311=preload("res://war_engine/ai/v4311_ai.gd")
const Legacy=preload("res://war_engine/ai/legacy_ai.gd")
const Support=preload("res://war_engine/core/support.gd")
const Intel=preload("res://war_engine/core/intel.gd")
var profiles: Dictionary={}
var mean_rng=RandomNumberGenerator.new()
var ranked: Array=[]
var settings: Dictionary={}
var tactic=0
var offensive=false
var urgency=1.0
var signature=""
var relocation: Dictionary={}
var mobile_threats: Dictionary={}
var hard_planning=false
var objective_pressure: Dictionary={}
var enemy_screen: Dictionary={}
var bridge_targets: Dictionary={}
var normal_brain
var french_normal_brain
var french_hard_brain
var operation_goals: Dictionary={}
var hard_offensive=false
var battery_targets: Dictionary={}
var hard_defensive=false
var defence
func choose(view: Dictionary) -> Dictionary:
	var difficulty=str(view.state.get("ai_difficulty","legacy"))
	# French Normal is the frozen V75 Hard policy.
	# Prussian Normal retains its V43.11 policy below. No rule or stat override.
	if difficulty=="medium" and int(view.state.side)==0 and str(view.pack.id)=="regimental_trial_v43":
		if french_normal_brain==null:
			french_normal_brain=FrenchNormal75.new()
			french_normal_brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
		french_normal_brain.relocation=relocation.duplicate(true)
		var french_view=view.duplicate(true);french_view.state.ai_difficulty="hard"
		var decision=french_normal_brain.choose(french_view)
		relocation=french_normal_brain.relocation.duplicate(true)
		return decision
	# French Hard extends the measured V75 reference, independently of Normal.
	if difficulty=="hard" and int(view.state.side)==0 and str(view.pack.id)=="regimental_trial_v43":
		if french_hard_brain==null:
			french_hard_brain=FrenchHard942.new()
			french_hard_brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
		french_hard_brain.relocation=relocation.duplicate(true)
		var decision=french_hard_brain.choose(view)
		relocation=french_hard_brain.relocation.duplicate(true);defence=french_hard_brain.defence
		settings=french_hard_brain.settings;hard_defensive=true;hard_planning=true;hard_offensive=false;offensive=false
		return decision
	# Normal is exactly the former V43.11 Hard policy, including relocation state.
	if difficulty=="medium":
		if normal_brain==null:
			normal_brain=Normal4311.new()
			normal_brain.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v4311.json"))
		normal_brain.relocation=relocation.duplicate(true)
		var normal_view=view.duplicate(true);normal_view.state.ai_difficulty="hard"
		var chosen=normal_brain.choose(normal_view);relocation=normal_brain.relocation.duplicate(true)
		return chosen
	if difficulty=="legacy" or not profiles.has(difficulty):return Legacy.new().choose(view)
	settings=profiles[difficulty];tactic=int(view.state.get("ai_style",0));ranked=[]
	var e=Rules.new(view.pack,view.state)
	hard_planning=difficulty=="hard";mobile_threats={}
	offensive=int(e.pack.ai.get("attacking_side",-1))==int(e.state.side)
	hard_offensive=hard_planning and offensive and str(e.pack.id)=="regimental_trial_v43"
	hard_defensive=hard_planning and not offensive and int(e.state.side)==0 and str(e.pack.id)=="regimental_trial_v43"
	defence=null
	var networks={}
	if hard_defensive:
		networks=Support.strict_networks(e,int(e.state.side)) if e.strict_links() else {}
		defence=FrenchDefence.new();defence.prepare(e,networks)
	objective_pressure={};enemy_screen={};battery_targets={}
	for j in range(e.state.units.size()):
		if int(e.state.units[j].side)!=int(e.state.side) and e.state.units[j].morale!="routed":
			var pos=e.unit_cell(e.state.units[j])
			enemy_screen[pos]=6 if e.state.units[j].get("entrenched",false) else 3
	if hard_defensive:
		var protection=FrenchPrepared.headquarters_escape(e,defence)
		if protection.is_empty():protection=FrenchPrepared.corridor_escape(e,defence)
		if not protection.is_empty():
			relocation={}
			return protection
		var rescue=FrenchSectorPlan.rescue(e,defence)
		if not rescue.is_empty():
			relocation={}
			return rescue
	var continuation=continue_relocation(e)
	if not continuation.is_empty():return continuation
	if hard_defensive:
		var counter=FrenchCounter.choose(e,defence,self,true)
		if not counter.is_empty():return counter_order(e,counter)
		var battery_order=FrenchSectorPlan.evacuate_gun(e,defence)
		if not battery_order.is_empty():
			if battery_order.kind=="limber":
				var gun=e.unit_index(battery_order.unit)
				relocation={"unit":battery_order.unit,"path":battery_order.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[gun].ap)-int(e.weapon(gun).deployment_ap)}
			return battery_order
		battery_order=FrenchArtillery.choose(e,defence,true)
		if not battery_order.is_empty():return battery_order
		counter=FrenchCounter.choose(e,defence,self)
		if not counter.is_empty():return counter_order(e,counter)
		var escort=FrenchSectorPlan.cover_battery(e,defence)
		if not escort.is_empty():return escort
		var wood_garrison=FrenchNiederwald.occupy(e,defence)
		if not wood_garrison.is_empty():return wood_garrison
		var wood_support=FrenchNiederwald.support_order(e,defence)
		if not wood_support.is_empty():return wood_support
		var occupation=FrenchSectorPlan.occupy_woerth(e,defence)
		if not occupation.is_empty():return occupation
		# Free an existing cannon lane before its infantry screen spends AP.
		battery_order=FrenchFirePlan.clear_lane(e,defence)
		if not battery_order.is_empty():return battery_order
		battery_order={}
		if battery_order.is_empty():
			var rifle_order=FrenchFirePlan.infantry_lane(e,defence)
			if not rifle_order.is_empty():
				var infantry=e.unit_index(rifle_order.unit)
				var cost=e.step_cost(infantry,int(rifle_order.path[0]),int(rifle_order.path[-1]))
				relocation={"kind":"rifle_lane","unit":rifle_order.unit,"path":rifle_order.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[infantry].ap)-cost}
				return rifle_order
		if battery_order.is_empty():battery_order=FrenchFirePlan.relocation(e,defence)
		if not battery_order.is_empty():
			if battery_order.kind=="limber":
				var gun=e.unit_index(battery_order.unit)
				relocation={"unit":battery_order.unit,"path":battery_order.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[gun].ap)-int(e.weapon(gun).deployment_ap)}
			return battery_order
		var preparation=FrenchPrepared.fortify(e,defence)
		if not preparation.is_empty():return preparation
		var volley=FrenchPrepared.rifle_volley(e,defence,settings)
		if not volley.is_empty():return volley
	operation_goals={}
	if hard_offensive:
		for k in range(e.state.units.size()):
			if int(e.state.units[k].side)==int(e.state.side):operation_goals[k]=operational_goal(e,k)
	bridge_targets=bridgehead_targets(e) if hard_planning and offensive else {}
	urgency=1.0+0.6*float(e.state.turn)/maxf(1,float(e.pack.rules.turns))
	if hard_planning and offensive and e.controlled_value(int(e.state.side))<e.objective_value_total()/2:
		urgency+=0.25+0.35*float(e.state.turn)/maxf(1,float(e.pack.rules.turns))
	# Stable variation depends only on public/observed state, never on battle RNG.
	signature=JSON.stringify(view.state)
	var fields={}
	if hard_offensive:
		for k in operation_goals:
			if int(operation_goals[k])<0:operation_goals[k]=mission_goal(e,int(k),fields)
	if not hard_defensive:networks=Support.strict_networks(e,int(e.state.side)) if e.strict_links() else {}
	var observed=view.get("observed_cells",{});var scout_cache={}
	for n in range(e.state.units.size()):
		if not e.can_act(n):continue
		var u=e.state.units[n];var start=e.unit_cell(u);var goal=mission_goal(e,n,fields)
		var withdrawing=hard_defensive and defence.needs_withdrawal(e,n,start)
		var field_key=str(u.weapon)+"/"+e.formation(n)+"/"+str(goal)
		if not fields.has(field_key):fields[field_key]=approach_distances(e,goal,n)
		var field=fields[field_key]
		if e.rally_status(n)=="ok":offer({"kind":"rally","unit":u.id},float(settings.rally)+(40 if u.morale=="routed" else 0))
		if u.morale=="routed":continue
		if e.rest_status(n)=="ok":
			offer({"kind":"rest","unit":u.id},130.0 if int(u.get("ammo_level",0))==2 else 32.0)
		var desired=Legacy.new().desired_formation(e,n,goal)
		if hard_defensive and not e.artillery(n) and not e.cavalry(n) and not e.headquarters(n):
			if float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)<=0.65 or e.distance(start,goal)<=2 and e.enemy_distance(n,start)>int(e.weapon(n).range)+1:desired="line"
		if e.formation_status(n,desired)=="ok":
			# Keep enough AP to use the firing formation immediately.
			var nearby=e.enemy_distance(n,start)<=int(e.weapon(n).range)
			var useful=not nearby or int(u.ap)>=int(e.pack.rules.formations.change_ap)+int(e.weapon(n).ap)
			var prepare_line=hard_defensive and e.formation(n)=="column" and e.enemy_distance(n,start)<=int(e.weapon(n).range)+1
			if prepare_line:useful=true
			if useful:offer({"kind":"formation","unit":u.id,"formation":desired},float(settings.formation)*(0.55 if offensive and desired=="skirmish" else 1.0)+(150.0 if prepare_line else 0.0))
		for j in range(e.state.units.size()):
			if e.fire_status(n,j)=="ok":
				var loss=mean_loss(e,n,j);var response=mean_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
				var score=float(settings.fire)+loss*float(settings.damage)-response*float(settings.return_risk)
				if e.unit_cell(e.state.units[j])==goal:score+=float(settings.objective_target)
				if hard_offensive:score+=45.0 if not e.artillery(n) else 65.0
				if hard_defensive:
					score+=defence.target_value(e,n,j)
					if not withdrawing and not e.headquarters(n) and (u.get("entrenched",false) or float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)>0.65):score+=90.0
				score+=float(settings.get("focus_fire",0))*friends_near(e,n,e.unit_cell(e.state.units[j]))
				if offensive:
					score+=target_priority(e,j)+operation_target(e,j)
					if e.artillery(n):score+=(55.0 if hard_planning else 35.0)+preparation_value(e,n,j)+artillery_target_value(e,n,j)+float(bridge_targets.get(j,0.0))
				elif hard_planning and e.artillery(n):score+=preparation_value(e,n,j)
				offer({"kind":"fire","unit":u.id,"target":e.state.units[j].id},score)
			if e.assault_status(n,j)=="ok":
				var forecast=assault_forecast(e,n,j)
				var response=float(forecast.response);var ratio=float(forecast.ratio);var minimum_ratio=float(forecast.minimum)
				if ratio>=minimum_ratio:
					# Melee does not consume ammunition. Do not abandon an already
					# accepted infantry assault merely to refill an empty ammo level.
					if hard_planning and offensive and not e.cavalry(n) and not e.headquarters(n):
						var charging_unit=str(u.id)
						ranked=ranked.filter(func(item):return item.action.kind!="rest" or str(item.action.get("unit",""))!=charging_unit)
					var score=float(settings.assault)+(30.0*urgency if offensive else 0.0)+minf(2.0,ratio)*float(settings.ratio_value)-response*float(settings.return_risk)
					if hard_offensive and int(e.state.turn)>=4 and not e.cavalry(n) and not e.headquarters(n):score+=float(settings.get("assault_commitment",0))
					if e.unit_cell(e.state.units[j])==goal:score+=float(settings.objective_target)
					if offensive:score+=target_priority(e,j)+float(bridge_targets.get(j,0.0))+operation_target(e,j)
					if hard_defensive:
						var counter=defence.counterattack_value(e,n,j)
						score+=counter+(150.0 if counter>0 else 0.0)
					offer({"kind":"assault","unit":u.id,"target":e.state.units[j].id},score)
		var ready_battery=false
		if e.artillery(n) and not u.deployed and (int(u.ap)>=int(e.weapon(n).deployment_ap)+int(e.weapon(n).ap) or (hard_planning or offensive) and int(u.ap)>=int(e.weapon(n).deployment_ap)):
			u.deployed=true;u.ap-=int(e.weapon(n).deployment_ap)
			if best_fire(e,n)>0:
				ready_battery=(hard_offensive or hard_defensive) and not withdrawing and e.enemy_distance(n,start)>1 and threat(e,n)<maxf(100,float(u.strength)*0.35) and (hard_defensive or not has_bridge_mission(e,n) or bridge_fire(e,n)>0)
				offer({"kind":"deploy","unit":u.id},float(settings.deploy)+(45 if offensive else 0)+(300.0 if ready_battery else 0.0))
			elif (hard_planning or offensive) and best_fire(e,n,true)>0:
				# At a 3-AP command limit, a French battery can deploy now and fire next turn.
				offer({"kind":"deploy","unit":u.id},0.8*float(settings.deploy)+(45 if offensive else 0))
			u.deployed=false;u.ap+=int(e.weapon(n).deployment_ap)
		if not withdrawing and e.entrench_status(n)=="ok" and (start==goal or (not offensive and e.enemy_distance(n,start)<=int(e.weapon(n).range)) or hard_defensive and defence.prepared_position(e,n,start,goal)):
			offer({"kind":"entrench","unit":u.id},float(settings.entrench_goal if start==goal else settings.entrench)+(120.0 if hard_defensive and not e.artillery(n) and not e.cavalry(n) and not e.headquarters(n) and (start==goal or float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)<=0.65) else 0.0))
		if hard_defensive and not withdrawing and e.entrench_status(n)=="ok" and defence.prepared_position(e,n,start,goal):
			offer({"kind":"entrench","unit":u.id},290.0 if e.formation(n)!="column" else 200.0)
		if ready_battery:continue
		# Keep a safe productive gun in place even after its firing AP are spent.
		# No cooldown or immunity: each new observation rechecks real danger.
		if hard_defensive and e.artillery(n) and not withdrawing:
			if best_fire(e,n,true)>0:continue
			if float(u.get("casualties",0))/maxf(1.0,float(u.initial_strength))>=float(e.pack.rules.morale.major_losses) and float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)<=0.65:continue
		# The objective's garrison stays in place; other troops can support it.
		var clear_entry=false
		if hard_planning and e.enemy_distance(n,start)>2:
			for incoming in view.get("own_reinforcements",[]):
				if int(incoming.arrival_turn)<=int(e.state.turn)+1 and start==e.index(Vector2i(int(incoming.cell[0]),int(incoming.cell[1]))):clear_entry=true
		if hard_defensive and (defence.release_cavalry_garrison(e,n) or e.artillery(n) and best_fire(e,n,true)<=0):clear_entry=true
		if start==goal and not clear_entry and not withdrawing and (not e.strict_links() or u.get("command_ok",true) and u.get("supply_ok",true)):continue
		var original_ap=int(u.ap);var original_deployed=bool(u.deployed)
		var current_threat=threat(e,n);var current_cover=float(e.pack.terrains[e.pack.map.tiles[start]].fire_received)
		var current_fire=best_fire(e,n,true)
		var current_bridge=bridge_fire(e,n) if e.artillery(n) else 0.0
		var battery_anchor=infantry_distance(e,n,start) if hard_offensive and e.artillery(n) else 0
		# A battery with a useful lane waits for its next shot instead of using its
		# remaining AP to limber and drift toward the objective like infantry.
		if (offensive or hard_defensive) and not withdrawing and original_deployed and current_fire>0 and e.enemy_distance(n,start)>1 and current_threat<maxf(100,float(u.strength)*0.35) and (not has_bridge_mission(e,n) or current_bridge>0):continue
		if hard_defensive and e.artillery(n) and original_deployed and current_fire>0 and not withdrawing and (FrenchBatteries.nearest(e,defence,start)>=3 or FrenchBatteries.screen(e,defence,n,start)):continue
		if original_deployed:
			if int(u.ap)<=int(e.weapon(n).deployment_ap):continue
			u.deployed=false;u.ap-=int(e.weapon(n).deployment_ap)
		var move_ap=int(u.ap);var reachable=e.reach(n)
		# Cache the invariant origin network report for this unit.
		var old_links=Support.strict_report(e,n,networks,start) if not networks.is_empty() else {}
		var old_link_count=int(old_links.supply_ok)+int(old_links.command_ok) if not old_links.is_empty() else 0
		var own_goal=not e.objective_at(goal).is_empty() and e.objective_owner(e.objective_at(goal))==int(u.side)
		var start_goal_distance=e.distance(start,goal)
		var reserve=own_goal and not e.artillery(n) and not e.cavalry(n) and nearest_foe_goal(e,goal)>2
		for dest in reachable.costs:
			if dest==start or e.unit_at(dest)>=0:continue
			var progress=(float(field.get(start,10000))-float(field.get(dest,10000)))/4.0
			var c=e.cell(dest);e.set_planning_cell(n,[c.x,c.y]);u.ap=move_ap-int(reachable.costs[dest])
			var follow_assault=""
			var preserves_links=true
			var restores_link=false
			var score=progress*float(settings.progress)*(2.8*urgency if offensive and not e.headquarters(n) else 1.0)
			if not networks.is_empty():
				var links=Support.strict_report(e,n,networks,dest)
				preserves_links=links.command_ok and links.supply_ok
				var before=old_link_count;var after=int(links.supply_ok)+int(links.command_ok)
				restores_link=after>before
				var link_priority=float(settings.get("link_safety",0))
				# A supported advance may temporarily outrun command while keeping supply.
				# Losing both links remains fully penalized; batteries and HQ stay cautious.
				if hard_planning and offensive and not e.artillery(n) and not e.headquarters(n) and links.supply_ok and friends_near(e,n,dest)>0:
					link_priority*=0.45 if hard_offensive else 0.6
				score+=(after-before)*link_priority
				if after==0:score-=float(settings.get("link_safety",0))
				if hard_offensive and not e.artillery(n) and not e.headquarters(n):
					var protection=advance_protection(e,n,start,dest,before,links)
					if protection==-INF:
						e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y]);u.ap=move_ap
						continue
					score+=protection
			if e.headquarters(n) and float(settings.get("hq_safety",0))>0:
				score-=maxf(0,4-e.enemy_distance(n,dest))*float(settings.hq_safety)
				score+=(group_distance(e,n,start)-group_distance(e,n,dest))*(18.0 if hard_offensive else float(settings.get("formation_cohesion",0)))
			var cover=float(e.pack.terrains[e.pack.map.tiles[dest]].fire_received)
			score+=(current_cover-cover)*float(settings.cover)
			if dest==goal and not own_goal:score+=float(settings.capture)
			elif hard_planning and offensive and not e.artillery(n) and not e.headquarters(n):
				var opportunity=e.objective_at(int(dest))
				if not opportunity.is_empty() and e.objective_owner(opportunity)!=int(u.side):
					# A legal capture matters even when another objective is the formation's main axis.
					score-=minf(0.0,progress*float(settings.progress)*2.8*urgency)
					score+=float(settings.capture)+float(opportunity.points)*25.0+25.0
			var next_fire=best_fire(e,n,true)
			if next_fire>current_fire:score+=(next_fire-current_fire)*float(settings.firing_lane)
			var immediate_fire=best_fire(e,n)
			if hard_defensive and not withdrawing and not e.headquarters(n) and not e.artillery(n) and immediate_fire>0:score+=85.0
			if immediate_fire>0:score+=float(settings.move_then_fire)
			if offensive and not e.headquarters(n):
				if e.artillery(n):
					# Reaching a firing lane is the mission; direct objective progress is secondary.
					score-=progress*float(settings.progress)*1.6*urgency
					if next_fire>0:score+=45.0 if hard_planning else 25.0
					# Prefer a useful artillery lane to advancing directly toward the objective.
					if next_fire>0 and current_fire<=0:score+=30.0 if hard_planning else 16.0
					if int(u.ap)>=int(e.weapon(n).ap)+int(e.weapon(n).deployment_ap) and next_fire>0:score+=35.0
				else:
					if immediate_fire>0:score+=40.0 if hard_planning else 20.0
					if hard_planning:score+=exploitation_value(e,n,goal)
					if hard_offensive:
						follow_assault=move_assault_target(e,n)
						if not follow_assault.is_empty():score+=150.0
					if hard_planning and progress>=-1.0 and e.distance(dest,goal)<=e.distance(start,goal)+1:score+=interdiction_value(e,n,dest,goal)
				# Do not spend the whole activation advancing into contact when a
				# shorter move would leave AP for a real shot/assault.
				if not e.artillery(n) and int(u.ap)<mini(int(e.weapon(n).ap),e.assault_cost(n)) and e.enemy_distance(n,dest)<=2:score-=25.0
			if hard_offensive and e.artillery(n) and e.enemy_distance(n,start)>1:
				var support_distance=infantry_distance(e,n,dest)
				score-=maxi(0,support_distance-3)*80.0
				if next_fire<=0 and support_distance>battery_anchor:score-=120.0
			if hard_defensive and defence.guards.has(n):
				follow_assault=move_assault_target(e,n,true)
				if not follow_assault.is_empty():score+=250.0
			var danger=threat(e,n)
			if hard_defensive:
				var defence_score=defence.movement(e,n,start,dest,goal,current_fire,next_fire,current_threat,danger,restores_link)
				if defence_score==-INF:
					e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y]);u.ap=move_ap
					continue
				score+=defence_score
				# Keep the PA for an available salvo unless an actual withdrawal,
				# liaison restoration or empty Wœrth garrison requires the move.
				var garrison_entry=defence.garrisons.has(n) and dest==goal and e.unit_at(goal)<0
				if not withdrawing and not restores_link and not garrison_entry and not e.artillery(n) and not e.cavalry(n) and not e.headquarters(n) and current_fire>0 and int(u.ap)<int(e.weapon(n).ap) and cover>=current_cover and danger>=current_threat and next_fire<=current_fire:score-=120.0+current_fire*1.5
			if hard_planning and offensive and e.artillery(n) and current_bridge<=0 and preserves_links and e.enemy_distance(n,dest)>1 and danger<=current_threat:
				var next_bridge=bridge_fire(e,n)
				if next_bridge>0:score+=2.0*float(settings.capture)+next_bridge
			if offensive and e.artillery(n):score-=maxf(0,3-e.enemy_distance(n,dest))*45.0
			score+=(current_threat-danger)*float(settings.threat)*(0.28 if hard_planning and offensive and not e.headquarters(n) and not e.artillery(n) else 0.35 if offensive and not e.headquarters(n) else 1.0)
			if e.enemy_distance(n,dest)==1:score-=float(settings.adjacent)*(2 if e.artillery(n) else 0.5 if offensive else 1)
			if reserve:
				score+=(absf(start_goal_distance-2.0)-absf(e.distance(dest,goal)-2.0))*float(settings.reserve)
			if int(settings.support)>0 and danger>0:
				score+=minf(2,friends_near(e,n,dest))*float(settings.support)
			if e.cavalry(n) and float(settings.scout)>0 and not observed.is_empty():
				if not scout_cache.has(str(goal)+":"+str(dest)):scout_cache[str(goal)+":"+str(dest)]=scout_gain(e,dest,goal,observed,view.get("recon_rules",{}))
				score+=float(scout_cache[str(goal)+":"+str(dest)])*float(settings.scout)
			# Two modest approaches, without extra damage or access to hidden forces.
			if tactic==1:score+=(current_cover-cover)*float(settings.style_cover)
			if hard_planning:
				if e.artillery(n) and original_deployed:
					# A useful firing position must pay for the complete relocation cycle.
					if current_fire>0 and next_fire<=current_fire and danger>=current_threat:score-=2.0*float(settings.progress)
				for incoming in view.get("own_reinforcements",[]):
					var entry=e.index(Vector2i(int(incoming.cell[0]),int(incoming.cell[1])))
					if int(incoming.arrival_turn)<=int(e.state.turn)+1 and start==entry:score+=float(settings.capture)
					if int(incoming.arrival_turn)<=int(e.state.turn)+1 and dest==entry:score-=float(settings.capture)
			if score>float(settings.minimum_move):
				var path=[int(dest)]
				while reachable.parents.has(path[0]):path.push_front(reachable.parents[path[0]])
				offer({"kind":"limber" if original_deployed else "move","unit":u.id,"path":path},score,follow_assault)
			e.set_planning_cell(n,[e.cell(start).x,e.cell(start).y]);u.ap=move_ap
		u.ap=original_ap;u.deployed=original_deployed
	if ranked.is_empty():return {"kind":"end"}
	ranked.sort_custom(func(a,b):return float(a.score)>float(b.score))
	var action=ranked[0].action
	if hard_defensive and action.kind=="fire":
		var shooter=e.unit_index(action.unit)
		if not e.artillery(shooter) and not e.cavalry(shooter) and not e.headquarters(shooter):
			var target=FrenchFirePlan.rifle_target(e,defence,shooter,settings)
			if not target.is_empty():action.target=target
	if action.kind=="limber" and action.has("path"):
		var n=e.unit_index(action.unit)
		relocation={"unit":action.unit,"path":action.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[n].ap)-int(e.weapon(n).deployment_ap)}
	elif action.kind=="move" and not str(ranked[0].get("assault_target","")).is_empty():
		var n=e.unit_index(action.unit);var cost=0
		for step in range(1,action.path.size()):cost+=e.step_cost(n,int(action.path[step-1]),int(action.path[step]))
		relocation={"kind":"assault_approach","unit":action.unit,"target":ranked[0].assault_target,"path":action.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[n].ap)-cost}
	return action

func counter_order(e,action: Dictionary) -> Dictionary:
	if action.kind=="move":
		var n=e.unit_index(action.unit);var target=str(action.counter_target);action.erase("counter_target")
		relocation={"kind":"defensive_counter","unit":action.unit,"target":target,"path":action.path.duplicate(),"turn":e.state.turn,"side":e.state.side,"ap":int(e.state.units[n].ap)-e.path_cost(action.path,n)}
	return action

func continue_relocation(e) -> Dictionary:
	if relocation.is_empty():return {}
	var plan=relocation;relocation={}
	var n=e.unit_index(str(plan.unit))
	if n<0 or not e.can_act(n) or int(e.state.turn)!=int(plan.turn) or int(e.state.side)!=int(plan.side):return {}
	var u=e.state.units[n]
	if str(plan.get("kind",""))=="defensive_counter":
		var target=e.unit_index(str(plan.target))
		if not hard_defensive or not u.get("command_ok",true) or not u.get("supply_ok",true) or target<0 or e.unit_cell(u)!=int(plan.path[-1]) or int(u.ap)!=int(plan.ap) or e.assault_status(n,target)!="ok" or defence.needs_withdrawal(e,n,e.unit_cell(u)) or FrenchCounter.relevance(e,defence,target)<=0:return {}
		var dug=bool(u.get("entrenched",false));u.entrenched=false;var forecast=assault_forecast(e,n,target);u.entrenched=dug
		if float(forecast.ratio)>=float(forecast.minimum) and float(forecast.response)+e.defence_power_against(target,n)*float(e.pack.rules.assault.loss_rate)<=float(u.strength)*0.25:return {"kind":"assault","unit":u.id,"target":e.state.units[target].id}
		return {}
	if str(plan.get("kind",""))=="assault_approach":
		var target=e.unit_index(str(plan.target))
		if not (hard_offensive or hard_defensive and target>=0 and defence.rear_targets.has(target)) or target<0 or e.unit_cell(u)!=int(plan.path[-1]) or int(u.ap)!=int(plan.ap) or e.assault_status(n,target)!="ok":return {}
		var forecast=assault_forecast(e,n,target)
		if float(forecast.ratio)>=float(forecast.minimum):return {"kind":"assault","unit":u.id,"target":e.state.units[target].id}
		return {}
	if str(plan.get("kind",""))=="rifle_lane":
		if not hard_defensive or e.unit_cell(u)!=int(plan.path[-1]) or int(u.ap)!=int(plan.ap) or defence.needs_withdrawal(e,n,e.unit_cell(u)):return {}
		if defence.garrisons.has(n) or defence.guards.has(n) or defence.battery_screens.has(n):return {}
		var target=FrenchFirePlan.rifle_target(e,defence,n,settings)
		if not target.is_empty():return {"kind":"fire","unit":u.id,"target":target}
		return {}
	if u.deployed or int(u.ap)!=int(plan.ap) or e.unit_cell(u)!=int(plan.path[0]):return {}
	# Rebuild through the new observation: a revealed enemy may invalidate the old path.
	var dest=int(plan.path[-1]);var reach=e.reach(n)
	if not reach.costs.has(dest) or e.unit_at(dest)>=0:return {}
	if hard_defensive and defence.encirclement_risk(e,n,dest)>defence.encirclement_risk(e,n,e.unit_cell(u)):return {}
	if hard_defensive and e.artillery(n) and defence.battery_exposed(e,n,dest):return {}
	var path=[dest]
	while reach.parents.has(path[0]):path.push_front(reach.parents[path[0]])
	if path.size()<2:return {}
	return {"kind":"move","unit":u.id,"path":path}

# Public crossings and observed defenders only; no live/hidden state is read.
func bridgehead_targets(e) -> Dictionary:
	var result={}
	for edge in e.pack.map.get("river_edges",[]):
		if not bool(edge.get("bridge",false)) and not (edge.has("bridge_from_turn") and int(e.state.turn)>=int(edge.bridge_from_turn)):continue
		var a=int(edge.a);var b=int(edge.b)
		if e.open_river(a,b):continue
		for j in range(e.state.units.size()):
			var foe=e.state.units[j]
			if int(foe.side)==int(e.state.side) or foe.morale=="routed":continue
			var target=e.unit_cell(foe)
			if mini(e.distance(target,a),e.distance(target,b))>1:continue
			var waiting=0;var river_screen=false
			for k in range(e.state.units.size()):
				var ally=e.state.units[k]
				if int(ally.side)!=int(e.state.side) or e.artillery(k) or e.cavalry(k) or e.headquarters(k) or ally.morale=="routed":continue
				var pos=e.unit_cell(ally)
				if e.distance(pos,target)<=3:waiting+=1
				if e.distance(pos,target)==1 and e.open_river(pos,target):river_screen=true
			if waiting>=2 and river_screen:result[j]=float(settings.capture)+minf(3,waiting)*float(settings.support)
	return result

func bridge_fire(e,n: int) -> float:
	if bridge_targets.is_empty():return 0.0
	var u=e.state.units[n];var ap=int(u.ap);var done=bool(u.done);var deployed=bool(u.deployed)
	u.ap=e.max_ap(n);u.done=false;u.deployed=true
	var best=0.0
	for j in bridge_targets:
		if not bridge_relevant(e,n,int(j)):continue
		if e.fire_status(n,int(j))=="ok":best=maxf(best,float(bridge_targets[j]))
	u.ap=ap;u.done=done;u.deployed=deployed
	return best

func target_priority(e,j: int) -> float:
	var pos=e.unit_cell(e.state.units[j]);var value=0.0
	for goal in e.objective_definitions():
		var d=e.distance(pos,e.objective_cell(goal))
		if d<=2:value=maxf(value,(3-d)*float(goal.points)*(10 if hard_planning else 6))
	if e.state.units[j].morale in ["shaken","routed"]:value+=12
	return value

func artillery_target_value(e,n: int,j: int) -> float:
	# V41: observed targets only. No hidden enemy state, AP bonus or damage bonus.
	# Reward batteries supporting a near-term infantry advance rather than random attrition.
	if not offensive or not e.artillery(n):return 0.0
	var target=e.state.units[j]
	var value=0.0
	if target.morale=="shaken":value+=14.0 if hard_planning else 8.0
	elif target.morale=="routed":value+=5.0
	if bool(target.get("entrenched",false)):value+=16.0 if hard_planning else 9.0
	var target_pos=e.unit_cell(target)
	var nearby_attackers=0
	for k in range(e.state.units.size()):
		if k==n or not e.can_act(k) or e.artillery(k) or e.cavalry(k) or e.headquarters(k):continue
		if e.distance(e.unit_cell(e.state.units[k]),target_pos)<=3:nearby_attackers+=1
	value+=minf(nearby_attackers,3)*(13.0 if hard_planning else 7.0)
	# Coordinate bombardment with the assault axis: a defended objective
	# with nearby friendly infantry is more useful than an isolated target.
	if nearby_attackers>0:
		for objective in e.objective_definitions():
			if e.distance(target_pos,e.objective_cell(objective))<=1:
				value+=minf(nearby_attackers,2)*(10.0 if hard_planning else 5.0)
				break
	return value

func preparation_value(e,n: int,j: int) -> float:
	var target=e.unit_cell(e.state.units[j]);var value=0.0
	for k in range(e.state.units.size()):
		if k==n or not e.can_act(k) or e.artillery(k) or e.cavalry(k) or e.headquarters(k):continue
		if e.assault_status(k,j)=="ok":value+=24.0 if hard_planning else 12.0
		elif e.distance(e.unit_cell(e.state.units[k]),target)<=3 and int(e.state.units[k].ap)>=e.assault_cost(k)+4:value+=12.0 if hard_planning else 6.0
	return minf(value,72.0 if hard_planning else 30.0)

func exploitation_value(e,n: int,goal: int) -> float:
	if e.cavalry(n):return 0.0
	var best=0.0
	for j in range(e.state.units.size()):
		if e.assault_status(n,j)!="ok":continue
		var ratio=e.attack_power_against(n,j)/maxf(1,e.defence_power_against(j,n))
		if ratio<1.15:continue
		var value=45.0+minf(35.0,target_priority(e,j))
		if e.distance(e.unit_cell(e.state.units[j]),goal)<=2:value+=20.0
		best=maxf(best,value)
	return best

func interdiction_value(e,n: int,pos: int,goal: int) -> float:
	# Heuristic on public terrain and visible enemies; no enemy link truth is read.
	if e.distance(pos,goal)>5 or e.enemy_distance(n,pos)<2:return 0.0
	var value=0.0
	for j in range(e.state.units.size()):
		if int(e.state.units[j].side)==int(e.state.side):continue
		var enemy=e.unit_cell(e.state.units[j])
		if e.headquarters(j) and e.distance(pos,enemy)<=2:value=maxf(value,28.0)
		var rear=int(e.pack.rules.get("support",{}).get("rear_rows",[0,e.height-1])[int(e.state.units[j].side)])
		if e.distance(pos,enemy)<=3 and absi(e.cell(pos).y-rear)<absi(e.cell(enemy).y-rear):value=maxf(value,18.0)
	return value

func approach_distances(e,goal: int,n: int) -> Dictionary:
	if not hard_planning or not offensive or e.headquarters(n) or e.artillery(n):return Legacy.new().goal_distances(e,goal,n)
	# Soft tactical detours around observed defended hexes, never forbidden moves.
	var costs={goal:0};var open=[goal]
	while not open.is_empty():
		var best=0
		for k in range(1,open.size()):
			if costs[open[k]]<costs[open[best]]:best=k
		var current=int(open[best]);open.remove_at(best)
		for next in e.neighbours(current):
			if e.cost(next)<0:continue
			var step=e.step_cost(n,next,current)
			if step<0:continue
			var total=int(costs[current])+maxi(1,step)+(int(enemy_screen.get(current,0)) if current!=goal else 0)
			if not costs.has(next) or total<int(costs[next]):
				costs[next]=total
				if not open.has(next):open.append(next)
	return costs

func mobile_contact(e,j: int,pos: int) -> bool:
	var key=str(j)
	if not mobile_threats.has(key):
		var u=e.state.units[j];var old=u.duplicate(true);var side=e.state.side
		# Forecast from public base AP; enemy current AP and links are deliberately unknown.
		e.state.side=int(u.side);u.ap=int(e.pack.rules.ap);u.done=false;u.deployed=false
		var reached=e.reach(j);var cells={};var attack_cost=e.assault_cost(j)
		for cell in reached.costs:
			if int(reached.costs[cell])+attack_cost>int(e.pack.rules.ap):continue
			for adjacent in e.neighbours(int(cell)):
				if not e.open_river(int(cell),int(adjacent)):cells[int(adjacent)]=true
		e.state.units[j]=old;e.state.side=side;mobile_threats[key]=cells
	return mobile_threats[key].has(pos)
func offer(action: Dictionary,score: float,assault_target: String=""):
	var noise=float(settings.get("variation",0))
	if noise>0:
		var value=posmod((signature+JSON.stringify(action)).hash(),1001)/1000.0
		score+=(value-0.5)*2*noise
	if score>0:ranked.append({"action":action,"score":score,"assault_target":assault_target})
func mean_loss(e,a: int,b: int,factor: float=1.0) -> float:
	var w=e.weapon(a);var variance=float(w.variance);w.variance=0.0
	var value=e.shot_loss(a,b,mean_rng,factor);w.variance=variance
	return float(value)
func best_fire(e,n: int,next_turn: bool=false) -> float:
	if e.cavalry(n):return 0.0
	var u=e.state.units[n];var old_ap=int(u.ap);var old_deployed=bool(u.deployed);var old_done=bool(u.done)
	if next_turn:u.ap=e.max_ap(n);u.done=false;u.deployed=e.artillery(n)
	var value=0.0
	for j in range(e.state.units.size()):
		if e.fire_status(n,j)=="ok":value=maxf(value,mean_loss(e,n,j))
	u.ap=old_ap;u.deployed=old_deployed;u.done=old_done
	return value
func threat(e,n: int) -> float:
	if float(settings.threat)==0:return 0.0
	var u=e.state.units[n];var start=e.unit_cell(u);var total=0.0
	for j in range(e.state.units.size()):
		var foe=e.state.units[j]
		if int(foe.side)==int(u.side) or foe.morale=="routed":continue
		var d=e.distance(start,e.unit_cell(foe));var w=e.weapon(j)
		if bool(w.get("can_fire",true)) and d<=int(w.range) and (not e.artillery(j) or foe.deployed) and e.line_clear(e.unit_cell(foe),start):total+=mean_loss(e,j,n)
		if d==1 or (hard_planning and (e.artillery(n) or e.headquarters(n)) and e.cavalry(j) and d<=5 and mobile_contact(e,j,start)):total+=float(settings.contact_danger)*(1.5 if e.cavalry(j) else 1.0)
	return total
func friends_near(e,n: int,dest: int) -> int:
	var count=0
	for j in range(e.state.units.size()):
		if j!=n and int(e.state.units[j].side)==int(e.state.units[n].side) and e.state.units[j].morale!="routed" and e.distance(dest,e.unit_cell(e.state.units[j]))<=2:count+=1
	return count
func nearest_foe_goal(e,goal: int) -> int:
	var value=999
	for u in e.state.units:
		if int(u.side)!=int(e.state.side):value=mini(value,e.distance(e.unit_cell(u),goal))
	return value
func scout_gain(e,dest: int,goal: int,observed: Dictionary,cfg: Dictionary) -> int:
	if cfg.is_empty():return 0
	var reach=int(cfg.cavalry_range)+(int(cfg.height_bonus) if e.elevation(dest)>0 else 0);var value=0
	for i in range(e.width*e.height):
		if observed.has(str(i)) or e.distance(dest,i)>reach or e.distance(i,goal)>int(settings.scout_goal_radius):continue
		if Intel.clear(e,dest,i):value+=1
	return mini(value,int(settings.scout_cap))

func group_distance(e,n: int,pos: int) -> float:
	var total=0.0;var count=0;var u=e.state.units[n]
	for j in range(e.state.units.size()):
		var other=e.state.units[j]
		if j!=n and e.alive(j) and int(other.side)==int(u.side) and other.get("command_group","")==u.get("command_group",""):
			total+=e.distance(pos,e.unit_cell(other));count+=1
	return total/maxi(1,count)

func mission_goal(e,n: int,fields: Dictionary) -> int:
	# Silent French guns follow an observed engagement supported by infantry,
	# instead of remaining assigned to an unproductive objective sector.
	if hard_defensive and e.artillery(n) and not defence.needs_withdrawal(e,n,e.unit_cell(e.state.units[n])):
		var firing_support=FrenchBatteries.anchor(e,defence,n)
		if firing_support>=0:return firing_support
	if hard_defensive and defence!=null and defence.goal(n)>=0:return defence.goal(n)
	if hard_offensive and e.artillery(n):
		var support_goal=battery_support_goal(e,n)
		if support_goal>=0:return support_goal
	if hard_offensive and not e.headquarters(n):
		var own_here=e.objective_at(e.unit_cell(e.state.units[n]))
		if not own_here.is_empty():return e.unit_cell(e.state.units[n])
		var assigned=int(operation_goals.get(n,-1))
		if assigned>=0:return assigned
	if not offensive or e.headquarters(n):return Legacy.new().target_goal(e,n,fields)
	var start=e.unit_cell(e.state.units[n]);var own=e.objective_at(start)
	if not own.is_empty():return start
	var best=-1;var value=-INF
	var reachable=e.reach(n) if hard_planning and not e.state.units[n].deployed else {"costs":{}}
	for o in e.objective_definitions():
		if e.objective_owner(o)==int(e.state.side):continue
		var goal=e.objective_cell(o);var key=str(e.state.units[n].weapon)+"/"+e.formation(n)+"/"+str(goal)
		if not fields.has(key):fields[key]=approach_distances(e,goal,n)
		if not fields[key].has(start):continue
		# Concentrate toward valuable objectives; never use hidden enemy positions.
		var score=float(o.points)/(3.0+float(fields[key][start])/4.0)
		if hard_planning:
			var pressure=sector_pressure(e,goal)
			# Large visible enemy concentrations require proportionate friendly mass.
			score/=1.0+maxf(0.0,float(pressure.enemy)-float(pressure.friendly)*0.8)/2500.0
			var group_center=0.0;var members=0
			for ally in e.state.units:
				if int(ally.side)==int(e.state.side) and ally.get("command_group","")==e.state.units[n].get("command_group",""):
					group_center+=e.distance(e.unit_cell(ally),goal);members+=1
			# Common formation axis remains stable as individual units take actions.
			if members>0:score*=1.0+1.5/(1.0+group_center/members)
			if int(e.pack.rules.turns)-int(e.state.turn)<=4:score/=1.0+float(fields[key][start])/maxf(1,int(e.state.units[n].ap)*4)
		if hard_planning and not reachable.costs.is_empty():
			var progress=false
			for dest in reachable.costs:
				if e.unit_at(int(dest))<0 and float(fields[key].get(dest,INF))<float(fields[key][start]):progress=true;break
			# Prefer another reachable objective instead of indefinitely selecting a blocked approach.
			if not progress:score*=0.25

		if score>value:value=score;best=goal
	return best if best>=0 else Legacy.new().target_goal(e,n,fields)

# A silent battery is not an objective garrison. Follow an observed engagement,
# keeping the existing LOS, AP, danger and formation-distance movement checks.
# No target is inferred from hidden positions or the live engine.
func battery_support_goal(e,n: int) -> int:
	if battery_targets.has(n):return int(battery_targets[n])
	var result=-1;var best=-INF
	if best_fire(e,n,true)<=0:
		for j in range(e.state.units.size()):
			var foe=e.state.units[j]
			if int(foe.side)==int(e.state.side) or e.headquarters(j) or foe.morale=="routed":continue
			var target=e.unit_cell(foe);var infantry=0
			for k in range(e.state.units.size()):
				var ally=e.state.units[k]
				if int(ally.side)==int(e.state.side) and not e.headquarters(k) and not e.artillery(k) and not e.cavalry(k) and ally.morale!="routed" and e.distance(e.unit_cell(ally),target)<=3:infantry+=1
			if infantry==0:continue
			var score=target_priority(e,j)+minf(3,infantry)*12.0-e.distance(e.unit_cell(e.state.units[n]),target)*8.0
			if score>best:best=score;result=target
	battery_targets[n]=result
	return result

func advance_protection(e,n: int,start: int,dest: int,old_links: int,links: Dictionary) -> float:
	if not hard_offensive or e.artillery(n) or e.headquarters(n):return 0.0
	var enemies=0;var supporters=0;var origin_support=0
	for k in range(e.state.units.size()):
		if k==n:continue
		var other=e.state.units[k]
		if other.morale=="routed":continue
		var pos=e.unit_cell(other)
		if int(other.side)!=int(e.state.side):
			if e.distance(pos,dest)<=2:enemies+=1
		elif not e.headquarters(k) and not e.artillery(k):
			if e.distance(pos,dest)<=2:supporters+=1
			if e.distance(pos,start)<=2:origin_support+=1
	# Only an unsupported move abandoning BOTH links under a visible pincer is
	# rejected. Massed infantry attacks and legal charges keep their old scores.
	if old_links>0 and not links.command_ok and not links.supply_ok and supporters==0 and enemies>=2:return -INF
	if old_links==0 and origin_support==0 and (links.command_ok or links.supply_ok):return 120.0
	return 0.0

func sector_pressure(e,goal: int) -> Dictionary:
	if objective_pressure.has(goal):return objective_pressure[goal]
	var result={"enemy":0.0,"friendly":0.0}
	for j in range(e.state.units.size()):
		if e.headquarters(j):continue
		var distance=e.distance(e.unit_cell(e.state.units[j]),goal)
		if distance>5:continue
		var key="friendly" if int(e.state.units[j].side)==int(e.state.side) else "enemy"
		result[key]+=float(e.state.units[j].strength)*(1.0 if distance<=2 else 0.4)
	objective_pressure[goal]=result
	return result

# Public operational axes. These are movement priorities, never extra objectives,
# legal moves, combat power or knowledge of hidden defenders.
func operational_goal(e,n: int) -> int:
	var u=e.state.units[n];var pos=e.cell(e.unit_cell(u));var group=str(u.get("command_group",""))
	var cfg=settings.get("operation_axes",{})
	if not cfg.has(group):return -1
	var axis=cfg[group]
	if axis=="centre":
		var town=e.index(Vector2i(13,10));var holder=e.unit_at(town)
		var secured=holder>=0 and int(e.state.units[holder].side)==int(u.side) and e.state.units[holder].morale!="routed"
		if e.unit_cell(u)==town or (pos.y>=10 and not secured):return town
		for objective in e.objective_definitions():
			if str(objective.id)=="froeschwiller" and e.objective_owner(objective)!=int(u.side):return e.objective_cell(objective)
	elif axis=="right":
		if pos.y>=12:return e.index(Vector2i(22,11))
		if pos.x>=20 and pos.y>=8:return e.index(Vector2i(23,7))
		for objective in e.objective_definitions():
			if str(objective.id)=="niederwald" and e.objective_owner(objective)!=int(u.side):return e.objective_cell(objective)
	return -1
func operation_target(e,j: int) -> float:
	if not hard_offensive:return 0.0
	var target=e.unit_cell(e.state.units[j]);var best=0.0;var supporters=0
	for k in operation_goals:
		if e.headquarters(k) or e.artillery(k) or e.state.units[k].morale=="routed":continue
		var goal=int(operation_goals[k])
		if goal>=0 and e.distance(goal,target)<=2:best=55.0
		if e.distance(e.unit_cell(e.state.units[k]),target)<=3:supporters+=1
	return best+minf(3,supporters)*12.0 if best>0 else 0.0

func bridge_relevant(e,n: int,j: int) -> bool:
	if not hard_offensive:return true
	var goal=int(operation_goals.get(n,-1))
	return goal<0 or e.distance(e.unit_cell(e.state.units[j]),goal)<=4
func has_bridge_mission(e,n: int) -> bool:
	for j in bridge_targets:
		if bridge_relevant(e,n,int(j)):return true
	return false
func infantry_distance(e,n: int,pos: int) -> int:
	var nearest=999;var group=str(e.state.units[n].get("command_group",""))
	for k in range(e.state.units.size()):
		var ally=e.state.units[k]
		if int(ally.side)!=int(e.state.side) or e.artillery(k) or e.cavalry(k) or e.headquarters(k) or ally.morale=="routed":continue
		if str(ally.get("command_group",""))==group:nearest=mini(nearest,e.distance(pos,e.unit_cell(ally)))
	return 0 if nearest==999 else nearest
func assault_forecast(e,n: int,j: int) -> Dictionary:
	var u=e.state.units[n]
	var response=mean_loss(e,j,n,float(e.pack.rules.combat.reaction_factor)) if e.reaction_status(j,n)=="ok" else 0.0
	var power=e.attack_power_against(n,j)*e.melee_strength(n,j,maxf(0.0,float(u.strength)-response))/maxf(1,e.melee_strength(n,j,float(u.strength)))
	var minimum=float(settings.charge_ratio if e.cavalry(n) else settings.assault_ratio)
	if hard_planning and offensive and not e.cavalry(n) and e.state.units[j].morale in ["shaken","routed"] and friends_near(e,n,e.unit_cell(e.state.units[j]))>=1:minimum=maxf(1.05,minimum-0.15)
	if hard_offensive and not e.cavalry(n) and not e.headquarters(n) and friends_near(e,n,e.unit_cell(e.state.units[j]))>=2 and int(e.state.turn)>=4 and float(u.strength)>=float(u.initial_strength)*0.35:minimum=minf(minimum,1.15 if e.state.units[j].get("entrenched",false) else 1.10)
	return {"response":response,"ratio":power/maxf(1,e.defence_power_against(j,n)),"minimum":minimum}
func move_assault_target(e,n: int,rear_only: bool=false) -> String:
	if e.cavalry(n) or e.headquarters(n) or int(e.state.units[n].ap)<e.assault_cost(n):return ""
	for cell in e.neighbours(e.unit_cell(e.state.units[n])):
		var j=e.unit_at(cell)
		if j<0 or int(e.state.units[j].side)==int(e.state.side) or e.assault_status(n,j)!="ok":continue
		if rear_only and not defence.rear_targets.has(j):continue
		var f=assault_forecast(e,n,j)
		if float(f.ratio)>=float(f.minimum):return str(e.state.units[j].id)
	return ""
