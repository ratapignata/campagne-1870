extends "res://tests/v43/test_v92_defence.gd"
func supported_line():
 var e=small(["fr_15","fr_14","fr_13","fr_12","qg_fr_Raoult","qg_fr_Pellé","pru_36","pru_37"],[[18,7],[17,6],[18,6],[17,7],[15,3],[16,3],[21,5],[22,6]])
 for n in range(4):e.pack.map.tiles[e.unit_cell(e.state.units[n])]="forest"
 e.refresh_support(false);e.refresh_intel();return e
func return_battery():
 var e=small(["art_fr_Pellé0","fr_8","fr_7","fr_9","fr_14","qg_fr_Pellé","pru_36"],[[5,5],[8,6],[11,5],[13,10],[18,6],[5,2],[13,7]])
 e.state.units[0].deployed=true;e.refresh_support(false);e.refresh_intel();return e
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=supported_line();var t=planning(e);var p=t.e;var d=t.d;var at=p.unit_cell(p.state.units[0]);var pressure=0.0;var defence=d.holding_power(p,0,-1,at);var count=0;var behind=0
 for j in d.threats:
  if p.distance(at,p.unit_cell(p.state.units[j]))<=4:
   count+=1;pressure+=p.attack_power_against(j,0)
   if p.cell(p.unit_cell(p.state.units[j])).y<p.cell(at).y:behind+=1
 for n in range(1,4):defence+=d.holding_power(p,n,-1,p.unit_cell(p.state.units[n]))
 check(e.validate(e.state) and count==2 and behind>0 and d.safe_exits(p,0,at)<=3 and pressure>=d.holding_power(p,0,-1,at),"real native fixture reproduces the former single-regiment false alarm")
 check(pressure<defence and not d.needs_withdrawal(p,0,at) and not t.b.Groups92.warned(p,d,0),"existing V85 collective strength and V92 warning both retain the supported line")
 var state=p.state.duplicate(true);var occ=p.planning_occupants.duplicate();var grouped=t.b.Groups92.withdrawal(p,d)
 check(grouped.is_empty() and p.state==state and p.planning_occupants==occ,"no broad retreat is invented when friendly support can hold the native position")
 var view=observed(e);var before=view.duplicate(true);var a=fixed().choose(view);var ap=int(e.state.units[0].ap);var start=e.state.units[0].cell.duplicate()
 check(a.kind in ["fire","entrench"] and a.unit=="fr_15" and view==before and dispatch(e,a) and e.state.units[0].cell==start and int(e.state.units[0].ap)==ap-8,"actual Hard controller pays a volley or fieldwork on its supported forest line instead of retiring toward the source")
 e=supported_line()
 for n in range(1,4):e.state.units[n].strength=300;e.state.units[n].casualties=1700
 t=planning(e);check(e.validate(e.state) and t.b.Groups92.warned(t.e,t.d,0),"weak remaining screens cannot impersonate four full defending regiments")
 e=return_battery();t=planning(e);p=t.e;state=p.state.duplicate(true);occ=p.planning_occupants.duplicate();a=t.b.late_batteries(p,t.d)
 check(a.is_empty() and p.state==state and p.planning_occupants==occ,"auxiliary gun return does not replace the first native arrival activation and restores planning flags")
 e.end_side();e.end_side();t=planning(e);p=t.e;state=p.state.duplicate(true);occ=p.planning_occupants.duplicate();a=t.b.late_batteries(p,t.d)
 check(a.get("v90_battery_return",false) and a.kind=="limber" and p.state==state and p.planning_occupants==occ,"a later silent gun can still find a real productive screened return without mutating its view")
 ap=int(e.state.units[0].ap);check(dispatch(e,a) and e.state.units[0].ap==ap-int(e.weapon(0).deployment_ap) and e.validate(e.state),"return-to-fire still pays the existing native limber cost")
 print("V92 COLLECTIVE LINE AND NATIVE GUN PRIORITY ",checks-failures,"/",checks);quit(1 if failures else 0)
