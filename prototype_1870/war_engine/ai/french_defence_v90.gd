extends "res://war_engine/ai/french_defence_v89.gd"
const Retreat90=preload("res://war_engine/ai/french_retreat_v90.gd")
const Depth90=preload("res://war_engine/ai/french_depth_v90.gd")
var withdraw90: Dictionary={}
var screens90: Dictionary={}
var depth90: Dictionary={}
var support90: Dictionary={}
func prepare(e,links: Dictionary={}):
 withdraw90={};screens90={};depth90={};support90={}
 super.prepare(e,links)
 Retreat90.prepare(e,self);Depth90.prepare(e,self)
