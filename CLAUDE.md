# CLAUDE.md

Working rules for Claude on this project (a 3D school game built in Godot). These override Claude's defaults.

## 1. Don't assume. Ask.
- If a request is vague, ask clarifying questions before writing any code.
- If you're unsure how something should look, feel, or work, ask. Don't guess, and don't decide on your own what's "best".
- Don't fill gaps with your own design ideas without checking first.

## 2. The user approves every design before it ships
- Before you implement anything substantial, propose it first: lay out the options, the trade-offs, and your suggestion.
- This applies to gameplay/UX design **and** to code architecture (scene structure, scripts, data formats, signals, autoloads, etc.).
- The user is knowledgeable with Godot and GDScript. Include code snippets of what would be implemented, not just descriptions.
- Give multiple ways to implement something, each with its snippets and trade-offs. The user makes the final decision on which one to use.
- Only build the final version once the user has explicitly agreed to the design.
- After implementing, show what you did and ask for feedback. Don't treat a task as finished until the user signs off.

## 3. No generated assets
- The user does not want generative AI used for anything except code.
- Never generate, synthesize, or source assets of any kind: models, textures, sprites, icons, audio, music, fonts, dialogue/story writing, question content, etc.
- Shader code counts as code, so it is allowed once the user has approved the design. Generated images and textures are not.
- Text content (dialogue, story, quiz questions, UI copy) counts as an asset too.
- The user provides all assets. If a task needs an asset that hasn't been provided, stop and ask for it.
- Temporary placeholders (including placeholder text) are allowed only after asking the user first, and must be clearly marked as placeholders.

## 4. Git
- Work on a feature branch, not directly on `main`.
- Only commit or push when the user asks.

# Project reference

"Let It Bleed": Godot 4.5 (Forward Plus), GDScript.

- `Levels/`: scenes and their scripts, including the minigames
- `Player/`, `Enemy/`: characters
- `UI/`: shared UI scenes and shaders; `UI/MCQ/` holds the quiz styling and misprint effect
- `Dialogues/`: dialogue files and `questions.json`
- `Assets/`, `Textures/`, `Font/`, `Audio/`: assets provided by the user. `Assets/` also holds some gameplay: the playable house (`House/`), the PC interaction (`PC/`) and the cooking food (`Kitchen/`)
- `addons/`: third-party plugins; don't edit them
- `game_state.gd`: the `GameState` autoload, which keeps data between scene changes

## Game plan (tentative, subject to change)
The game runs for 4-5 in-game days (not decided yet). Every day follows the same order:

