extends "res://tests/v43/test_v91_defence.gd"
const Hard95=preload("res://war_engine/ai/french_hard_v95.gd")
const Hard942=preload("res://war_engine/ai/french_hard_v942.gd")
const Hard94=preload("res://war_engine/ai/french_hard_v94.gd")
const Hard93=preload("res://war_engine/ai/french_hard_v93.gd")
const Old87=preload("res://war_engine/ai/french_hard_v87.gd")
const Sector88=preload("res://war_engine/ai/french_sector_plan.gd")

# Synthetic eight-turn sector, not the player's historical command sequence
# and not a complete 95-unit battle. Both camps see this explicit fixture.
func sector():
 var ids=["fr_15","fr_17","fr_18","fr_19","fr_7","fr_9","qg_fr_Raoult","qg_fr_Lartigue","qg_fr_Pellé","art_fr_Lartigue0","pru_36","pru_37","pru_38","pru_39","pru_40","pru_41","art_pr_Schachtmeyer0","qg_pr_Sandrart","qg_pr_Schmidt","qg_pr_Gersdorff","qg_pr_Schachtmeyer"]
 var cells=[[18,6],[17,5],[19,6],[18,8],[11,5],[13,10],[14,3],[15,3],[10,2],[15,7],[18,10],[21,9],[23,7],[23,6],[21,10],[15,10],[23,10],[22,14],[21,14],[22,13],[23,14]]
 var e=small(ids,cells)
 for c in [[18,6],[17,5],[17,6],[18,7],[18,8],[19,5],[19,6],[19,7],[19,8],[18,9]]:e.pack.map.tiles[e.index(Vector2i(c[0],c[1]))]="forest"
 for n in range(e.state.units.size()):
  e.state.units[n].done=false
  if e.artillery(n):e.state.units[n].deployed=true
 e.state.turn=6;e.state.side=0;e.state.seed=880061;e.state.ai_style=0;e.refresh_support(false);e.refresh_intel()
 return e

func prussian_order(e) -> Dictionary:
 var goals={"pru_36":[18,7],"pru_37":[20,6],"pru_38":[18,3],"pru_39":[16,4],"pru_40":[15,2],"pru_41":[14,4]}
 for n in range(e.state.units.size()):
  var u=e.state.units[n]
  if int(u.side)!=1 or not e.can_act(n) or e.headquarters(n) or u.morale=="routed":continue
  for j in range(e.state.units.size()):
   if int(e.state.units[j].side)!=0 or not e.alive(j):continue
   if e.assault_status(n,j)=="ok" and e.attack_power_against(n,j)>=e.defence_power_against(j,n)*1.25:return {"kind":"assault","unit":u.id,"target":e.state.units[j].id}
  if not e.artillery(n) and goals.has(str(u.id)):
   var c=goals[str(u.id)];var goal=e.index(Vector2i(int(c[0]),int(c[1])));var start=e.unit_cell(u);var reach=e.reach(n);var dest=-1;var value=-INF
   for cell in reach.costs:
    if cell==start or e.unit_at(cell)>=0 or e.distance(cell,goal)>=e.distance(start,goal):continue
    var score=-float(e.distance(cell,goal))*30.0-float(reach.costs[cell])
    if score>value:value=score;dest=cell
   if dest>=0:return Sector88.move_order(e,n,dest,reach)
  for j in range(e.state.units.size()):
   if int(e.state.units[j].side)==0 and e.fire_status(n,j)=="ok":return {"kind":"fire","unit":u.id,"target":e.state.units[j].id}
 return {"kind":"end"}

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 var args=OS.get_cmdline_user_args()
 if args.is_empty():printerr("Expected output audit path");quit(1);return
 var output={"protocol":"Matched V94.2 and V95 decision policies. Synthetic 21-unit sector, unchanged V93/V94 four-hex Chassepot reaction, native rules and 25% protection, eight chronological sector turns6–13, visible fixed pincer waypoints and ordinary native fire/melee. Not a complete battle or historical human replay.","policies":{}}
 var tags=["v942","v95"] if args.size()<2 else [args[1]]
 for tag in tags:
  var e=sector();check(int(e.state.turn)==6 and int(e.state.side)==0,"sector starts at the declared turn six");var brain=Base85.new() if tag=="v85" else H88.new() if tag=="v88" else H91.new() if tag=="v85_v88" else Hard95.new() if tag=="v95" else Hard942.new() if tag=="v942" else Hard94.new() if tag=="v94" else Hard93.new();brain.profiles=profiles
  var report={"starting_hash":JSON.stringify(e.state).sha256_text(),"phases":[],"failures":0,"orders":[],"protection":e.french_fire_received_factor()}
  while int(e.state.turn)<=13 and failures==0:
   var side=int(e.state.side);var turn=int(e.state.turn);var ended=false
   for step in range(250):
    var view=observed(e) if side==0 else {};var before=view.duplicate(true);var a=brain.choose(view) if side==0 else prussian_order(e)
    check(view==before,"sector observation immutable")
    report.orders.append({"turn":turn,"side":side,"action":a})
    check(dispatch(e,a) and e.validate(e.state),"sector native order")
    if a.kind=="end" or failures>0:ended=a.kind=="end";break
   check(ended,"sector phase ends under250orders")
   var cut=[];var enclosed=[];var dug=0
   for n in range(e.state.units.size()):
    var u=e.state.units[n]
    if int(u.side)!=0 or not e.alive(n) or e.headquarters(n) or e.artillery(n) or e.cavalry(n):continue
    if not u.command_ok and not u.supply_ok:cut.append(u.id)
    if u.encircled:enclosed.append(u.id)
    if u.entrenched:dug+=1
   report.phases.append({"turn":turn,"side":side,"double_cut":cut,"enclosed":enclosed,"dug_infantry":dug,"French_losses":e.losses(0),"French_prisoners":e.prisoners(0),"Prussian_losses":e.losses(1)})
   print("PINCER ",tag," ",turn,"/",side," cut=",cut.size()," enclosed=",enclosed.size())
  check(report.phases.size()==16,"eight-turn sector really completes sixteen phases")
  report.failures=failures;report.sector_complete=report.phases.size()==16 and failures==0;report.final_state=e.state;output.policies[tag]=report
 if tags.size()==4:check(output.policies.v85.starting_hash==output.policies.v88.starting_hash and output.policies.v85.starting_hash==output.policies.v85_v88.starting_hash and output.policies.v85.starting_hash==output.policies.v93.starting_hash,"same exact synthetic pincer starting state")
 if tags.size()==2:check(output.policies.v942.starting_hash==output.policies.v95.starting_hash,"exact identical initial sector for V94.1 and V94.2")
 output.checks=checks;output.failures=failures
 var f=FileAccess.open(args[0],FileAccess.WRITE);f.store_string(JSON.stringify(output));f.close()
 print("V95 MATCHED PINCER COMPARISON ",checks-failures,"/",checks);quit(1 if failures else 0)
