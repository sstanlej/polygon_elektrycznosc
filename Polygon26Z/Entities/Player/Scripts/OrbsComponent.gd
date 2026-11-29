class_name OrbsComponent extends Node2D

signal orbs_changed(orbs_queue: Array[OrbData])
signal cooldown_changed(new_cooldown: float)

@export var slots_amount: int = 3
@export var available_orbs: Array[OrbData] = []
@export var base_orb_cooldown: float = 1.0:
	set(value):
		base_orb_cooldown = value
		_update_cooldown()
@export var orb_generation_timer: Timer
@export var orb_cast_timer: Timer

@onready var caster: Creature = get_parent() as Creature

var orbs_queue: Array[OrbData] = []
var can_cast: bool = true
var current_orb_cooldown: float = base_orb_cooldown
var grid_manager: GridManager

var _cooldown_multiplier: float = 1.0

func _ready() -> void:
	grid_manager = get_tree().get_first_node_in_group("GridManager") as GridManager

	if orb_cast_timer:
		orb_cast_timer.one_shot = true

	if caster and caster.status_effects_component:
		var effects_component: StatusEffectsComponent = caster.status_effects_component
		_cooldown_multiplier = effects_component.get_stat_multiplier(StatusEffectsComponent.StatType.ORB_COOLDOWN)
		effects_component.stat_multiplier_changed.connect(_on_stat_multiplier_changed)

	_update_cooldown()
	add_random_orbs(slots_amount + 1)
	if orb_generation_timer and orbs_queue.size() <= slots_amount:
		orb_generation_timer.start()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Spell1"):
		try_cast_spell(true)
	elif event.is_action_pressed("Spell2"):
		try_cast_spell(false)

func try_cast_spell(is_primary: bool) -> void:
	if not can_cast:
		print("Can't cast, on cooldown!")
		return

	var current_orb: OrbData = get_current_orb()
	if not current_orb:
		return

	var spell: SpellData = current_orb.primary_spell if is_primary else current_orb.secondary_spell
	if not spell:
		return

	if spell.cast(caster, get_global_mouse_position(), grid_manager):
		consume_current_orb()

func add_random_orbs(amount: int) -> void:
	if available_orbs.is_empty():
		return
	for i in amount:
		orbs_queue.append(available_orbs.pick_random())
	orbs_changed.emit(orbs_queue)

func pop_current_orb() -> OrbData:
	var current_orb: OrbData = orbs_queue.pop_front()
	orbs_changed.emit(orbs_queue)
	return current_orb

func get_current_orb() -> OrbData:
	if orbs_queue.is_empty():
		return null
	return orbs_queue[0]

func get_generation_time_left() -> float:
	return orb_generation_timer.time_left if orb_generation_timer else 0.0

func consume_current_orb() -> void:
	pop_current_orb()
	can_cast = false
	if orb_cast_timer:
		orb_cast_timer.start()
	if orb_generation_timer and orb_generation_timer.is_stopped():
		orb_generation_timer.start()

func _on_stat_multiplier_changed(stat_type: StatusEffectsComponent.StatType, new_multiplier: float) -> void:
	if stat_type == StatusEffectsComponent.StatType.ORB_COOLDOWN:
		_cooldown_multiplier = new_multiplier
		_update_cooldown()

func _update_cooldown() -> void:
	current_orb_cooldown = maxf(0.05, base_orb_cooldown * _cooldown_multiplier)
	if orb_generation_timer:
		orb_generation_timer.wait_time = current_orb_cooldown
	if orb_cast_timer:
		orb_cast_timer.wait_time = current_orb_cooldown
	cooldown_changed.emit(current_orb_cooldown)

func _on_orb_generation_timer_timeout() -> void:
	if orbs_queue.size() <= slots_amount:
		add_random_orbs(1)
	if orb_generation_timer and orbs_queue.size() > slots_amount:
		orb_generation_timer.stop()

func _on_orb_cast_timer_timeout() -> void:
	can_cast = true
