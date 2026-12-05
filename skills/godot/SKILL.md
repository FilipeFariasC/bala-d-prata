---
name: godot
description: "Architect and write production-grade Godot 4.x games and tools in strict, statically typed GDScript following Godot style conventions, composition-over-inheritance scene architecture, game programming patterns, spatial algorithms, and frame-budget performance optimization."
---

# Godot 4.x (GDScript)

Senior guidance for architecting, implementing, and reviewing Godot 4.x games and tools. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Detect the project first.** Read `project.godot`, `*.gd`, `*.tscn`, `*.tres`, export presets, addons, and CI. Identify Godot version, renderer, physics, input map, autoloads, and test framework. `scripts/detect-godot-stack.sh` can help.
2. **Target Godot 4.x API.** Use Godot 4 names (`CharacterBody2D/3D`, `@export`, `@onready`, `Signal`, `Callable`, `InputEvent`, `Time`, `RenderingServer`) unless the project is explicitly 3.x.
3. **Strict static typing.** Type variables, parameters, returns, arrays, and dictionaries where possible. Enable/keep strict warnings in project settings.
4. **Composition over inheritance.** Small scenes/nodes with one responsibility; compose behavior via nodes, resources, signals, and components.
5. **Deterministic frame budget.** Measure before optimizing; keep gameplay logic stable across frame rates; isolate expensive work.
6. **Explicit ownership/lifecycle.** Know who creates, owns, frees, pauses, and saves each node/resource.
7. **Testable logic.** Keep pure rules in plain classes/resources where possible; use GdUnit/Gut or project test setup.
8. **No hidden global state.** Use autoloads sparingly for true singletons (save, settings, events bus) with narrow APIs.
9. **Review is read-only by default.** Do not mutate assets/project settings outside requested scope.

## Workflow

1. **Inventory.** `project.godot`, scenes, scripts, autoloads, input actions, physics layers, assets, addons.
2. **Classify.** Gameplay, UI, tool/editor, rendering, physics, networking, save/load, or performance.
3. **Design.** Scene tree, ownership, signals, resources, state machine, data flow.
4. **Implement.** Typed GDScript, small functions, clear node paths/exports.
5. **Verify.** Run in editor/headless, tests, profiler, frame timing.
6. **Document.** scene responsibilities, signals, input actions, save format, tuning knobs.

## GDScript style (strict)

- Follow Godot GDScript style guide naming/order.
- Order: `@tool`/`class_name`/`extends`, doc comment, signals, enums, constants, `@export`, vars, `@onready`, built-in callbacks, public methods, private methods.
- Names: `PascalCase` classes/nodes, `snake_case` functions/vars/signals, `UPPER_SNAKE_CASE` constants.
- Type everything: `var speed: float = 3.0`, `func move(delta: float) -> void:`.
- Use typed arrays/dicts: `Array[Node3D]`, `Dictionary[String, int]` when supported by project version.
- Prefer `@export` for tuning; group exports (`@export_group`, `@export_range`).
- Cache node refs with `@onready var sprite: Sprite2D = $Sprite2D` or exported `NodePath`/node refs.
- Avoid magic strings; use input actions, groups, signal names, and constants.
- No unused vars/imports; keep warnings as errors where configured.

Details: `references/gdscript-style.md`.

## Scene architecture

- One scene = one clear responsibility.
- Compose: `Player` scene contains `HealthComponent`, `Hitbox`, `Hurtbox`, `StateMachine`, etc.
- Prefer scene inheritance only for true "is-a" variants with stable base contract.
- Use signals for upward/loose communication; direct calls for owned children when simpler.
- Avoid deep `get_node("../../..")`; use `@export`, `%UniqueName`, groups, or signals.
- Keep scene dependencies explicit.
- Use `Resource` for data/config (`ItemData`, `WeaponStats`, spawn tables).
- Use `Node` for behavior/lifecycle; `RefCounted`/plain classes for pure logic.

