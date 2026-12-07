extends Control
var elapsed := 0.0
var tickets := 0
func _ready() -> void:
	%Ticket.pressed.connect(_stamp)
	$Playbill.entered_game.connect(func(_first): %Ticket.grab_focus())
	_refresh()

func _physics_process(delta: float) -> void:
	elapsed += delta
	%Clock.text = "Shift time   %02d:%02d" % [floori(elapsed / 60), floori(elapsed) % 60]

func _stamp() -> void:
	tickets += 1
	_refresh()

func _refresh() -> void:
	%Shift.text = "Ticket booth   /   Tickets stamped   %d" % tickets
