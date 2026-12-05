# GDScript Style (Godot 4.x)

## File order

1. `@tool`, `@icon`, `class_name`, `extends`
2. doc comment
3. signals
4. enums
5. constants
6. `@export` variables
7. public variables
8. private variables (`_name`)
9. `@onready` variables
10. built-in virtual methods (`_init`, `_enter_tree`, `_ready`, `_process`, `_physics_process`, etc.)
11. public methods
12. private methods

## Typing

```gdscript
@export_range(0.0, 100.0) var speed: float = 10.0
var _velocity: Vector2 = Vector2.ZERO

func apply_damage(amount: int) -> void:
    health -= amount

func find_target() -> Node2D:
    return null
```

- Prefer inferred static typing when clear: `var count := 0`.
- Type arrays/dicts when possible.
- Avoid `Variant` unless required.

## Naming

- Classes/nodes: `PascalCase`.
- Functions/vars/signals: `snake_case`.
- Constants/enums: `UPPER_SNAKE_CASE`.
- Private members: prefix `_`.
- Booleans: `is_`, `has_`, `can_` when clear.

## Signals

```gdscript
signal health_changed(current: int, max_health: int)
```

Emit with typed args. Connect with callables: `button.pressed.connect(_on_button_pressed)`.
