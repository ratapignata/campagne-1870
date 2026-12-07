extends "res://tests/v43/test_v701.gd"
const Reference703=preload("res://tests/reference_v703/tactical_ai.gd")
func previous():
 var brain=Reference703.new();brain.profiles=profiles;return brain
func _initialize():
 data=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/regimental_trial_v43.json"));profiles=JSON.parse_string(FileAccess.get_file_as_string("res://packs/1870/ai_profiles.json"))
 # An exposed target can be more productive than an entrenched formation on
 # an objective. Both versions use identical stats and the real firing cost.
 var e=small(["art_fr_Pellé0","fr_7","pru_36","pru_37","qg_fr_Pellé"],[[10,1],[9,3],[11,5],[10,6],[9,0]])
 e.state.units[0].deployed=true;e.pack.map.tiles[e.unit_cell(e.state.units[2])]="village";e.state.units[2].entrenched=true
 var old_world=Rules.new(e.pack,e.state.duplicate(true));old_world.normalize()
 var view=observed(e);var before=view.duplicate(true);var pack_before=e.pack.duplicate(true);var state_before=e.state.duplicate(true)
 var old_order=previous().choose(view);var order=bot().choose(view)
 check(old_order.kind=="fire" and old_order.target=="pru_36","V70.3 reproduces the protected objective target")
 check(order.kind=="fire" and order.target=="pru_37","V70.4 selects the more damaging legal cannon shot")
 check(view==before and e.pack==pack_before and e.state==state_before,"forecast restores variance and changes neither observation nor live state")
 check(FirePlan.expected_loss(e,0,3)>FirePlan.expected_loss(e,0,2) and e.pack==pack_before,"native mean forecast includes cover and range without changing rules")
 check(dispatch(old_world,old_order) and dispatch(e,order),"both compared cannon shots execute through the native engine")
 check(e.state.events[-1].loss>old_world.state.events[-1].loss,"chosen cannon target suffers greater real losses with the same initial combat seed")
 check(e.state.units[0].ap==4 and old_world.state.units[0].ap==4,"both cannon shots pay the existing three PA")
 check(e.state.units[0].ammo_level==old_world.state.units[0].ammo_level,"no free ammunition accompanies target selection")
 # Rifle target choice also accounts for actual formation and cover: a
 # marching column is a better opportunity than a fortified village here.
 e=small(["fr_9","pru_36","pru_37","qg_fr_Pellé"],[[10,3],[11,5],[10,5],[9,1]])
 e.pack.map.tiles[e.unit_cell(e.state.units[1])]="village";e.state.units[1].entrenched=true;e.state.units[2].formation="column"
 old_world=Rules.new(e.pack,e.state.duplicate(true));old_world.normalize()
 view=observed(e);before=view.duplicate(true);old_order=previous().choose(view);order=bot().choose(view)
 check(old_order.kind=="fire" and old_order.target=="pru_36" and order.kind=="fire" and order.target=="pru_37","rifles select the exposed column rather than the protected objective target")
 check(view==before and dispatch(old_world,old_order) and dispatch(e,order),"both rifle target choices use the unchanged native engine")
 var new_exchange=e.state.events[-1];var old_exchange=old_world.state.events[-1]
 check(new_exchange.loss>old_exchange.loss and new_exchange.loss-new_exchange.return_loss>old_exchange.loss-old_exchange.return_loss,"better rifle target produces more damage and a better net exchange after real retaliation")
 check(e.state.units[0].ap==8 and old_world.state.units[0].ap==8,"both rifle target choices pay exactly two PA")
 # Preserve the covered strongpoint even at contact. Simply forcing a second
 # volley had weakened the twenty-turn defence in the first experiment.
 e=small(["fr_9","pru_36","qg_fr_Pellé"],[[10,5],[10,6],[9,2]])
 e.pack.map.tiles[e.unit_cell(e.state.units[0])]="forest"
 old_world=Rules.new(e.pack,e.state.duplicate(true));old_world.normalize()
 var old_brain=previous();var brain=bot();old_order=old_brain.choose(observed(old_world));order=brain.choose(observed(e))
 check(old_order.kind=="entrench" and order.kind=="entrench","covered contact position keeps its useful native entrenchment")
 var shots=[0,0];var loss=[0,0]
 for pair in [[old_world,old_brain,0],[e,brain,1]]:
  for step in range(12):
   var world=pair[0];var policy=pair[1];var mode=int(pair[2]);view=observed(world);before=view.duplicate(true);order=policy.choose(view)
   check(view==before and dispatch(world,order) and world.validate(world.state),"complete contact activation stays legal and observation immutable")
   if order.kind=="fire":shots[mode]+=1;loss[mode]+=int(world.state.events[-1].loss)
   if order.kind=="end":break
 check(shots[1]==1 and shots[1]==shots[0],"both policies retain one paid volley after fortifying")
 check(e.state.units[0].entrenched and e.state.units[0].ap==0,"contact defence pays two PA for digging and two for its real volley")
 check(e.state.units[0].cell==[10,5],"infantry retains its covered defensive position")
 print("CONTACT RIFLES V703/V704 ",shots," LOSSES ",loss)
 # A spare infantry formation, screened by a friend, opens a legal lateral
 # lane and actually fires. The three occupied objectives are never stripped.
 # A separate actual rear guard keeps this formation available as the spare
 # rifle unit whose native lateral-move/volley contract is tested here.
 e=small(["fr_8","fr_7","fr_9","fr_14","fr_6","pru_36","qg_fr_Pellé","fr_12"],[[10,4],[11,5],[13,10],[18,6],[10,5],[10,8],[11,2],[12,3]])
 check(e.fire_status(0,5)=="blocked_friendly","spare rifle formation initially has no legal shot through its screen")
 brain=bot();view=observed(e);before=view.duplicate(true);var snapshot=e.state.duplicate(true);order=brain.choose(view)
 check(order.kind=="move" and order.unit=="fr_8" and brain.relocation.get("kind","")=="rifle_lane","spare infantry plans a short paid move followed by a rifle volley")
 check(view==before and e.state==snapshot,"lateral-lane forecast changes neither observation nor real state")
 var step_cost=e.step_cost(0,int(order.path[0]),int(order.path[-1]))
 check(dispatch(e,order) and e.state.units[0].ap==16-step_cost and e.state.units[0].ap>=8,"lateral movement reserves the full native rifle budget")
 order=brain.choose(observed(e));check(order.kind=="fire" and order.unit=="fr_8" and dispatch(e,order),"queued lateral volley really executes using the new observation")
 check(e.state.units[0].ap==16-step_cost-8 and e.state.events[-1].loss>0,"move and volley pay both actual costs and inflict real losses")
 check(e.state.units[1].cell==[11,5] and e.state.units[2].cell==[13,10] and e.state.units[3].cell==[18,6],"lateral firing never removes any objective garrison")
 # A hidden target must not alter either policy's chosen order.
 var world=Rules.new(data);world.new_game(1,"hard");var twin=Rules.new(data,world.state.duplicate(true));twin.normalize()
 twin.state.units[twin.unit_index("pru_55")].cell=[29,19];world.refresh_intel();twin.refresh_intel()
 check(world.observation(0)==twin.observation(0) and bot().choose(world.observation(0))==bot().choose(twin.observation(0)),"improved fire policy cannot read a hidden enemy")
 e=small(["art_fr_Pellé0","pru_36","qg_fr_Pellé"],[[10,2],[11,6],[9,1]])
 e.state.units[0].deployed=true;view=e.observation(0,[]);order=bot().choose(view)
 check(order.kind!="fire","no fire order without an authorized target")
 # V70.5 deliberately replaces French Normal; preserve either Prussian
 # policy, including their multi-order relocation state.
 for side in [0,1]:
  for mode in ["medium","hard"]:
   if side==0:continue
   for style in [0,1]:
    e=small(["art_fr_Pellé0","fr_7","pru_36","pru_37","qg_fr_Pellé","qg_pr_Sandrart"],[[10,5],[11,5],[10,8],[12,8],[9,2],[11,12]])
    e.state.side=side;e.state.ai_difficulty=mode;e.state.ai_style=style;e.state.units[0].deployed=true
    for u in e.state.units:u.done=false
    brain=bot();old_brain=previous()
    for step in range(6):
     var known=[]
     for n in range(e.state.units.size()):
      if int(e.state.units[n].side)!=side:known.append(n)
     view=e.observation(side,known);before=view.duplicate(true);order=brain.choose(view);old_order=old_brain.choose(view)
     check(order==old_order and brain.relocation==old_brain.relocation and view==before,"both Prussian policies preserve V70.3 exact decisions")
     check(dispatch(e,order) and e.validate(e.state),"preserved policy pays native costs")
     if order.kind=="end":break
 print("V70.4 EFFECTIVE FRENCH FIRE ",checks-failures,"/",checks);quit(1 if failures else 0)
