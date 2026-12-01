extends "res://tests/v43/test_v701.gd"
const Reference70=preload("res://tests/reference_v70/tactical_ai.gd")
const Reference702=preload("res://tests/reference_v702/tactical_ai.gd")
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 var cases=[]
 var gun=small(["art_fr_Pellé0","fr_7","pru_36","qg_fr_Pellé"],[[10,5],[11,5],[10,8],[9,2]]);gun.state.units[0].deployed=true;gun.state.units[1].done=false;cases.append(gun)
 cases.append(masked())
 var crisis=small(["art_fr_Pellé0","pru_36","qg_fr_Pellé"],[[10,2],[11,6],[9,1]]);crisis.state.units[0].deployed=true;crisis.state.units[0].ammo_level=2;cases.append(crisis)
 var world=Rules.new(data);world.new_game(1,"medium");cases.append(world)
 for style in [0,1]:
  for index in range(cases.size()):
   var base=cases[index];var e=Rules.new(base.pack,base.state.duplicate(true));e.normalize();e.state.ai_difficulty="medium";e.state.ai_style=style
   var current=bot();var previous=Reference70.new();previous.profiles=profiles
   for step in range(8 if index<3 else 2):
    var view=e.observation(0);var known=[]
    if index<3:
     for n in range(e.state.units.size()):
      if int(e.state.units[n].side)==1:known.append(n)
     view=e.observation(0,known)
    var before=view.duplicate(true);var reference_view=view.duplicate(true);reference_view.state.ai_difficulty="hard"
    var expected=previous.choose(reference_view);var action=current.choose(view)
    check(action==expected and current.relocation==previous.relocation,"French Normal reproduces V70 Hard actions AND relocation over a real sequence")
    check(view==before and dispatch(e,action) and e.validate(e.state),"normal reference order pays native costs and does not modify its observation")
    if action.kind=="end":break
 var fixed=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles_v70.json"))
 check(fixed==profiles,"frozen V70 profile matches the published reference settings")
 var isolated_normal=bot();isolated_normal.profiles=profiles.duplicate(true);isolated_normal.profiles.hard.fire=9999
 var protected_world=small(["fr_9","pru_36","qg_fr_Pellé"],[[11,5],[11,8],[10,2]]);protected_world.pack.map.tiles[protected_world.index(Vector2i(11,5))]="village"
 var protected_view=observed(protected_world);protected_view.state.ai_difficulty="medium";var expected_view=protected_view.duplicate(true);expected_view.state.ai_difficulty="hard"
 var original_normal=Reference70.new();original_normal.profiles=fixed
 var fixed_order=original_normal.choose(expected_view)
 check(fixed_order.kind=="entrench" and isolated_normal.choose(protected_view)==fixed_order and isolated_normal.french_normal_brain.profiles==fixed,"later Hard-profile edits cannot alter the frozen V70 Normal")
 # Critical-fire distinction is retained: new Hard fires, Normal preserves V70 recovery.
 var e=Rules.new(crisis.pack,crisis.state.duplicate(true));e.normalize();var normal_view=observed(e);normal_view.state.ai_difficulty="medium"
 var normal_order=bot().choose(normal_view);var hard_view=observed(e);var hard_order=bot().choose(hard_view)
 check(normal_order.kind=="rest" and hard_order.kind=="fire","Normal keeps V70 recovery; current Hard retains V70.2 critical cannon fire")
 for style in [0,1]:
  for side in [0,1]:
   for mode in ["medium","hard"]:
    # French Normal is checked above; French Hard deliberately evolves in
    # V70.4. Keep exact parity checks for both unchanged Prussian policies.
    if side==0:continue
    e=small(["art_fr_Pellé0","fr_7","pru_36","pru_37","qg_fr_Pellé","qg_pr_Sandrart"],[[10,5],[11,5],[10,8],[12,8],[9,2],[11,12]])
    e.state.side=side;e.state.ai_difficulty=mode;e.state.ai_style=style;e.state.units[0].deployed=true
    for u in e.state.units:u.done=false
    var current=bot();var former=Reference702.new();former.profiles=profiles
    for step in range(6):
     var known=[]
     for n in range(e.state.units.size()):
      if int(e.state.units[n].side)!=side:known.append(n)
     var view=e.observation(side,known);var before=view.duplicate(true);var action=current.choose(view);var expected=former.choose(view)
     check(action==expected and current.relocation==former.relocation and view==before,"both Prussian policies are unchanged from V70.2")
     check(dispatch(e,action) and e.validate(e.state),"preserved policy executes native legal orders")
     if action.kind=="end":break
 world=Rules.new(data);world.new_game(1,"medium");var store=Store.new("user://v703.json","v703");var loaded=Rules.new(data)
 check(store.save_game(world) and store.load_game(loaded) and loaded.state==world.state,"Normal difficulty and all game state survive native save/load")
 print("V70.3 NORMAL V70 ",checks-failures,"/",checks);quit(1 if failures else 0)
