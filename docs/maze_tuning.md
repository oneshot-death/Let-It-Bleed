# Maze: values you can change

Everything here can be changed without touching the logic in `Levels/maze.gd`.

## Where to change them
- **For good (every day):** open `Levels/maze.tscn` and change the value in the Inspector.
- **For a certain in-game day:** set it from a script in the house scene, before the player presses E. There is no day system yet, so nothing does this today. The code column below assumes:

```gdscript
@onready var maze=$Kitchen/DiningSet/Maze #from the root House node
```

If you change a value on the `Kitchen/DiningSet/Maze` node inside the house scene, the house keeps its own copy and ignores later changes to that value in `maze.tscn`. Pick one place, preferably `maze.tscn`.

## Two sizes
The ball really rolls in `Physics`, an invisible copy of the maze that is 17 m wide. What the player sees is `TiltPivot/Board`, the same maze at scale 0.02 (34 cm). Values marked "in Physics" use the big size: 1 m there is 2 cm on the visible maze.

## Ball size

| Value | Now | Where | Notes |
|---|---|---|---|
| Size it looks | radius 0.3, height 0.6 | `TiltPivot/Board/BallMesh` > Mesh | Looks only. Keep height at twice the radius. Above the rolling size, its edges go slightly into the walls. Above 0.35 it is bigger than the goal hole |
| Size it rolls | radius 0.22 | `Physics/Ball/CollisionShape3D` > Shape | In Physics. The narrowest gaps on the way to the goal only fit 0.242, and a tighter fit is harder to steer. If you change it, set the Y of `Physics/StartPoint` to this radius + 0.025 |

## Difficulty and feel
Select the root `Maze` node.

| Value | Now | What it does | Code |
|---|---|---|---|
| `max_tilt` | 7 | How far the board tilts, in degrees. Higher makes the ball faster | `maze.max_tilt=9.0` |
| `tilt_speed` | 30 | Degrees per second the board turns. Lower feels heavier and slower to react | `maze.tilt_speed=20.0` |
| `ball_gravity` | 49 | In Physics. Higher makes the ball faster at the same tilt. Read once when the scene loads, so set it in the Inspector | Inspector only |
| `goal_radius` | 0.3 | In Physics. How close the ball's centre must get to the goal's centre to win | `maze.goal_radius=0.2` |
| Slowing down | 0.4 | How quickly the ball loses speed: `Physics/Ball` > Linear > Damp | `maze.ball.linear_damp=0.2` |

## View and distance

| Value | Now | What it does | Code |
|---|---|---|---|
| `view_margin` | 1.12 | Space around the board from above. 1 means it touches the screen edges | `maze.view_margin=1.3` |
| `interact_distance` | 3.0 | How close the player must be to press E, in real metres | `maze.interact_distance=2.0` |

## Time text
The text is `UI/glow_labels.tscn`, shared with darts. The running time is `TopLabel` and the best time is `BottomLabel`. To swap them, swap the two values in `update_ui()` in `Levels/maze.gd`. The best time resets when the house reloads.

## Moving or resizing the maze
- Move or rotate `Kitchen/DiningSet/Maze` in the house. Its origin is the bottom of the pedestal, so put it on the surface. The top of the screen while playing is the root's -Z.
- To resize, scale only the `Maze` root, evenly on all axes. The physics isn't affected.
- Keep the pedestal's height: without it, the tilted edge goes into the table.

## Don't change
- Anything else under `Physics`: it must match the visible maze.
- The collision layers: `Physics` uses only layer 3, so the player and the house never touch it.
