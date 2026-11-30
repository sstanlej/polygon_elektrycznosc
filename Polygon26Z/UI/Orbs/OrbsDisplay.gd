class_name OrbsDisplay extends VBoxContainer

@export var orbs_component: OrbsComponent
@export var orb_slot_scene: PackedScene
@export var generation_bar: ProgressBar
@export var active_slot_tint: Color = Color(1.0, 0.1, 0.0, 1.0)

var _slots: Array[OrbSlot] = []

func _ready() -> void:
	if not orbs_component:
		return

	_build_slots(orbs_component.slots_amount)
	orbs_component.orbs_changed.connect(_on_orbs_changed)
	orbs_component.cooldown_changed.connect(_on_cooldown_changed)

	_on_cooldown_changed(orbs_component.current_orb_cooldown)
	_on_orbs_changed(orbs_component.orbs_queue)

func _process(_delta: float) -> void:
	if orbs_component and generation_bar:
		generation_bar.value = orbs_component.get_generation_time_left()

func _build_slots(amount: int) -> void:
	for child in get_children():
		if child is OrbSlot:
			child.queue_free()
	_slots.clear()

	if not orb_slot_scene:
		return

	for i in amount:
		var slot_instance := orb_slot_scene.instantiate() as OrbSlot
		add_child(slot_instance)
		_slots.append(slot_instance)
		if i == amount - 1:
			slot_instance.self_modulate = active_slot_tint

func _on_orbs_changed(orbs_queue: Array[OrbData]) -> void:
	for slot in _slots:
		slot.remove_orb()

	for i in orbs_queue.size():
		var slot_index: int = _slots.size() - 1 - i
		if slot_index < 0:
			return
		_slots[slot_index].set_orb(orbs_queue[i])

func _on_cooldown_changed(new_cooldown: float) -> void:
	if generation_bar:
		generation_bar.max_value = new_cooldown
