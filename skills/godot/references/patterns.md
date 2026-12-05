# Game Programming Patterns (Godot)

## State machine

```gdscript
class_name State extends Node

func enter() -> void: pass
func exit() -> void: pass
func update(delta: float) -> void: pass
func physics_update(delta: float) -> void: pass
```

State machine node owns current state, handles transitions, delegates updates.
Use for player/enemy/AI/UI flows with mutually exclusive modes.

## Command/input buffering

Capture input as actions/commands; execute in physics/update.
Useful for buffering jump/attack and replay/tests.

## Object pool

For frequent spawn/despawn (projectiles, effects):
- deactivate/hide/reset object;
- return to pool;
- reuse instead of instantiate/free churn.
Measure first; Godot instancing is fine for moderate rates.

## Observer (signals)

Use signals for decoupled notifications: health changed, score updated, inventory changed.

## Component

Reusable node scripts: `HealthComponent`, `HitboxComponent`.
Expose small API and signals; no scene-specific assumptions.

## Data-driven design

Use Resources for tunable data. Designers tweak values without code changes.
