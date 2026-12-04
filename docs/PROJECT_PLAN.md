# Project plan

EchoSpring is an original puzzle-platformer for itch.io HTML5. Failed attempts leave temporary spring platforms that make later routes possible. Keep the owner's December 4, 2026, 11:59 PM IST development cutoff. The jam's posted submission deadline is later. See [build status](BUILD_STATUS.md).

## Starter architecture

- project.godot lines 4–39 set the main scene, 1152 × 648 canvas-items viewport and Compatibility on desktop and mobile. Four physical-key actions use a 0.5 deadzone: Left/A, Right/D, Space/W/Up and R.
- scenes/main.tscn lines 18–99 contain the background, three rectangular StaticBody2D platforms, the Goal Area2D, one Player instance and a CanvasLayer with hint and victory labels. The player starts at (60, 540). scenes/player.tscn lines 3–19 define the CharacterBody2D, a 32 × 48 rectangle collider and a ColorRect.
- The two scenes serialize no collision overrides. The player, static platforms and goal use default numeric layer and mask 1. The goal monitors body entry and game.gd filters for the player. No named layers are configured.
- scripts/player.gd lines 5–30 expose speed 300, jump velocity −600, gravity 1600, fall cap 1200 and 0.1-second coyote and buffer windows. Lines 33–61 handle gravity, buffered jumping, input-axis movement and move_and_slide in physics. Lines 65–70 reset position, velocity, jump timers and input.
- scripts/game.gd lines 19–45 capture spawn, connect the goal, handle fall below Y=800 and R through the same in-place restart, and show victory while disabling input on goal contact. The starter is a single level. The sibling .gd.uid files store resource IDs. tests/platformer_test.gd is a standalone SceneTree runner.

## Owner implementation after the gate

| Component | Minimal implementation proposal | Verification |
| --- | --- | --- |
| Fixed spring | Author a reusable Godot scene with a rectangular StaticBody2D and a top surface. Use downward floor-contact detection after move_and_slide and a small player-side launch hook for upward velocity. Reuse it for echoes. | Land from above and clear a gap beyond normal jump reach. Verify side and underside contact do not launch, and one contact gives one launch. |
| Safe placement | Track the latest valid stable landing or level-authored placement anchor on permanent ground, separately from the respawn point. Inset against ledges and check spring footprint for world geometry, spawn clearance and duplicates. Invalidate after use and sample again after respawn. | Die after walking off a ledge. Verify placement stays usable. Verify early death, blocked placement and standing on an echo cannot produce invalid or stacked echoes. |
| Death and respawn | Split the level controller's fall path from full restart. On each death, capture the valid anchor once, place an echo in a level-owned container outside the physics callback if necessary, then reuse reset_to at the authored spawn. Keep existing echoes. | Fall twice at distinct anchors. Verify exactly one new echo per valid death and earlier echoes still launch. |
| Lifetime and cap | Give echoes a per-echo timer and keep three active instances per level. Expiry or a fourth valid echo removes the oldest eligible instance from the active queue and disables its collision safely before freeing. Use a tunable lifetime long enough for a retry. | Check timed expiry, FIFO eviction, no invisible collider and a maximum of three usable echoes. |
| Full reset | Keep R as the explicit full level reset. Clear all echoes, pending placements and safe-position state, then restore the spawn and victory UI. | Press R after multiple deaths and after victory. Verify a clean level and working input. |
| Progression | Build original levels in the editor with authored spawn, goal and spring placements. Use the existing goal event to advance through a short explicit scene order and preserve final completion UI. Keep each level's echoes local to its scene. | Verify each goal advances once, no echoes carry between levels, and the final goal ends the game. |

Prototype the fixed spring and one owner-authored gap first. Add death echoes and reset semantics after the spring is playable. Run the starter regressions, then repeat the Web release playthrough after each mechanic milestone.
