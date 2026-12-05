# Frame-Budget Performance

## Budget

- 60 FPS => 16.67ms total frame.
- 120 FPS => 8.33ms.
- Reserve headroom; gameplay, physics, rendering, scripts share budget.

## Measure first

- Use Godot profiler, monitors, and frame time graph.
- Measure CPU and GPU separately.
- Reproduce worst-case scene.

## Hot-loop rules

- No `get_node()`/tree scans per frame; cache in `@onready`.
- No allocations in tight loops (arrays, strings, nodes) unless necessary.
- No debug logging every frame in release.
- Prefer simple math over complex queries.

## Techniques

- Object pooling for bullets/particles.
- Visibility culling / `VisibleOnScreenNotifier`.
- LOD for meshes.
- Spread work over frames (chunked path updates, async loading).
- Physics layers/masks to reduce collision checks.
- Baked lighting/navigation where appropriate.
- Use `_physics_process` fixed rate; `_process` for visual interpolation.

## Godot 4 specifics

- GDScript is faster in 4.x but still dynamic in hotspots; type strictly.
- Consider C#/GDExtension only for proven hot native workloads.
- Use `RenderingServer`/multimesh for massive instance counts when needed.
