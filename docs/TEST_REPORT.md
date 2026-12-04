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
