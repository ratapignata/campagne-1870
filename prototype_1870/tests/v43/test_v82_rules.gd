extends "res://tests/test_ai_compat0833.gd"
const Planning=preload("res://war_engine/ai/planning_engine.gd")
class Before82:
 extends "res://war_engine/core/engine.gd"
 func french_fire_received_factor() -> float:return 1.0

func sample82(fr: String="fr_9",pr: String="pru_36",mode: String="hard",human: int=1):
 var p=data.duplicate(true);p.units=[];p.rules.support.enabled=false;p.rules.fog.enabled=false;p.map.tiles.fill("plain");p.map.elevations.fill(0);p.map.river_edges=[]
 for id in [fr,pr]:
  for u in data.units:
   if u.id==id:p.units.append(u.duplicate(true))
 p.units[0].cell=[10,10];p.units[1].cell=[10,12]
 for u in p.units:u.arrival_turn=1
 var e=Rules.new(p);e.new_game(human,mode);e.state.seed=918536;e.state.side=1
 for n in range(2):
  e.state.units[n].formation="none" if e.artillery(n) or e.cavalry(n) else "line"
  e.state.units[n].deployed=e.artillery(n)
 return e

func previous82(e):return Before82.new(e.pack,e.state.duplicate(true))
func rng82(seed_value: int):
 var rng=RandomNumberGenerator.new();rng.seed=seed_value;return rng

