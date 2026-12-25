extends CanvasLayer

#Two glowing labels in the top left corner, shared by the minigames
@onready var top_label:Label=%TopLabel
@onready var bottom_label:Label=%BottomLabel

func show_text(top:String,bottom:String) -> void:
	top_label.text=top
	bottom_label.text=bottom
	visible=true
