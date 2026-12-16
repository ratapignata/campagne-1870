extends "res://war_engine/ai/french_defence_v87.gd"
const Corridors88=preload("res://war_engine/ai/french_corridors_v88.gd")
var alerts88: Dictionary={}
var mobility88: Dictionary={}
var routes88: Dictionary={}
var rally88=-1

func prepare(e,links: Dictionary={}):
 alerts88={};mobility88={};routes88={};rally88=-1
 super.prepare(e,links)
 Corridors88.prepare(e,self)

func needs_withdrawal(e,n: int,pos: int) -> bool:
 if alerts88.has(n) and origin_links.has(n) and int(origin_links[n].pos)==pos:return true
 return super.needs_withdrawal(e,n,pos)
