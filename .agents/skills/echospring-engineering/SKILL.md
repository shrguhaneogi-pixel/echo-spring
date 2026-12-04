---
name: echospring-engineering
description: Specialized Godot 4.7.2 engineering skill for EchoSpring. Use when modifying GDScript, scenes, physics, player movement, echo placement, campaign progression, menus, audio, tests or Web exports.
---

# EchoSpring Engineering

## Mandatory Project Knowledge

Read and respect these project documents before making changes:

- [AGENTS.md](../../../AGENTS.md)
- [PROJECT_PLAN.md](../../../docs/PROJECT_PLAN.md)
- [BUILD_STATUS.md](../../../docs/BUILD_STATUS.md)
- [TEST_REPORT.md](../../../docs/TEST_REPORT.md)
- [AI_USAGE.md](../../../docs/AI_USAGE.md)
- [ASSET_CREDITS.md](../../../docs/ASSET_CREDITS.md)

## Engineering Requirements

1. Target **Godot 4.7.2**.
2. Use **GDScript** and **Compatibility** rendering.
3. Preserve the **1152 × 648** viewport.
4. Preserve the verified echo mechanic and campaign progression.
5. Preserve existing automated regression tests.
6. Verify scripts using Godot's actual parser.
7. Run scenes headlessly and inspect engine errors.
8. Verify Web exports using the existing single-threaded preset.
9. Never assume exit code zero means runtime success.
10. Preserve existing Git changes and commits.

## Delegation Protocol

Use a structured workflow:

`ANALYST → ARCHITECT → IMPLEMENTER → TESTER → REVIEWER`

- **Analyst**: inspects existing code and evidence.
- **Architect**: proposes the smallest safe implementation.
- **Implementer**: makes approved changes.
- **Tester**: independently verifies the result.
- **Reviewer**: inspects the actual diff and regressions.

Do not delegate implementation before the architecture and scope are established.

## Asset Restrictions

- AI may write code and technical documentation.
- **Never** generate AI artwork, sprites, textures, music, or sound effects.
- Use properly licensed assets and preserve attribution.

## Git Restrictions

- **Never** push or publish without explicit approval.
- **Never** discard pre-existing changes.
- Propose commits before creating them.

## Reporting

Use `PASS`, `FAIL`, and `UNVERIFIED`.

Every completion report must identify:
- Modified files
- Test results
- Remaining risks
- Git status
