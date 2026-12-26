extends "res://war_engine/presentation/map_view.gd"

var painted_zones=0
var painted_deployed_zones=0

func draw_artillery_zone(p: Vector2,h: float,z: float,potential: bool=false):
	painted_zones+=1
	if not potential:painted_deployed_zones+=1
	super.draw_artillery_zone(p,h,z,potential)