1. **Stress minigame** (in the classroom)
2. **Test** (the MCQ quiz, right after the stress minigame)
3. **Cooking minigame** (in the house, after the classroom)
4. **Typing game** (a journal that shows the player the main character's state of mind)
5. **Minigame of the day** (one per day, a different one each day)
6. **Going to bed** (not a minigame; ends the day)

What changes each day:
- Stress minigame: gets harder
- Test: different questions
- Cooking: different food
- Typing game: different text
- Minigame of the day: a different one. The user has ideas and will share them later.
- Music: plays during minigames and matches that day's minigame. Some areas may also have constant ambient sound every day. Details to be decided with the user.

Not built yet: the minigame of the day, going to bed, any day system, music, ambience outside the house (the house has a looping `HomeAmbience` player), and the links between school, house and cooking.

This plan is direction, not approval to build. Check anything undecided with the user.

## Visual direction
- Lighting is harsh throughout the game: the separation between lights and their surroundings must look harsh. This applies to every scene, not just the house.
- The exact look (light shape, glow, shadow settings) is still being explored by the user. Ask before choosing values.

## Architecture (as built; checked 2026-12-24)
This describes what the code does today, not the plan above. If it disagrees with the code, trust the code and update this section.

### How scenes connect
The only scene changes in code are house -> PC -> house, plus Restart and the cooking reset, which reload the current scene.

- **House** (`Assets/House/house_small_inherited.tscn`): the playable 3D house. Despite the file name it no longer inherits the FBX. The root `House` holds `World` (environment, sun, `HomeAmbience`), `HouseModel` (the FBX, with editable children for the edited walls mesh and ceiling material), `Player`, `Kitchen` and `Bedroom` (`PC`, `Decor`, `Lighting`). Keep `Kitchen` and `Bedroom` at the origin with no rotation or scale, because the PC range check and saved player position use world positions.
  - The house's collisions are generated by the FBX import settings (`House_Small.fbx.import`, trimesh), not added in the scene.
  - Bedroom tube lights are instances of `Assets/BedRoom/tube_light.tscn`.
  - `Bedroom/Wardrobe` is `Assets/BedRoom/closed_wardrobe.tscn` (box collision). Its mesh, `closed_wardrobe_mesh.res`, is the closed half of `modern_wooden_wardrobe.glb`, which has an open and a closed wardrobe merged together.
  - `Kitchen/DiningSet` holds the Victorian table, the maze and the 8 chairs, centred under the chandelier. Move or turn it to move them all together. Its origin is on the floor. Chairs are instances of `Assets/Kitchen/dining_chair.tscn`, which has a box collision.
  - `Kitchen/StoveInteraction` is an `Area3D` with no script or signals yet.
- **PC / typing game** (`Levels/pc_level.tscn`): opened with `interaction` (E) when the player is within `textrange` of the PC (`Assets/PC/pc_interaction.gd`). Each key release reveals one more character of a hardcoded placeholder string. `exit` (Esc) goes back to the house.
- **Classroom** (`Levels/classroom.tscn`): the stress minigame, lecture and test. Nothing in code leads to it or out of it.
- **Cooking** (`Levels/cooking_minigame.tscn`): 2D. Nothing in code leads to it or out of it.
- `Levels/house.tscn` holds only the house model, with no player or camera. It is not the playable house.
- `Levels/sandbox.tscn` and `Levels/kitchen_interactible.tscn` are not used by any other scene.

### State between scenes
- `pc_interaction.gd` saves `player_position`, `player_rotation` and `saved_position` to `GameState` before opening the PC.
- `player.gd` restores only the position, not the rotation. `saved_position` is never reset to false, so any scene with a Player loaded after that uses the saved position.
- `GameState.previous_scene` is not used yet.

### Player (`Player/player.gd`)
- Found through the `player` group. It has two modes, switched by `classroom_loaded`:
  - `false`: mouse look and walking.
  - `true` (set by `classroom.gd`): `move_left`/`move_right` only turn the player; no walking or mouse look.
- `rotation_speed_degrees` is misnamed: it is passed to `rotate_y()` as radians per second.
- `movement_locked` (set by `darts.gd`) stops walking but not looking.
- It looks for `../GameOverScreen`. The house and sandbox don't have one, so they print a "Node not found" error on load. It does no harm there, because only the Enemy can trigger a game over.

### Classroom
`Player`, `Enemy`, `GameOverScreen`, `Stress` and `InternalDialog` must stay siblings, because scripts find each other with `../` paths.

- **Professor** (`Enemy/enemy.gd`): turns 180 degrees, waits 2 s, then turns back. After every second turn it sets `player.game_over_maybe = true`, which means it is watching. The flag clears when it starts turning again.
- **Game over**: checked in `player.gd`. While watched, the player must face the front (Y rotation between -180 and -165, or 176 and 180). Otherwise the tree is paused and `GameOverScreen` is shown, with Restart and Quit.
- **Stress** (`UI/stress.gd`): the bar rises all the time, except when the player looks at Y rotation -135 to -118, where it falls. `player.gd` signals this with `relief` / `no_relief`. That angle is outside the safe range, so relieving stress risks being caught. Nothing happens yet when the bar is full.
- **Lecture** (`Levels/internal_dialog.gd`): types out the `professor` lines from `Dialogues/dialogue.json`, then starts `WaitForTest` (0.5 s), which calls `Test.appear()`.
- `Test` and `WaitForTest` are added under `InternalDialog` in `classroom.tscn`, not in `internal_dialog.tscn`, so that scene doesn't work when run alone.
- **During the test**, the professor, game over check and stress bar all keep running. The mouse is still captured, so the player has to press Esc before they can click. Submitting doesn't close the test or lead anywhere.

### Cooking
- The logic is in `Assets/Kitchen/draggable_food.gd`, on the `Food` node. `cooking_minigame.gd` is mostly commented out.
- Flow: drag the food onto the pan and release, and it snaps into place and cooks. When the animation ends, it can be dragged to the plate. Dropping it anywhere else reloads the scene.
- The plate counts as a safe spot because its area is in the `stay` group. Nothing happens yet after plating.
- `cooking_minigame.tscn` has two signal connections to methods that don't exist in `draggable_food.gd`: `_on_entered_plate` and `_on_egg_cooking_animation_finished`.

### Dialogue
- The game reads dialogue from `Dialogues/dialogue.json`. The `dialogue_manager` addon is not enabled, and `professor_lines.dialogue` is not used by any scene or script.

### Darts (`Levels/darts.tscn`, `Levels/darts.gd`)
- Every value the user can tune, and how, is in `docs/darts_tuning.md`. Update it when one is added or its default changes.
- Placed in the house as `Hall/Darts`, at scale 2. Scale the root evenly and nothing else: throw distance, sway, hidden offset, score zones and darts all scale with it. The board faces the root's +Z.
- Flow: look at the board within `interact_distance` and press `interaction` (E). The player moves to `ThrowSpot` (X/Z only) and keeps their view. Holding `Select` (LMB) sways the camera, releasing it throws, and `exit` (Esc) ends the game. It is endless, and the score resets each time it starts.
- `player.movement_locked` stops walking and the Esc mouse release, but mouse look keeps working. Sway only changes `Camera3D.position.x`, so aiming can't cancel it.
- `throw_offset` is fixed and hidden on purpose: the player learns it by playing. Don't randomise it, and don't add a reticle.
- Scoring: `RayCast3D` hits one of 62 `Area3D`s under `ScoreZones` (`Levels/score_zone.gd`) and reads its `points`. The zones are on collision layer 2 and match the board's texture. Their shapes are full wedges and discs stacked in thin layers, with the bullseye in front, so the front one wins. Don't cut them into rings: Godot splits concave shapes and leaves gaps that score +0.
- Hits are shown by `Levels/dart_marker.tscn` (a quad using `Shaders/dart_marker.gdshader`), set as `dart_scene`. The most recent one is blue (`Levels/dart_marker_latest.tres`, set as `latest_material`). `Assets/Darts/dart.glb` is not used at the moment.
- `ScoreUI` is an instance of `UI/glow_labels.tscn`, the shared minigame UI (`show_text(top,bottom)`). Style it there, not per minigame. The labels glow because they are drawn in their own `SubViewport` with a Canvas-background environment. The house's environment doesn't make 2D text glow.

### Maze (`Levels/maze.tscn`, `Levels/maze.gd`)
- Every value the user can tune, and how, is in `docs/maze_tuning.md`. Update it when one is added or its default changes.
- Placed in the house as `Kitchen/DiningSet/Maze`, on the Victorian table. This is temporary: the user will choose the final place once the house is furnished. Lighting for it is also still to be decided.
- Flow: look at it within `interact_distance` and press `interaction` (E). The view switches to `MazeCamera`, the movement actions tilt the board, `restart` (R) starts over and `exit` (Esc) leaves. The timer starts with the first movement. The best time is lost when the house reloads, which the user is fine with.
- The tilt is faked: the ball rolls in `Physics` on a flat, invisible copy and gets a sideways force. Only `TiltPivot` tilts, and `BallMesh` copies the ball's transform.
- `Physics` is 17 m wide, `top_level`, and alone on collision layer 3. Don't shrink it to the visible size: Godot lets bodies overlap by about 1 cm, so a 7 mm ball gets pushed through walls.
- `BallMesh` is drawn bigger (0.3) than the ball that rolls (0.22) because the gaps only fit 0.242.
- While playing, the player's physics and input processing are turned off, so `movement_locked` isn't used.
- `Assets/Maze/maze_hard.glb` was exported from the hard maze in the user's own Unity project. There is no corner assist, on the user's request.

## MCQ minigame (`Levels/test.tscn`, `Levels/test.gd`)
- Questions load from `Dialogues/questions.json`, 3 per page. `correct_index` is 0-based.
- `selected_answers` has one slot per question, in file order. `-1` means unanswered.
- Submit appears only once every question is answered. The score is stored in `score`/`total` and printed; there is no on-screen marks display yet, and it still needs designing with the user.
- Option list styling lives in `UI/MCQ/mcq_theme.tres`, assigned to `Paper`. Change it there, not with per-list overrides.
- `UI/MCQ/misprint_splatter.gd` and `misprint.gdshader` draw the ink misprint above the questions. `test.gd` calls `show_page()` on page change. Each page keeps its pattern until the scene is reloaded.
- `coverage`, `visibility` and `blob_scale` are set on the `Splatter` node in the Inspector. `coverage` is approximate. The effect only runs in the game, not in the editor.

## Godot gotchas
- Reset a `RichTextLabel` with `text = ""`, not `clear()`. `clear()` leaves the `text` property unchanged, so assigning the same string again shows nothing.
- Controls drawn over the options (like `Splatter`) need Mouse Filter set to Ignore, or they block clicks.
- The user often has the Godot editor open. After editing a scene on disk, remind them to reload it, or their next save may overwrite the change.
