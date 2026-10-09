extends SceneTree
var checks:=0
var failures:=0
func check(ok:bool,label:String) -> void:
 checks+=1
 if not ok:
  failures+=1
  push_error(label)
func _initialize() -> void:
 call_deferred("run")
func run() -> void:
 var capacity:=AetherglassCapacity.new()
 root.add_child(capacity)
 capacity.set_capacity(72,100)
 check(capacity._gauge is ProgressBar,"real native ProgressBar retained")
 check(capacity._gauge.value==72,"real 72 percent value")
 var background:StyleBoxFlat=capacity._gauge.get_theme_stylebox("background")
 var fill:StyleBoxFlat=capacity._gauge.get_theme_stylebox("fill")
 check(background.bg_color.a>0 and background.bg_color.a<1,"default track translucent")
 check(fill.bg_color.a>0 and fill.bg_color.a<1 and fill.bg_color!=Color.WHITE,"default fill tinted/translucent")
 var custom:=Theme.new()
 var custom_background:=StyleBoxFlat.new()
 custom_background.bg_color=Color(0.2,0.1,0.3,0.25)
 var custom_fill:=StyleBoxFlat.new()
 custom_fill.bg_color=Color(0.8,0.4,0.2,0.5)
 custom.set_stylebox("gauge_background","AetherglassCapacity",custom_background)
 custom.set_stylebox("gauge_fill","AetherglassCapacity",custom_fill)
 capacity.theme=custom
 await process_frame
 check(capacity._gauge.get_theme_stylebox("background")==custom_background,"host Theme replaces track")
 check(capacity._gauge.get_theme_stylebox("fill")==custom_fill,"host Theme replaces fill")
 capacity.set_capacity(15,100)
 check(capacity._gauge.value==15,"low energy updates progress")
 capacity.set_capacity(150,100)
 check(capacity._gauge.value==100 and capacity.get_status()==&"over_capacity","over-capacity value/status retained")
 capacity.set_capacity(-1,100)
 check(capacity._gauge.value==0 and capacity.get_status()==&"unavailable","invalid state retained")
 custom_fill.bg_color=Color(0.1,0.9,0.7,0.6)
 await process_frame
 check(capacity._gauge.get_theme_stylebox("fill").bg_color==custom_fill.bg_color,"live Theme resource edits retained")
 capacity.theme=null
 await process_frame
 check(capacity._gauge.get_theme_stylebox("fill")==fill,"clearing host Theme restores library default")
 capacity.queue_free()
 await process_frame
 print("PROGRESS THEME REGRESSION: ",checks," checks, ",failures," failures")
 quit(1 if failures else 0)
