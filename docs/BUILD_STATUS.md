# Build status

**Mission 01 gate: READY.** The starter passed the existing headless suite and a real local Web release playthrough. Evidence and commands are in [test report](TEST_REPORT.md). Code, scenes, tests and export settings remain at upstream revision 512b06bbf182f441c33e6e42064f680725a8b482.

- Branch main tracks upstream/main. The origin is shrguhaneogi-pixel/echo-spring. Mission work is local.
- The missing Godot 4.7.2 single-threaded release template was installed from the official archive. The final Web build is in ignored build/web. Keep an empty build/.gdignore locally to prevent Godot from importing generated export images on subsequent builds.
- The owner cutoff is December 4, 2026, 11:59 PM IST. The official page gives December 4 at 11:59 PM EST, which is December 5 at 10:29 AM IST. The jam page has a mismatched weekday. The posted date and timestamp agree when converted. [Official Harvest rules](https://itch.io/jam/harvest)
- Before eventual distribution, include applicable notices and verify the actual itch.io embed. See [asset credits](ASSET_CREDITS.md). There is no open blocker for the local starter baseline.

**Mission 02 gate: READY.** The original prototype is now the default entry point. A failed attempt creates a spring on eligible ground. Echoes persist through death, cap at three with oldest-first eviction, and clear on R. Verified 14 original assertions, 23 new checks, and the complete failure-to-victory route in the local Web release. See [test report](TEST_REPORT.md).

Autonomous implementation is authorized under the owner-reported organizer clarification recorded in [AGENTS.md](../AGENTS.md) and [AI usage](AI_USAGE.md). Production levels, final assets and hosted verification are outside this checkpoint. Next mission can define progression around the proven echo loop.

The working copy of the upstream regression scene had pre-existing Godot editor serialization changes. They were left outside the Mission 02 checkpoint.

**Mission 03 gate: READY.** The campaign opens at First Fall, continues to The Right Place and Echo Chamber, and ends with a completion screen. All three rooms were completed in the same local Web session. The starter, echo and campaign suites passed 14/14, 23/23 and 24/24. See [routes and evidence](TEST_REPORT.md#mission-03-campaign-verification). The pre-existing upstream scene serialization remains outside the checkpoint. Mission 04 can start licensed visual asset integration and verify readability. The hosted embed remains unverified.

**Mission 04 gate: READY.** The three rooms share the Kenney industrial visual family, an animated player, labeled echo strips, fitted echo pistons and exit doors. The playthrough and compact HUD were verified in the local Web release. The platform geometry, collider sizes and movement measurements are unchanged. The hosted embed remains unverified. See [asset credits](ASSET_CREDITS.md) and [test evidence](TEST_REPORT.md#mission-04-visual-verification). Audio and title menus remain outside this checkpoint.

**Mission 05 gate: PARTIAL pending a listening check.** Licensed music and nine cues, title and onboarding, pause, session settings, and completion are implemented. The complete browser campaign and Play Again were observed. Godot playback state and bus controls passed, but audible browser playback and subjective balance could not be monitored in this session. Open the local release, start a campaign, fall and bounce once, then toggle Mute all in pause Settings. Hosted verification and distribution packaging remain release QA tasks. See [test evidence](TEST_REPORT.md#mission-05-experience-verification).

Mission 06 freezes features and excludes test scripts from the Web release. The local artifact and exact verification status are recorded in the ignored build/release/RELEASE_REPORT.md. Audible playback and the hosted itch.io embed require separate verification.