func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var total_before=0;var total_after=0
 for fr in ["fr_9","art_fr_Pellé0","qg_fr_Pellé","fr_25"]:
  for pr in ["pru_36","art_pr_Sandrart0"]:
   var e=sample82(fr,pr);var old=previous82(e)
   check(e.state.units.size()==2,"both real scenario units selected: "+fr+" / "+pr)
   for terrain in ["plain","forest","village"]:
    for cover in [false,true]:
     if cover and e.cavalry(0):continue
     e.pack.map.tiles[e.unit_cell(e.state.units[0])]=terrain;old.pack.map.tiles[old.unit_cell(old.state.units[0])]=terrain
     e.state.units[0].entrenched=cover;old.state.units[0].entrenched=cover
     for seed_value in range(20):
      var before=old.shot_loss(1,0,rng82(seed_value));var after=e.shot_loss(1,0,rng82(seed_value))
      check(after<=before and absi(after-roundi(float(before)*0.75))<=1,"twenty-five percent fire reduction, existing terrain and entrenchment, integer rounding")
      total_before+=before;total_after+=after
     if bool(e.weapon(0).get("can_fire",true)):
      check(e.shot_loss(0,1,rng82(19))==old.shot_loss(0,1,rng82(19)),"French outgoing fire is never boosted")
 print("V82 EXPECTED SHOT LOSSES before=",total_before," after=",total_after," ratio=",float(total_after)/total_before)
 check(absf(float(total_after)/total_before-0.75)<0.002,"aggregate deterministic rifle/cannon losses are reduced by approximately twenty-five percent")
 for mode in ["medium","hard"]:
  for human in [0,1]:
   var e=sample82("fr_9","pru_36",mode,human);var old=previous82(e);var enabled=human==1;var factor_value=0.75 if mode=="hard" else 0.85
   check(is_equal_approx(e.french_fire_received_factor(),factor_value if enabled else 1.0),"French AI resistance is twenty-five percent Hard and fifteen percent Normal")
   var shot=e.fire(1,0);var old_shot=old.fire(1,0)
   check(shot.status=="ok" and old_shot.status=="ok" and shot.event.reaction==old_shot.event.reaction and e.state.units[1].ap==old.state.units[1].ap and e.state.units[0].reactions==old.state.units[0].reactions,"real incoming volley preserves firing cost and reaction budget")
   if enabled:
    check(shot.event.loss<=old_shot.event.loss and shot.event.return_loss==old_shot.event.return_loss,"real incoming damage decreases while simultaneous French return damage stays unchanged")
   else:check(e.state==old.state,"full native exchange is exactly unchanged outside the requested mode")
   e=sample82("fr_9","pru_36",mode,human);e.state.side=0;old=previous82(e);shot=e.fire(0,1);old_shot=old.fire(0,1)
   check(shot.status=="ok" and shot.event.loss==old_shot.event.loss,"active French volley causes the same losses")
   check(shot.event.return_loss<=old_shot.event.return_loss if enabled else e.state==old.state,"enemy return fire uses the same resistance without an extra reaction")
 # Native melee without a defensive volley is exactly unchanged, including
 # the charge, its price, losses, retreat and combat outcome.
 for ids in [["fr_9","pru_36"],["fr_25","pru_55"]]:
  var e=sample82(ids[0],ids[1]);e.state.units[1].cell=[10,11];e.state.units[0].reactions=0;var old=previous82(e)
  var assault=e.assault(1,0);var old_assault=old.assault(1,0)
  check(assault.status=="ok" and assault==old_assault and e.state==old.state,"full melee unchanged when no rifle volley is involved")
 var charging=sample82();charging.state.side=0;charging.state.units[1].cell=[10,11];var prior=previous82(charging)
 var native_rng=charging.combat_rng();var prior_rng=prior.combat_rng()
 var reduced=charging.shot_loss(1,0,native_rng,float(charging.pack.rules.combat.reaction_factor))
 var unreduced=prior.shot_loss(1,0,prior_rng,float(prior.pack.rules.combat.reaction_factor))
 check(reduced<=unreduced and native_rng.state==prior_rng.state,"defensive rifle volley receives protection without consuming extra randomness")
 var attack=charging.assault(0,1);var old_attack=prior.assault(0,1)
 check(attack.status=="ok" and old_attack.status=="ok" and attack.event.reaction and charging.state.units[0].ap==prior.state.units[0].ap and charging.state.units[1].reactions==prior.state.units[1].reactions,"assault defensive volley keeps its native activation rules and budget")
 var e=sample82();e.state.units[0].strength=1;e.state.units[0].casualties=e.state.units[0].initial_strength-1
 check(e.shot_loss(1,0,rng82(23))==1,"resistance cannot make the last soldier immune")
 e=sample82();e.pack.id="other_scenario";check(e.french_fire_received_factor()==1.0,"experimental resistance does not affect other scenarios")
 # Real public match setting survives every frozen Normal policy's copied
 # difficulty rewrite. No change to a persistent save or live scenario.
 for mode in ["medium","hard"]:
  e=sample82("fr_9","pru_36",mode);var original=e.state.duplicate(true);var pack=e.pack.duplicate(true)
  var view=e.observation(0,[1]);view.state.ai_difficulty="hard";var p=Planning.new(view.pack,view.state)
  check(p.french_fire_received_factor()==e.french_fire_received_factor(),"forecast keeps real match resistance through internal Normal-to-Hard rewrite")
  check(p.shot_loss(1,0,rng82(42))==e.shot_loss(1,0,rng82(42)),"planning and native loss forecasts agree with exact visible strengths")
  check(e.state==original and e.pack==pack and not e.pack.has("observed_french_fire_received"),"observation metadata never modifies live state or scenario")
 e=sample82();e.state=JSON.parse_string(JSON.stringify(e.state));e.normalize()
 var store=Store.new("user://v82_resistance.json","v82");var restored=Rules.new(e.pack)
 check(store.save_game(e),"save original V82 state")
 var bytes=FileAccess.get_file_as_bytes(store.path);var snapshot=store.export_snapshot(e,{"version":"0.8.81"})
 check(not snapshot.is_empty() and store.export_copy("user://v82_export.json",snapshot),"export complete JSON without rewriting original")
 check(FileAccess.get_file_as_bytes(store.path)==bytes and store.load_game(restored) and restored.state==e.state,"original intact and complete state roundtrip")
 var exported=Rules.new(e.pack);var exported_store=Store.new("user://v82_export.json","v82")
 check(exported_store.load_game(exported) and exported.state==e.state,"exported JSON reloads the entire exact game state")
 check(restored.french_fire_received_factor()==0.75 and restored.shot_loss(1,0,rng82(7))==e.shot_loss(1,0,rng82(7)),"resistance reconstructed identically after save/load without a new save field")
 check(not e.state.has("observed_french_fire_received"),"no new save field is required")
 var localization=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/fr.json"))
 check("25 %" in localization.difficulty_hard_detail,"difficulty menu explicitly discloses the modifier")
 print("V82 FIRE RESISTANCE ",checks-failures,"/",checks);quit(1 if failures else 0)
