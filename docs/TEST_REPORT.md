# Mission 01 test report

Tested 2026-12-04 IST on Windows at 512b06bbf182f441c33e6e42064f680725a8b482. The console binary resolved to C:/Users/Dell/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe.

## Commands and observed results

Run from the repository root. In the table, $g is (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source. Invoke it in PowerShell with & $g.

| Check | Arguments or command | Observed evidence |
| --- | --- | --- |
| Git | git status --short --branch, git rev-parse HEAD, git remote -v, git ls-files, git log -5 --oneline | Initially clean on main tracking upstream/main. Three inherited commits, 13 tracked files. |
| Version | --version | 4.7.2.stable.official.ed1daf0bf |
| Import | --headless --path . --import | Filesystem scan and editor layout DONE, exit 0 on retry with normal profile access. Initial restricted run reported inability to open user://. |
| Parse | --headless --path . --check-only -s FILE | scripts/player.gd, scripts/game.gd and tests/platformer_test.gd each exited 0. |
| Scene and default startup | --headless --path . --quit-after 10 [SCENE] | res://scenes/player.tscn, res://scenes/main.tscn and default startup each exited 0. |
| Baseline suite | --headless --path . -s tests/platformer_test.gd | Exit 0. 14 OK, 0 failures. |
| Windows graphical runtime | --path . --log-file .godot/mission-native.log --quit-after 120 | Exit 0. OpenGL API 3.3.0, Compatibility, Intel UHD Graphics 620. Manual native-window controls and visual review were UNVERIFIED. For that check run F5, then use the playthrough below. |

The restricted parse, scene and suite commands emitted a user:// log-write error. They produced no script, scene or test failures. The suite rerun with --log-file .godot/mission-suite.log again exited 0 and emitted no log-write error. Key output from the suite:

```text
  OK   ноги на уровне верха платформы (y=556.0)
  OK   прыжок поднял игрока на 118 px
ИТОГ: OK (провалов: 0)
TEST_EXIT=0
```

The suite covered landing, floor height and resting velocity, jump rise and landing, movement, fall threshold and respawn, goal flag and label, R after victory and coyote time. It injects inputs and teleports to test fall and goal logic. Browser QA exercised the physical route separately.

## Web export

export_presets.cfg lines 3–32 select Web, build/web/index.html, standard templates, threads and native extension support off, a default HTML shell and canvas focus on start. The Compatibility renderer is configured in project.godot. There are no tracked add-ons, native binaries or GDExtensions. The browser needs WebAssembly and WebGL 2. [Godot Web documentation](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

- Release attempt initially exited 1 with `Prepare Templates: Could not open template for export: "".` It produced only index.pck. A diagnostic debug build succeeded with the installed debug template.
- Installed web_nothreads_release.zip (10,245,903 bytes) in %APPDATA%/Godot/export_templates/4.7.2.stable. Fetched just its entry via curl byte ranges from the official TPZ and validated the entry's ZIP CRC during extraction. [Godot 4.7.2 archive](https://godotengine.org/download/archive/4.7.2-stable/)
- An intermediate release picked up debug PNG resources. Added ignored build/.gdignore, removed the generated release files and ran `--headless --path . --export-release Web build/web/index.html` again. Final exit 0, with no build/ resources in the pack log. The existing preset packs the test script under all_resources.
- Final nine files include index.html (5,447 bytes), index.js (279,815), index.wasm (39,514,754), index.pck (14,588), two audio worklet JS files and three PNGs. The local server returned HTTP 200 for HTML, JS, WASM and PCK, with application/wasm for index.wasm.

## Browser playthrough

Served with `python -m http.server 8765 --bind 127.0.0.1 --directory build`. Opened http://127.0.0.1:8765/web/index.html in the Codex in-app browser and inspected the rendered canvas following keyboard input.

| Case | Observed |
| --- | --- |
| Startup | Scene rendered with the player at spawn, three platforms and the yellow parcel. |
| Movement | D moved the player right across the first platform. |
| Falling | The player went off the platform and returned to spawn automatically. |
| Jump | Space lifted the player. A running jump landed on platform two. |
| Victory | The second running jump reached the parcel. The victory label appeared. |
| Restart | R returned the player to spawn and removed the victory label. |

To repeat, start the server above and open the local URL. Click the canvas if needed. Walk off the first ledge to check respawn. Walk near its right edge, jump right to platform two, then jump right to platform three and touch the parcel. Press R and confirm the label clears. The hosted itch.io embed was UNVERIFIED because this mission did not publish.

## M02-A interim review

Reviewed the working tree at documentation checkpoint 5e23532 using Godot 4.7.2. The original suite ran unchanged with `--headless --path . --log-file .godot/m02-a-suite.log -s tests/platformer_test.gd`. **PASS** 14/14, exit 0, normal jump rise 118 px.

- **PASS** on static geometry review. The scene has a StaticBody2D root, a centered 40 × 12 rectangle and matching ColorRect with Mouse Filter set to Ignore.
- **FAIL** on spring script load. Starting `res://scenes/spring.tscn` headlessly with `--quit-after 10` printed `Unexpected identifier "float" in class body` at scripts/spring.gd line 3 and failed to load the script, despite Godot returning exit 0.
- **FAIL** on spring root setup. The spring group is on the ColorRect rather than the body returned by collisions. The body's mask is still the default 1, with 0 specified by the prototype plan.
- **UNVERIFIED** for prototype instancing, queue order, reset, descending and invalid contacts, buffered jump priority, repeat landings and spring rise. No prototype copy or player hook is present in the reviewed files. No graphical or Web verification was performed for M02-A.
- Project settings review found the explicit 1152 × 648 viewport removed and input actions reformatted without a visible binding change. Restore the explicit dimensions before the browser gate.

### M02-A corrective pass

**PASS** on the owner-corrected script with `--headless --path . --check-only -s scripts/spring.gd` and spring scene startup with `--headless --path . --quit-after 10 res://scenes/spring.tscn`. Both exited 0 without engine errors. The group is now on the StaticBody2D root and layer 1 is correct. Mask 0 remains pending because the root still inherits mask 1. Restored 1152 × 648 with canvas_items stretch and Compatibility. The unchanged suite again passed 14/14, exit 0, normal jump rise 118 px. Prototype startup and spring gameplay remain **UNVERIFIED** pending the prototype instance and player hook.

## Mission 02 final verification

Godot 4.7.2 stable, Compatibility. Verified the owner's spring scene settings, including the now-saved mask 0, and the fixed instance at (230, 573) during M02-A. The final prototype removes that instance, starts the player at (100, 540), and separates the starting and destination tops by 195 px.

- Original `--headless --path . -s tests/platformer_test.gd`: **14/14**, normal jump rise **118 px**. The original assertions were unchanged.
- New `--headless --path . -s tests/echo_test.gd`: **23/23**, spring rise **296.1 px** measured from contact to apex. It covers side and underside rejection, descending and repeated launches, buffering, disabled controls, reset, invalid and duplicate placement, persistence, three-echo FIFO, and victory after an ordinary jump fails.
- Clean `--headless --path . --export-release Web build/web/index.html` completed with exit 0. Python's loopback HTTP server on port 8765 served the release. The WASM request returned HTTP 200 and application/wasm.
- In the local in-app browser, observed the empty starting room, attempted the ordinary jump, saw the player respawn and a spring appear at the strip, jumped onto that echo, steered to the exit, and saw “Exit reached!”. Pressing R cleared the echo and victory label and returned the player to spawn. The hosted itch.io embed was **UNVERIFIED**.

## Mission 03 campaign verification

Godot 4.7.2 stable. Ran `--headless --path . -s tests/platformer_test.gd`, `tests/echo_test.gd` and `tests/campaign_test.gd` as separate runs. Results **14/14**, **23/23** and **24/24** with no engine errors. Jump measurements remained **118 px** and **296.1 px**. Campaign tests covered all three input-driven routes, room disposal, counters, repeated Enter, reset, and same-X echoes on different supports with duplicate and unsupported placements rejected.

Rebuilt the single-threaded Web preset into an empty build/web directory with build/.gdignore present. Godot's pack log had no build/ resources. The Python loopback server served the nine output files on port 8765 and WASM returned HTTP 200 with application/wasm.

| Room | Observed local browser solution |
| --- | --- |
| First Fall | Tried the 195 px rise with a normal jump and fell. The echo remained at the marked edge after respawn. Landed on it and reached the exit. Enter loaded room 02 with zero room echoes and deaths. |
| The Right Place | Normal jump reached the middle island, but an ordinary attempt at the 210 px exit rise failed. Placed the useful echo on the island and used it to reach the goal. The final Web run also demonstrated recovering to the island via a lower echo. R in a separate attempt cleared the room while keeping the campaign total. Enter loaded room 03 with zero room echoes and deaths. |
| Echo Chamber | Failed off the lower strip, used its echo to reach the middle ledge, then failed off that ledge to create the second echo. On the next attempt, used both echoes in sequence to reach the final goal. Saw “Campaign complete” with 13 cumulative deaths in that browser session. R cleared the two echoes and local death count, leaving the total at 13. |

The mandatory rises exceed the measured ordinary jump. In Echo Chamber the two 190 px climbs total 380 px, also exceeding one spring bounce. The optional fourth room and hosted itch.io embed are outside this verification.

## Mission 04 visual verification

- Godot 4.7.2 stable imported all 11 selected PNG files. The import and release logs reported no missing textures, warnings or errors. The three level scenes, physics settings and test sources were unchanged. Scene diffs confirm player and spring collision rectangles remain 32 × 48 and 40 × 12.
- Original, echo and campaign suites passed 14/14, 23/23 and 24/24. Normal and spring jump rises remained 118 px and 296.1 px.
- Exported a clean single-threaded Web release with build/.gdignore in place. No generated build resources appeared in the pack. The server returned HTTP 200 and application/wasm. The PCK was 64,068 bytes and the WASM 39,514,754 bytes.
- Completed all three rooms in the local browser with four total deaths. Observed both Enter transitions, filled echo meters, the two-echo final climb and the campaign completion card. At 800 × 450, the controls and result text fit, and R visibly cleared local echoes and deaths while preserving the total. Browser warning/error log was empty through completion, with no observed interruption during transitions or bounce feedback. Frame-rate and broader device performance were not benchmarked.
- Captured five 1152 × 648 native Godot frames in ignored build/m04-evidence: 01-first-fall.jpg, 02-active-echo-bounce.jpg, 03-the-right-place.jpg, 04-echo-chamber.jpg and 05-campaign-complete.jpg. An initial capture run missed the synthetic reset action. The capture rerun delivered a physical R key event and passed all 24 campaign checks, including reset. The hosted itch.io embed remains **UNVERIFIED**.

## Mission 05 experience verification

- Godot 4.7.2 imported the music and nine effects and started at the title. The original 14 starter, 23 echo, and 24 campaign assertions passed. Normal/spring rise remained 118/296.1 px. The campaign fixture loads its scene directly now that the title is the project entry point. Its existing R assertion uses a physical key event because the previous synthetic pulse could miss the room's process frame.
- The focused experience suite passed 16/16. It covers startup with no music, Start and looping player state, help and credits, bus gain/zero/mute, reduced motion, defaults, pause and blocked movement, restart semantics, completion, Play Again, and Return to Title. Logs were checked for engine warnings and errors.
- Verified the local Web flow with keyboard and mouse: title, help, sliders and toggles, Start, Escape pause and resume, echo creation and spring use, both Enter transitions, completion after four deaths, Play Again with zero state and Return to Title. At 800 × 450, gameplay, pause Settings and the completion interface fit. Browser warning/error log was empty through completion.
- Verified OGG decoding and measured duration, peak and RMS during selection. Project Utopia decodes to 18.32 seconds. Start enabled the playback player in Godot tests, and mute/zero set the corresponding buses to silence. The audio-input channel was unavailable, so browser audibility and subjective mix balance are **UNVERIFIED**. The shortest owner check is Start, fall and bounce once, then toggle Mute all from pause Settings.
- The fresh single-threaded release is in ignored build/m05-release. It contains nine files, with a 441,016-byte PCK and 39,514,754-byte WASM. WASM returned HTTP 200, and the pack log contained no generated build resources. Replayed the final export through completion and confirmed R replays only the final room. Native Godot menu captures are in ignored build/m05-evidence. The hosted itch.io embed remains **UNVERIFIED**.

## Mission 06 release candidate

Release candidate built 2026-12-05 from clean source archive at `0b61136347af53d48cdebdf3a01f0718af01f3dc` with Godot 4.7.2 stable. The one pre-existing working-copy diff in `scenes/main.tscn` was not included. `build/release/package-qa.py` imported clean source (first restricted-profile import crashed after import completion; retry passed), ran all suites, exported Web release, checked pack exclusions, assembled notices, created the root-entry ZIP, checked CRC and extracted every file byte-for-byte.

| Check | Result |
| --- | --- |
| Starter assertions | PASS 14/14; measured normal jump 118 px |
| Echo assertions | PASS 23/23; normal/spring rise 118/296.1 px |
| Campaign assertions | PASS 24/24, including intended solutions and completion |
| Experience assertions | PASS 16/16 |
| Rapid input diagnostic | PASS 6/6 (temporary diagnostic only) |
| Export resource exclusions | PASS; pack log has no `res://tests/` or `res://build/` resources |
| Package integrity | PASS; ZIP CRC, root entry point, required runtime files and notices; extracted files byte-match export |
| Extracted-package browser campaign | UNVERIFIED; the local server was unreachable from the browser session; do not count the Firefox engine loading screen as gameplay |
| Audible playback/mix | UNVERIFIED; playback state and mute behavior are automated checks, not listening evidence |
| Hosted itch.io, broad performance, cold-start timing | UNVERIFIED |

The package contains 20 files totaling 40,380,138 uncompressed bytes. `EchoSpring-v1.0.0-web.zip` is 10,564,110 bytes; PCK 420,624 bytes; WASM 39,514,754 bytes. SHA-256: `d1b17b4e32b4a39a16d6d03197e85f90727bcfa7571727f304421cf1303a308d`. SHA file is `build/release/SHA256SUMS.txt`. Godot MIT and copyright notices, project MIT license and third-party attribution/license notices are included in the ZIP. The exact generated report and package are ignored under `build/release/`.

The local server process could not be reached at `127.0.0.1:8765` from either the browser session or a separate request process, so packaged gameplay, console output, cold-load time and frame rate remain unverified. Mission 05 browser gameplay was previously observed on its separate build, but does not substitute for testing this exact ZIP.
