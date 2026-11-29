class_name Hitbox extends Area2D

@export var damage: int = 1
@export var target_knockback: float = 500.0
@export var self_knockback: float = 400.0
@export_range(0.05, 5.0, 0.05, "or_greater") var hit_cooldown: float = 0.5

@onready var owner_creature: Creature = get_parent() as Creature

var _hurtboxes_inside: Array[Hurtbox] = []
var _cooldown_timer: float = 0.0

func _ready() -> void:
    if not area_entered.is_connected(_on_area_entered):
        area_entered.connect(_on_area_entered)                                                                             
    if not area_exited.is_connected(_on_area_exited):
        area_exited.connect(_on_area_exited)                                                                               
    set_physics_process(false)

func _physics_process(delta: float) -> void:
    if _cooldown_timer > 0.0:
        _cooldown_timer -= delta                                                                                           
        return                                                                                                             

    for i in range(_hurtboxes_inside.size() - 1, -1, -1):
        var hurtbox: Hurtbox = _hurtboxes_inside[i]                                                                        
        if not is_instance_valid(hurtbox) or not is_instance_valid(hurtbox.creature):                                      
            _hurtboxes_inside.remove_at(i)                                                                                 
            continue                                                                                                       
        _hit(hurtbox.creature)                                                                                             
        return                                                                                                             

    if _hurtboxes_inside.is_empty():
        set_physics_process(false)                                                                                         

func _on_area_entered(area: Area2D) -> void:
    var hurtbox := area as Hurtbox
    if not hurtbox or not hurtbox.creature or hurtbox.creature == owner_creature:
        return                                                                                                             

    if not hurtbox in _hurtboxes_inside:
        _hurtboxes_inside.append(hurtbox)                                                                                  

    if _cooldown_timer <= 0.0:
        _hit(hurtbox.creature)                                                                                             

    set_physics_process(true)

func _on_area_exited(area: Area2D) -> void:
    var hurtbox := area as Hurtbox
    if hurtbox and hurtbox in _hurtboxes_inside:
        _hurtboxes_inside.erase(hurtbox)                                                                                   
        if _hurtboxes_inside.is_empty() and _cooldown_timer <= 0.0:                                                        
            set_physics_process(false)                                                                                     

func _hit(target: Creature) -> void:
    _cooldown_timer = hit_cooldown

    if damage > 0 and target.health_component:
        target.health_component.take_damage(damage)                                                                        

    var knockback_dir: Vector2 = (target.global_position - global_position).normalized()
    if knockback_dir == Vector2.ZERO:
        knockback_dir = Vector2.RIGHT

    if target_knockback > 0.0 and target.movement_controller:
        target.movement_controller.apply_impulse(knockback_dir * target_knockback)

    if self_knockback > 0.0 and owner_creature and owner_creature.movement_controller:
        owner_creature.movement_controller.apply_impulse(-knockback_dir * self_knockback)
        