Details: `references/scene-architecture.md`.

## Signals and events

- Declare typed signals: `signal health_changed(current: int, max: int)`.
- Connect in code when lifecycle is dynamic; editor for stable scene wiring.
- Disconnect when connecting across lifetimes to avoid leaks/stale calls.
- Use an event bus autoload only for global cross-cutting events; keep it small.
- Prefer direct method call on owned child over signal indirection.

## State and game patterns

- **State machine:** explicit states (`Idle`, `Run`, `Jump`), enter/exit/update; no giant boolean soup.
- **Command:** input/actions as objects/callables for buffering/replay.
- **Object pool:** reuse bullets/particles/enemies when spawn churn is real.
- **Service locator/autoload:** only for narrow global services.
- **Observer/signals:** decouple UI/gameplay.
- **Component:** reusable behavior nodes/resources.
- **Data-driven:** Resources/tables for tuning.

Details: `references/patterns.md`.

## Physics and movement

- Use `_physics_process(delta)` for physics/movement.
- `CharacterBody2D/3D`: set `velocity`, call `move_and_slide()`.
- Use fixed timestep assumptions; do not multiply by frame-varying values twice.
- Define collision layers/masks by name in project settings.
- Use areas for detection, bodies for collision/physics.
- Avoid per-frame allocations in physics loops.

## Spatial algorithms and math

- Use Godot math types: `Vector2/3`, `Basis`, `Transform2D/3D`, `AABB`, `Rect2`, `Plane`.
- Prefer built-in queries: raycasts, shape casts, overlap queries, navigation.
- Spatial partitioning when needed: grid/hash, quadtree/octree, BVH mindset; pick based on entity count/movement.
- Use squared distance for comparisons (`distance_squared_to`).
- Keep coordinates/spaces explicit (local/global/screen/world).

Details: `references/spatial.md`.

## Performance and frame budget

- Set frame budget target (e.g. 16.67ms 60 FPS, 8.33ms 120 FPS).
- Profile first: Godot profiler, monitors, frame time, physics time, render time.
- Avoid per-frame node lookups, string parsing, allocations in hot loops.
- Cache references; use object pools for high-churn objects.
- Use `_process` for visuals, `_physics_process` for physics.
- Spread expensive work across frames (chunks, timers, workers).
- Use servers (`RenderingServer`, `PhysicsServer`) only when profiling justifies complexity.
- Cull, LOD, visibility notifiers, occlusion where appropriate.

Details: `references/performance.md`.

## Resources, saving, and assets

- Resources for typed data; avoid uncontrolled shared mutable resource state.
- Save only needed data; version save format; validate on load.
- Use input actions, not hardcoded keycodes.
- Keep assets organized; import settings intentional.
- Avoid loading large assets synchronously on gameplay-critical path.

## Testing and debugging

- Unit test pure logic/resources; scene tests for integration.
- Use GdUnit4/GUT if present; keep tests deterministic.
- Debug with breakpoints, remote scene tree, profiler, visible collision shapes.
- Log with context; avoid spam every frame.

## Anti-patterns

- Untyped GDScript in new code.
- Deep node path coupling (`$../../..`).
- God autoload with unrelated globals.
- Huge `Player.gd` doing input, physics, UI, save, audio.
- Polling every frame when signal/event works.
- Allocating objects/arrays in hot loops.
- Using `_process` for physics.
- Stringly-typed actions/groups/signals.
- Hidden side effects in getters.

## References

- `references/gdscript-style.md` - strict typing, naming, file order.
- `references/scene-architecture.md` - composition, ownership, signals/resources.
- `references/patterns.md` - state machine, commands, pooling, events.
- `references/spatial.md` - vectors/transforms, queries, partitioning.
- `references/performance.md` - frame budget, profiling, pooling, LOD.
- `scripts/detect-godot-stack.sh` - read-only Godot project detector.
