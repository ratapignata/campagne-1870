extends "res://war_engine/ai/french_defence_v87.gd"
const Global93=preload("res://war_engine/ai/french_encirclement_v93.gd")
var forecasts93: Dictionary={}
var ready93=false
func prepare(e,links: Dictionary={}):
 ready93=false;forecasts93={};super.prepare(e,links);ready93=true
func needs_withdrawal(e,n: int,pos: int) -> bool:
 # Alarm the current post early. Preserve V85's destination model so that an
 # improving covered second line is not rejected for residual forecast risk;
 # the final global move guard still checks every offered destination.
 if ready93 and origin_links.has(n) and pos==int(origin_links[n].pos) and not networks.is_empty() and Global93.combat_unit(e,n) and Global93.report(e,self,n,pos).danger:return true
 return super.needs_withdrawal(e,n,pos)
