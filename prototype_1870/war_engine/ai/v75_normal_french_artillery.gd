extends RefCounted
const FirePlan=preload("res://war_engine/ai/v75_normal_french_fire_plan.gd")
# Priority orders use the sanitized planning engine and the real gun/AP/LOS rules.
# No extra shots, free deployment, ammunition, hidden target or live-state access.
static func choose(e,defence,urgent_fire: bool=false) -> Dictionary:
 var best={};var value=-INF;var rng=RandomNumberGenerator.new()
 for n in range(e.state.units.size()):
  if not e.can_act(n) or not e.artillery(n):continue
  var u=e.state.units[n];var start=e.unit_cell(u)
  if u.morale=="routed" or defence.needs_withdrawal(e,n,start) or e.enemy_distance(n,start)<=1:continue
  var deployed=bool(u.deployed);var ap=int(u.ap);var done=bool(u.done)
  if not deployed:
   if ap<int(e.weapon(n).deployment_ap):continue
   u.deployed=true;u.ap=e.max_ap(n);u.done=false
  for j in range(e.state.units.size()):
   if e.fire_status(n,j)!="ok":continue
   var response=0.0
   if e.reaction_status(j,n)=="ok":
    var w=e.weapon(j);var variance=w.variance;w.variance=0.0
    response=e.shot_loss(j,n,rng,float(e.pack.rules.combat.reaction_factor));w.variance=variance
   if response>=float(u.strength)*0.5:continue
   var target=e.state.units[j];var score=defence.target_value(e,n,j)
   # A large protected target is not automatically more profitable than an
   # exposed assault formation. Re-evaluate the real damage after each shot.
   score+=FirePlan.expected_loss(e,n,j)*3.0
   if e.artillery(j):score+=40.0
   if target.morale=="shaken":score+=20.0
   if deployed:score+=500.0
   else:score+=200.0
   score-=response
   if score>value:
    value=score;best={"kind":"fire" if deployed else "deploy","unit":u.id}
    if deployed and int(u.get("ammo_level",0))==2 and e.rest_status(n)=="ok":
     var critical=false
     if urgent_fire:
      critical=int(e.state.turn)>=int(e.pack.rules.turns)-2 or defence.rear_targets.has(j)
      for objective in defence.goals:
       if e.distance(e.unit_cell(target),e.objective_cell(objective))<=3:critical=true
      # A productive defensive shot also protects a nearby real infantry line.
      if FirePlan.expected_loss(e,n,j)>=25.0:
       for ally in defence.origin_links:
        if not e.headquarters(ally) and not e.artillery(ally) and e.distance(e.unit_cell(target),int(defence.origin_links[ally].pos))<=3:critical=true
     # Recovery ends the entire activation. During an immediate objective
     # crisis, retain the legal shot and its real depleted-ammunition penalty.
     if not critical:best.kind="rest"
   if score==value and best.get("unit","")==u.id and deployed and best.kind=="fire":best.target=target.id
  u.ap=ap;u.deployed=deployed;u.done=done
 return best
