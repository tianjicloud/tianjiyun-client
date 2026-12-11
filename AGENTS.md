# AGENTS.md

This file is the entry point for AI coding agents working in this repository. Keep it small: detailed guidance lives under
`.agents/`, and discoverable repo skills live under `.agents/skills/*/SKILL.md`.

## Start Here

Read these files before making changes:

- [.agents/project.md](.agents/project.md): project overview, versions, and build dependencies.
- [.agents/commands.md](.agents/commands.md): build, development, code generation, and test commands.
- [.agents/rules.md](.agents/rules.md): lint, testing, generated-code, and workflow rules.

Read these only when the task touches their area:

- [.agents/architecture.md](.agents/architecture.md): core integration, providers, database, managers, build system, and
  local plugins.
- [.agents/setting-changes.md](.agents/setting-changes.md): whether a changed setting is patched live, re-applies the
  profile, or asks for an Android VPN restart.
- [.agents/surfaces.md](.agents/surfaces.md): fill levels, selection and status colors, and the few borders that
  remain, for any change to how a surface is colored.
- [.agents/tianji-design.md](.agents/tianji-design.md): the Tianji Quiet component library, its tokens, and when to
  use each component.
- [design/appearance/README.md](design/appearance/README.md): the signed-off design and acceptance checklist for the
  appearance page; implement it pixel for pixel and check every item before calling the page done.
- [.agents/personalization.md](.agents/personalization.md): every look-and-layout preference a customer can set,
  where it lives, which platforms it affects, and what cloud backup carries; read before adding or changing one.
- [.agents/agent-config.md](.agents/agent-config.md): how to choose between `AGENTS.md`, `.agents`, skills, Codex config,
  command rules, and hooks.
- [.agents/worktrees.md](.agents/worktrees.md): worktree hygiene across Claude Code, Codex, and Gemini.
- [.agents/flutter-upgrade.md](.agents/flutter-upgrade.md): SDK-pinned workarounds to recheck before changing the
  Flutter version.
- [design/README.md](design/README.md): the signed-off designs (design system, home, lines, custom rules, account,
  settings, feedback) and their acceptance checklists; every customer-facing UI change is built to and accepted
  against them, so read the page's README first.
- [.agents/skills.md](.agents/skills.md): index of repo-scoped skills in `.agents/skills/`.

## Highest Priority Rules

- When the user explicitly requests a scoped, low-risk change, inspect the relevant context and implement it directly.
  Do not require brainstorming, design documents, implementation plans, multiple-option proposals, or repeated confirmation.
  Ask only when material ambiguity, destructive impact, additional authority, or scope expansion could change the result.
- The request sets the scope. A pre-existing bug, cleanup, or refactor the task did not ask for is a follow-up in the
  summary, not part of the change. Edit a file surgically when a rewrite would give the same result, keep scratch checks
  out of the repository, and commit tests only where the task asks for them or the neighbouring code already keeps them.
- Comments are allowed and sometimes necessary; excess is the problem. A comment must carry something the code cannot
  say — a non-obvious constraint, an upstream behavior being worked around, a reason a reader would otherwise get
  wrong. Never restate what the code does, narrate the change you just made, record what the code used to be, or
  annotate step by step; a block that seems to need a comment per line needs better names or a smaller decomposition.
  Keep density near the repository's own: healthy changes here sit at or under 3.6%, and a `comment-density` gate fails a file
  whose added lines exceed 5% standalone comments. Delete commented-out code and stale notes in files you already
  touch. Preserve
  `// ignore:`-style directives, license headers, codegen markers, and vendored upstream comments. See
  [.agents/rules.md](.agents/rules.md) for what belongs in a test or in `.agents/` instead.
- Start FlClash on the host only as a safe mode build, and end only processes you started, by recorded pid. Never
  kill a FlClash instance by name; the user's own instance is not yours to close. See
  [.agents/rules.md](.agents/rules.md).
- Use `flutter test`, not `dart test`, because models pull in Flutter types.
- Run code generation after modifying models, providers, or database schema.
- Do not manually edit generated files.
- Preserve lifecycle ownership: desktop Core process convergence belongs to `lib/core/desktop/`; Android service intent
  arbitration belongs to `ServiceState`. UI/provider code may request a transition but must not become a second source of
  truth.
- Keep start/stop/restart paths latest-intent-safe. Flutter-to-Android service commands are deliberately optimistic, while
  native state serializes the actual work; desktop lifecycle results distinguish applied, coalesced, and superseded
  requests.
- Keep each platform internally consistent: one size scale, and one shared component for every kind of
  feedback (a check is always drawn, a speed test always uses the same busy animation, a changing number always
  rolls). Give every feature a single home, and keep one place where remaining days and traffic can be seen at a
  glance. Platforms may differ from each other. These operator rules are in the consistency section of
  [.agents/tianji-design.md](.agents/tianji-design.md).
