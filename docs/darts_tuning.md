# Darts: values you can change

Everything here can be changed without touching the logic in `Levels/darts.gd`.

## Where to change them
- **For good (every day):** open `Levels/darts.tscn` and change the value in the Inspector.
- **For a certain in-game day:** set it from a script in the house scene, before the player presses E. There is no day system yet, so nothing does this today. The code column below assumes:

```gdscript
@onready var darts=$Hall/Darts #from the root House node
```

If you change a value on the `Hall/Darts` node inside the house scene, the house keeps its own copy and ignores later changes to that value in `darts.tscn`. Pick one place, preferably `darts.tscn`.

## Difficulty
Select the root `Darts` node.

| Value | Now | What it does | Code |
|---|---|---|---|
| `sway_speed` | 0.55 | Full left-right sways per second. Higher is harder | `darts.sway_speed=0.8` |
| `sway_amplitude` | 0.06 | How far the camera sways to each side. Higher is harder, 0 turns sway off | `darts.sway_amplitude=0.09` |
| `throw_offset` | (-0.0175, -0.012) | Hidden offset of every throw. X: negative is left, positive is right. Y: negative is down, positive is up. Changing it makes the player learn it again | `darts.throw_offset=Vector2(0.02,-0.01)` |
| `min_hold_time` | 0.15 | Seconds LMB must be held for a throw to count | `darts.min_hold_time=0.3` |

## Distance

| Value | Now | What it does | Code |
|---|---|---|---|
| `ThrowSpot` node: Transform > Position > Z | 0.5 | How far the player stands from the board. Used the next time E is pressed. Keep it above 0.3, or the player ends up in the wall | `darts.throw_spot.position.z=0.8` |
| `interact_distance` on `Darts` | 3.0 | How close the player must be to press E, in real metres | `darts.interact_distance=2.0` |

The house version is at scale 2, so `ThrowSpot`, `sway_amplitude` and `throw_offset` are doubled in the house: Z 0.5 is 1 m from the board. `interact_distance` is not doubled.

## Markers

| Value | Now | Where | Code |
|---|---|---|---|
| Markers kept | 6 | `max_darts` on `Darts` (at least 1) | `darts.max_darts=3` |
| Size | 0.018 | `Levels/dart_marker.tscn` > `MeshInstance3D` > Mesh > Size (keep X and Y equal). Above 0.018, close hits start to merge | Inspector only |
| Colour and glow, older hits | red-yellow | same mesh > Material > Shader Parameters | Inspector only |
| Colour and glow, latest hit | blue | `Levels/dart_marker_latest.tres` > Shader Parameters | `darts.latest_material.set_shader_parameter("edge_color",Color(0,1,0))` |

## Score text
The text is its own scene, `UI/glow_labels.tscn`, so the minigames can share one look. Changing it there changes every minigame that uses it. The glow code below also affects all of them, while the size and colour code only affects darts.

| Value | Now | Where | Code |
|---|---|---|---|
| Glow | 0.2 | `SubViewport/WorldEnvironment` > Environment > Glow > Intensity | `darts.score_ui.get_node("SubViewport/WorldEnvironment").environment.glow_intensity=0.1` |
| Total size | 36 | `TopLabel` > Theme Overrides > Font Sizes | `darts.score_ui.top_label.add_theme_font_size_override("font_size",30)` |
| Gained size | 44 | `BottomLabel` > Theme Overrides > Font Sizes | `darts.score_ui.bottom_label.add_theme_font_size_override("font_size",40)` |
| Colour | (2.6, 1.1, 0.25) | both labels > Theme Overrides > Colors. Values above 1 are what make it glow | `darts.score_ui.top_label.add_theme_color_override("font_color",Color(2.6,1.1,0.25))` |

## Moving or resizing the board
- Move `Hall/Darts` in the house. Its blue Z arrow must point away from the wall. Move `Hall/BulbChandelier09` with it, since that is its light.
- To resize, scale only the `Darts` root, evenly on all axes. Don't scale its children.
- The player's height doesn't change when E is pressed, so keep the board near eye level.

## Don't change
- The shapes under `ScoreZones`: they are matched to the board's picture.

## Example: harder on later days
The numbers are only an example, not a decided design.

```gdscript
func set_darts_day(day:int) -> void:
	darts.sway_speed=0.55+0.1*(day-1)
	darts.throw_spot.position.z=0.5+0.1*(day-1)
```
