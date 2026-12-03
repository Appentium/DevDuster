# DevDuster for the Mac App Store

Goal: a sandboxed App Store edition that brings in users. It must stand on its own as a complete developer cache cleaner (no "Lite", no upsell prompts). The full edition stays the direct download.

## What ships in each edition

| Section | App Store | Direct download |
|---|---|---|
| Dashboard, menu bar, low-space alerts | yes | yes |
| Cleaner (rules under the home folder) | yes | yes |
| Projects (user-picked folders) | yes | yes |
| Large Files, Disk Map | yes | yes |
| Developer Tools (sizes, cache cleanup) | yes, no Docker or simctl actions | yes |
| Move Tools | no (symlinks across volumes, too risky sandboxed) | yes |
| Uninstaller, Homebrew | no | yes |
| System (root helper) | no | yes |
| Scheduled clean (LaunchAgent) | no | yes |
| Empty Trash | no | yes |
| `duster` CLI | no | yes |
| Updates | App Store | Sparkle |

## Work packages

### MAS1 Target and build
- New target `DevDusterAppStore` in `project.yml`: same `App` sources minus `App/Updates`, bundle id `com.appentium.devduster.appstore`, display name DevDuster.
- `SWIFT_ACTIVE_COMPILATION_CONDITIONS: APP_STORE`, `ENABLE_APP_SANDBOX: YES`.
- No Sparkle, `DusterHelper`, `DusterCLI` or LaunchDaemon plist. No `SUFeedURL` keys in its Info.plist.
- Entitlements: `app-sandbox`, `files.user-selected.read-write`, `files.bookmarks.app-scope`, `network.client` (opt-in anonymous stats only).

### MAS2 Folder access
- Sandboxed, `homeDirectoryForCurrentUser` points into the container. Add `AppSandbox.userHome` in DusterCore (`getpwuid(getuid())`) and pass it wherever the defaults use `homeDirectoryForCurrentUser` (RuleCatalog, DevStorage, LargeFileFinder, VolumeService, Relocator, Uninstaller, UninstallScanner, RelocationCatalog).
- Onboarding step: "Choose your Home folder" with an open panel preset to the real home. Save a security-scoped bookmark and start access at launch. Same for external volumes and project folders the user picks.
- If the grant is missing or stale, show the grant screen instead of empty scans.

### MAS3 Gate features
- Hide the sections marked "no" above behind `#if APP_STORE` in `SidebarSection` and `RootView`.
- Docker and simctl rules are dropped when sandboxed (`RuleCatalog`); schedule settings and the updater are hidden.
- Sandboxed, process listing and ~/.Trash are blocked: rules guarded by a running process (Gradle, cargo, opencode, ollama) are skipped with a clear reason, and the Trash size and Empty Trash buttons are hidden.
- Picking a drive asks for access to it once; Help menu links to devduster.com.

### MAS4 Link to the full edition
- About screen: one plain link to devduster.com. No banners or "unlock" wording.
- Website: a section that compares the two editions and explains the sandbox limits.

### MAS5 Test sandboxed
- Run the App Store build, scan every section, clean a sample to Trash.
- Console filtered on `Sandbox` must show no denials during scans.
- Existing DusterCore tests still pass; the direct edition still builds unchanged.

### MAS6 Release (owner does the account steps)
- Owner: App Store Connect app record, Apple Distribution certificate, screenshots, privacy label (opt-in anonymous totals, not linked to the user).
- Repo: export with `method app-store-connect`, version shared with the direct edition.
- Review note: why the Home folder grant is asked for (developer caches such as `~/Library/Developer`, `~/.gradle`, `~/.pub-cache`), and that deletes go to Trash by default.

## Risks
- Apple may reject a whole-Home grant. Fallback: ask for specific folders per rule group (`~/Library/Developer`, `~/Library/Caches`, `~/.gradle`, etc.), the way DevCleaner for Xcode does.
- Some caches in other apps' containers stay out of reach even with the grant. Those rules are simply skipped.
- Two apps named DevDuster.app can't sit in /Applications together. The website should say to pick one.

## Status (2026-12-03, branch `app-store`)
- MAS1 to MAS4 done in the app (website page is the owner's). Opus review of folder access done and its findings fixed.
- Both editions build, core tests pass, the sandboxed build scans the real home folder and keeps its grant across relaunches.
- "Everywhere" scans only drives already granted, silently.
- Left: test on a fresh Mac account, website page comparing editions, MAS6.

## Order and owners
MAS1 → MAS2 → MAS3 (each small, Claude does them directly) → MAS4 and MAS5 → MAS6. Opus review for MAS2 (file access and deletes).
