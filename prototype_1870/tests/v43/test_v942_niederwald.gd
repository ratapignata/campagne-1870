extends "res://tests/v43/test_v94_defence.gd"
const Hard942=preload("res://war_engine/ai/french_hard_v942.gd")
const Wood942=preload("res://war_engine/ai/french_woodland_v942.gd")

func eastern942(active: Array=["fr_16"]):
 var pack=data.duplicate(true);var ids=["fr_16","fr_17","fr_18","fr_19","qg_fr_Lartigue","art_fr_Lartigue0","fr_29","fr_30","fr_7","fr_9","fr_14","pru_36","art_pr_Schachtmeyer0"]
 pack.units=pack.units.filter(func(u):return str(u.id) in ids);pack.rules.fog.enabled=false
 for u in pack.units:u.arrival_turn=1
 var e=Rules.new(pack);e.new_game(1,"hard");e.state.turn=3;e.state.seed=94203;e.state.ai_style=1
 for n in range(e.state.units.size()):
  var u=e.state.units[n];u.done=str(u.id) not in active
  if u.id=="pru_36":u.cell=[25,15]
  if u.id=="art_pr_Schachtmeyer0":u.cell=[26,14]
  if u.id=="fr_7":u.cell=[11,5]
  if u.id=="fr_9":u.cell=[13,10]
  if u.id=="fr_14":u.cell=[18,6];u.entrenched=true
 e.refresh_support(false);e.refresh_intel();return e

func prepare942(e):
 var view=observed(e);var p=Planning.new(view.pack,view.state);var b=Hard942.new();b.profiles=profiles;b.settings=profiles.hard
 return {"e":p,"b":b,"d":b.current_defence(p)}

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var e=eastern942();var p=prepare942(e);var n=p.e.unit_index("fr_16");var c=p.b.woodland94
 check(e.validate(e.state) and c.cells.size()==19,"representative eastern strip retains the actual nineteen-hex Niederwald and native terrain")
 check(p.e.distance(p.e.unit_cell(p.e.state.units[n]),int(c.anchor))>3 and Wood942.eastern_strip(p.e,n,c),"eastern infantry beyond old center radius is one or two steps from the real wood")
 var saved=p.e.state.duplicate(true);var occupancy=p.e.planning_occupants.duplicate();var pack=p.e.pack.duplicate(true)
 var a=Wood942.enter(p.e,p.d,c,n)
 print("ENTRY ",a)
 check(a.get("kind","")=="move" and a.get("v942_eastern_wood",false),"new local recruitment finds a legal covered destination")
 check(p.e.state==saved and p.e.pack==pack and p.e.planning_occupants==occupancy,"all approach forecasts preserve state, terrain and planning occupancy")
 if a.get("kind","")!="move":quit(1);return
 check(Woods94.reposition(p.e,p.d,c,n).is_empty(),"archived V94 cannot recruit this regiment despite its nearby forest")
 var after=Global93.report(p.e,p.d,n,int(a.path[-1]));var links=Woods94.fresh_links(p.e,n,int(a.path[-1]))
 check(c.cells.has(int(a.path[-1])) and not after.danger and after.exits>=2 and after.projected>=2 and links.command_ok and links.supply_ok and not links.encircled,"chosen forest destination has current and projected exits plus both actual networks")
 var brain=bot();var view=observed(e);saved=view.duplicate(true);a=brain.choose(view)
 check(brain.french_hard_brain is Hard942 and a.get("v942_eastern_wood",false) and view==saved,"production Hard dispatcher chooses the local forest approach without mutating its observation")
 var actor=e.unit_index(a.get("unit",""));var old_ap=int(e.state.units[actor].ap);var cost=e.path_cost(a.path,actor) if a.has("path") else -1
 check(a.kind=="move" and dispatch(e,a) and e.state.units[actor].ap==old_ap-cost and e.validate(e.state),"real forest entry pays native road and forest costs without teleportation")
 check(e.state.units[actor].command_ok and e.state.units[actor].supply_ok and not e.state.units[actor].encircled,"links remain valid after the actual paid move")
 var fixed={}
 for u in e.state.units:
  if u.id in ["fr_29","fr_30","art_fr_Lartigue0","fr_7","fr_9"]:fixed[u.id]=u.cell.duplicate()
 var dug=false;var actions=[]
 for turn in range(3):
  for step in range(40):
   a=brain.choose(observed(e));actions.append(a.duplicate(true))
   check(dispatch(e,a) and e.validate(e.state),"native follow-up order after forest entry")
   if e.state.units[actor].entrenched:dug=true
   if a.kind=="end":break
  if dug:break
  e.end_side()
  for u in e.state.units:u.done=str(u.id)!="fr_16"
 print("FOLLOW ",actions)
 check(dug and e.pack.map.tiles[e.unit_cell(e.state.units[actor])]=="forest","column forms line and pays entrenchment by the first affordable activation inside the wood")
 for id in fixed:check(e.state.units[e.unit_index(id)].cell==fixed[id],"local infantry staging preserves cavalry, battery and objective post: "+id)
 var store=Store.new("user://v942_wood.json","v942");var restored=Rules.new(e.pack)
 check(store.save_game(e) and store.load_game(restored) and JSON.parse_string(JSON.stringify(e.state))==JSON.parse_string(JSON.stringify(restored.state)),"entrenched woodland state roundtrips through unchanged saves")
 check(bot().choose(observed(e))==bot().choose(observed(restored)),"same decision reconstructs without a new saved mission flag")
 for id in ["fr_16","fr_17","fr_18","fr_19"]:
  e=eastern942([id]);p=prepare942(e);n=p.e.unit_index(id);a=Wood942.enter(p.e,p.d,p.b.woodland94,n)
  check(not a.is_empty(),"each actual eastern initial position can reach a safe forest post: "+id)
 e=eastern942();p=prepare942(e);n=p.e.unit_index("fr_16");c=p.b.woodland94
 for id in ["fr_29","fr_30","art_fr_Lartigue0","qg_fr_Lartigue"]:check(not Wood942.eastern_strip(p.e,p.e.unit_index(id),c),"forest recruitment excludes non-infantry: "+id)
 p.d.battery_screens[n]=p.e.unit_cell(p.e.state.units[n]);check(Wood942.enter(p.e,p.d,c,n).is_empty(),"indispensable battery screen is not pulled into the forest")
 p.d.battery_screens.erase(n);p.d.garrisons[n]=true;check(Wood942.enter(p.e,p.d,c,n).is_empty(),"assigned objective garrison is not recruited")
 p.d.garrisons.erase(n)
 for at in c.cells:
  for k in p.e.neighbours(at):p.d.blockers[k]=true
 p.d.forecasts93.clear();check(Wood942.enter(p.e,p.d,c,n).is_empty(),"no forest entry is offered when all native escape exits are blocked")
 e=eastern942();e.state.ai_difficulty="medium";view=observed(e);var frozen=load("res://war_engine/ai/v75_normal_ai.gd").new();frozen.profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v75.json"))
 check(bot().choose(view)==frozen.choose(view) and is_equal_approx(e.french_fire_received_factor(),.85),"Normal decisions and fifteen-percent protection remain frozen")
 e.state.ai_difficulty="hard";check(is_equal_approx(e.french_fire_received_factor(),.75) and e.battle_turn_limit()==20 and int(data.weapons.chassepot.range)==4 and int(data.unit_types.cavalry.charge_ap)==8,"Hard protection, twenty turns, four-hex Chassepot and two-PA charge remain intact")
 print("V94.2 NIEDERWALD EASTERN INFANTRY ",checks-failures,"/",checks);quit(1 if failures else 0)
