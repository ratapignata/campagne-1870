extends "res://war_engine/ai/french_defence_v88.gd"
const Posts89=preload("res://war_engine/ai/french_positions_v89.gd")
var alerts89: Dictionary={}
func prepare(e,links: Dictionary={}):
 alerts89={}
 super.prepare(e,links)
 Posts89.forecast(e,self)
