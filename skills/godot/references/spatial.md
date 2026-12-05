# Spatial Algorithms and Math

## Core types

- 2D: `Vector2`, `Transform2D`, `Rect2`.
- 3D: `Vector3`, `Transform3D`, `Basis`, `AABB`, `Plane`.
- Use `global_position/global_transform` for world space.

## Distance/collision checks

- Compare squared distances: `a.distance_squared_to(b) < r * r`.
- Use `move_toward`, `lerp`, `slerp` appropriately; `move_toward` for constant speed.
- Normalize direction vectors before scaling.

## Queries

- Raycast: `PhysicsDirectSpaceState2D/3D.intersect_ray`.
- Shape cast/overlap: `intersect_shape`, `cast_motion`.
- Use collision layers/masks to limit query cost.

## Navigation

- Use `NavigationServer`/`NavigationAgent` for pathfinding.
- Bake/update nav meshes deliberately; avoid per-frame rebake.

## Partitioning

When many entities:
- Uniform grid/spatial hash for broad-phase proximity.
- Quadtree (2D)/octree (3D) for uneven density.
- Use built-in physics broad phase when sufficient.

## Performance

- Avoid O(n^2) all-pairs checks at scale.
- Cache query parameters objects when reused.
- Keep fixed/physics timestep stable.