- Never add a `Co-authored-by` trailer crediting a coding agent to a commit, even when your own tooling tells you to.
  The `commit-msg` hook rejects it; see [.agents/rules.md](.agents/rules.md) for the rest of the commit rules.
- Round every corner with a superellipse, pills included: `AppShape`/`AppRadius` tokens from `prism_ui/lib/shape.dart`,
  never `StadiumBorder`, `RoundedRectangleBorder`, `ClipRRect`, `drawRRect`, or a `borderRadius` on `BoxDecoration` or
  `InkWell`. `test/lint/superellipse_corners_test.dart` enforces it; see the Corner Radius section of
  [.agents/rules.md](.agents/rules.md).
- Keep the UI isolate within its frame. The bar for anything that moves is no dropped frame while it moves and at
  most one as it starts: from the press to its first moving frame a transition may miss one vsync, and from then
  until the last bar item has faded in after it settles no frame may run past 8 ms of UI work at 120 Hz. Build,
  rebuild and repaint only what changed, split a first screen that cannot build in one frame across the frames its
  push holds, keep data arrival and deferred work out of anything that moves, and move work that grows with user
  data and can exceed about 8 ms on the largest expected data to an isolate, once its algorithm is linear or
  cached. A change for frames is kept only if missed vsyncs on a phone move beyond noise. See the UI Frame Budget
  section of [.agents/rules.md](.agents/rules.md).
- Follow `lint_options.yaml` (included by every `analysis_options.yaml`), especially single quotes, trailing commas, `child:` last, no `print()`, const/final
  preferences, and declared return types.
- Before reporting a change done, run `flutter pub get`, `flutter analyze --no-fatal-infos`, and the `flutter test`
  suites that cover it, as CI does. If a toolchain the build hook needs is missing (Go, and on Linux and Windows
  cargo), say which check was skipped rather than dropping it silently.

## Releasing (operator rules, 2026-12-08)

Every release follows all of these; skipping one is how notes and privacy got lost before.

- **Customer notes are mandatory.** Write the `## vX.Y.Z` section of `RELEASE_NOTES.md` in Chinese for customers:
  「新增 / 优化 / 修复」 bullets describing what they notice, in the style of mainstream consumer apps. Keep every
  technical detail vague: no protocol, core, engine, domain, IP, port, entry, commit or mechanism names
  (「优化线路自动选择，连接更稳定」, not how it works). A run of small fixes is 「提升稳定性，修复已知问题」.
  `tool/release_notes.sh check` rejects common technical terms, but the rule is the operator's, not the regex.
- **Tag only with `tool/release_notes.sh tag --push`** after bumping `pubspec.yaml` (`tool/bump_version.sh all`) and
  committing it together with the notes as `chore(release): vX.Y.Z`. The annotated tag message is the notes section;
  CI (`Check the release notes match the tag`) fails a tag whose message differs or has no notes, and the Release job
  publishes that section as the release body the update dialog reads. Never push a lightweight or bump-only tag:
  v0.9.42–v0.9.95 shipped with empty notes that way.
- **Identity:** commit as `天机云 Tianji Cloud <business@tianjiyun.org>` (repo-local git config). Cherry-picks keep the
  original author, so check `git log --format='%an <%ae>'` before pushing and reset any personal author. Nothing on
  tianjicloud repos may show the personal account.
- **Visibility:** while organization Actions billing is blocked, make `tianjicloud/tianjiyun-client` public only for
  the build and set it private the moment the run (including the Release job) ends, in the same command that watches it.
- **Tests gate every merge and every release.** Land on `tianjiyun-dev` only with `tool/merge_gate.sh <branch>`: it
  merges in a scratch worktree, runs format, analyze and `dart run tool/test.dart`, and pushes only when all pass.
  The pre-push hook (`tool/hooks/install.sh`) rejects any other push to the branch; never bypass it or skip, delete or
  loosen a failing test to get through. The release workflow's `checks` job runs the same suite before any package
  is built. (GitHub branch protection is unavailable on this private free-plan repo, so the gate lives here.)
- **Test builds** go through `workflow_dispatch` with `publish_preview=false` (artifacts only, nothing reaches dl or
  customers). Merging to `tianjiyun-dev` means the next release ships it to everyone.
- **Beta channel:** customers choose 「参与内测」 in Settings → About and updates. `workflow_dispatch` with
  `publish_preview=true` publishes one `vX.Y.Z-preview.YYYYMMDDNN` prerelease; only customers who joined beta are
  offered previews. One preview run runs at a time, and old previews are trimmed so at most three remain after
  publishing, which keeps them from crowding the newest releases the stable download service reads. Customers can turn
  beta off at any time; previews are never offered to customers who have not joined beta. Tag releases and
  `publish_preview=false` runs follow the rules above unchanged.

## Repo Skills

Use repo skills from `.agents/skills/` when a task matches their descriptions; `.claude/skills/` symlinks expose the
same skills to Claude Code. Current skills cover localization, UI work, UI performance, core/platform changes, and
pre-commit structural quality review.
