# Scene Architecture

## Composition

Build behavior from small nodes:

```text
Player (CharacterBody2D)
  Sprite2D
  CollisionShape2D
  HealthComponent
  Hurtbox
  WeaponSlot
  StateMachine
```

Each component owns one concern.

## Communication

- **Downward:** owner calls child method (owner knows child).
- **Upward:** child emits signal (child does not know owner).
- **Cross-cutting:** narrow autoload event bus or group call.
- **Data:** pass `Resource` config.

## Ownership

- Scene owns nodes it instantiates unless explicitly transferred.
- Use `queue_free()` for nodes.
- Do not free shared `Resource` objects unexpectedly.
- On despawn, disconnect external signal connections if needed.

## Autoloads

Use only for true globals: settings, save, input remap, scene transition, narrow event bus.
Do not put gameplay state for one level in autoloads.

## Resources

Use `Resource` for stats/config/loot tables/dialogue data.
Mark shared mutable resources carefully; duplicate when per-instance mutation is needed.
