# Project plan

EchoSpring is an original puzzle-platformer for itch.io HTML5. Failed attempts leave spring platforms that make later routes possible. Keep the owner's December 4, 2026, 11:59 PM IST development cutoff. The jam's posted submission deadline is later. See [build status](BUILD_STATUS.md).

## Starter architecture

- project.godot lines 4–39 set the main scene, 1152 × 648 canvas-items viewport and Compatibility on desktop and mobile. Four physical-key actions use a 0.5 deadzone: Left/A, Right/D, Space/W/Up and R.
- scenes/main.tscn lines 18–99 contain the background, three rectangular StaticBody2D platforms, the Goal Area2D, one Player instance and a CanvasLayer with hint and victory labels. The player starts at (60, 540). scenes/player.tscn lines 3–19 define the CharacterBody2D, a 32 × 48 rectangle collider and a ColorRect.
- The two scenes serialize no collision overrides. The player, static platforms and goal use default numeric layer and mask 1. The goal monitors body entry and game.gd filters for the player. No named layers are configured.
- scripts/player.gd lines 5–30 expose speed 300, jump velocity −600, gravity 1600, fall cap 1200 and 0.1-second coyote and buffer windows. Lines 33–61 handle gravity, buffered jumping, input-axis movement and move_and_slide in physics. Lines 65–70 reset position, velocity, jump timers and input.
- scripts/game.gd lines 19–45 capture spawn, connect the goal, handle fall below Y=800 and R through the same in-place restart, and show victory while disabling input on goal contact. The starter is a single level. The sibling .gd.uid files store resource IDs. tests/platformer_test.gd is a standalone SceneTree runner.

## Prototype design and progression

| Component | Minimal implementation proposal | Verification |
| --- | --- | --- |
| Fixed spring | Author a reusable Godot scene with a rectangular StaticBody2D and a top surface. Use downward floor-contact detection after move_and_slide and a small player-side launch hook for upward velocity. Reuse it for echoes. | Land from above and clear a gap beyond normal jump reach. Verify side and underside contact do not launch, and one contact gives one launch. |
| Safe placement | Track the latest valid stable landing or level-authored placement anchor on permanent ground, separately from the respawn point. Inset against ledges and check spring footprint for world geometry, spawn clearance and duplicates. Invalidate after use and sample again after respawn. | Die after walking off a ledge. Verify placement stays usable. Verify early death, blocked placement and standing on an echo cannot produce invalid or stacked echoes. |
| Death and respawn | Split the level controller's fall path from full restart. On each death, capture the valid anchor once, place an echo in a level-owned container outside the physics callback if necessary, then reuse reset_to at the authored spawn. Keep existing echoes. | Fall twice at distinct anchors. Verify exactly one new echo per valid death and earlier echoes still launch. |
| Lifetime and cap | Keep echoes for the room attempt, up to three active instances. A fourth valid echo detaches the oldest collider before the new echo is attached. | Check FIFO eviction, no invisible collider and a maximum of three usable echoes. |
| Full reset | Keep R as the explicit full level reset. Clear all echoes, pending placements and safe-position state, then restore the spawn and victory UI. | Press R after multiple deaths and after victory. Verify a clean level and working input. |
| Progression | The campaign owns the explicit order, HUD, and total deaths. Enter advances only after the goal completes a room. Each level owns its echoes, candidate and local death count. R clears room state and retains cumulative deaths. | Verify one transition, no state leak, correct R behavior, and final completion. |

Mission 03 adds First Fall (one mandatory spring), The Right Place (choose the island's elevated support), and Echo Chamber (establish and reuse lower and upper echoes). Permanent supports in the newer rooms use the echo_ground group and their PlacementStrip node defines the eligible horizontal range. The saved candidate retains the collider it was sampled on. Run the starter, echo and campaign suites when changing these routes.
