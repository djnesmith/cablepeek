Read this before merging upstream. Every item must still work after the merge.

# Fork features

What `djnesmith/cablepeek` changes from `diegobruegger-prog/cablepeek`. The list comes from
`git log upstream/main..djnesmith`. Rule: every change adds its entry here and a line to the
fork block at the top of `README.md`, in the same commit.

Based on upstream 0.14 (4313967); merged from 0.4 (db816b1) and 0.7 (867cf6a) on 2026-11-27, 0.10 on 2026-12-07, 60a91a2 on 2026-12-11, 0.12 (077bbf7) on 2026-12-13, 0.13 (04265c6) on 2026-12-14, 32b3f25 (website only) and 739bd59 (signing, replaced by the fork's) on 2026-12-16, and 0.14 (4313967) on 2026-12-17. Upstream has no tests. After a merge, run `./build.sh` and
`build/cablepeek.noindex/CablePeek.app/Contents/MacOS/CablePeek --dump`, then the checks below.

## Security

### 1. No in-app updates
Upstream 0.4 checks GitHub 20 s after launch and then daily, downloads a zip signed with
upstream's Ed25519 key, and swaps the installed app for it. That would replace this fork's
build with upstream's. `Sources/Update.swift` is deleted, and so are its start call and the
"Automatic updates" and "Check for updates" menu items in `Sources/App.swift`. Upstream 0.5 changed
the update key in `Update.swift`; that file stays deleted, so the new key is not used either. In a merge,
resolve `Update.swift` as deleted and drop upstream's updater menu lines from `menuNeedsUpdate`.
- Files: `Sources/Update.swift` (deleted), `Sources/App.swift`
- Check: `grep -rn 'Update\.' Sources` finds nothing.
  `strings build/cablepeek.noindex/CablePeek.app/Contents/MacOS/CablePeek | grep -i -E 'https?://'` finds only
  the two links opened on click: upstream's new-issue page ("Copy diagnostics", since 0.9) and the coffee page
  ("Buy me a coffee" menu item). The diagnostics text shows the version from Info.plist, since `Update.current`
  is gone.
  With the app running, `lsof -nP -i -a -p $(pgrep -x CablePeek)` shows no sockets.

### 2. David's signing identity and bundle ID
`build.sh` signs with `$SIGN_IDENTITY`, else this Mac's one "Apple Development" identity (it
stops if it finds none or several), with the hardened runtime, instead of upstream's ad hoc signature. The bundle ID is `com.djnesmith.cablepeek`.
No entitlements. `SIGN_IDENTITY=- ./build.sh` still gives an ad hoc build.
Upstream 739bd59 signs with a "Developer ID Application" identity when the keychain has one, else ad hoc;
in a merge, keep the fork's signing block in `build.sh` instead.
- Files: `build.sh`
- Check: `codesign -dv --verbose=2 /Applications/CablePeek.app` shows
  `Identifier=com.djnesmith.cablepeek`, `TeamIdentifier=` your team (read it with `codesign -dv`) and `flags=0x10000(runtime)`.

## Build

### 3. Build output stays out of Spotlight and Alfred
Upstream's `build.sh` writes `CablePeek.app` at the repo root, where Spotlight indexes it and Alfred
offers it next to the installed app. Here it goes to `build/cablepeek.noindex/CablePeek.app`: a
folder ending in `.noindex` is skipped by Spotlight. It does not hide the app from LaunchServices.
Install with `ditto build/cablepeek.noindex/CablePeek.app /Applications/CablePeek.app`. Upstream's
README still says `open CablePeek.app`; use the path above.
- Files: `build.sh`, `.gitignore` (the `/*` rule already ignores `build/`)
- Check: after `./build.sh`, `mdfind "kMDItemContentType == 'com.apple.application-bundle'" -onlyin "$PWD"`
  prints nothing.

## Behavior

### 4. Edge markers off by default
Upstream 0.6 added edge markers, small glass marks at the screen edge next to each port in use, and
0.7 turned them on by default. Here they default to off, so nothing stays on screen unless asked; the
"Show edge markers" menu item turns them on (the `edgeHints` default).
- Files: `Sources/App.swift` (`Overlay.hintsOn`)
- Check: with no `edgeHints` default (`defaults read com.djnesmith.cablepeek edgeHints` says it does
  not exist), no marker shows; the menu item shows unchecked.

### 5. No coffee prompt
Upstream 0.8 asks once for a coffee, in an alert, after a week of use and five plug-ins; 0.12 also asks
from the second day after a card showed a problem, via a new `askCoffee()`. Here `plugged()`,
`askCoffee()` and the call in the port refresh are deleted, so the alert never shows. The alert's
translations in `Sources/Strings.swift` stay, unused. The "Buy me a
coffee" menu item stays. Upstream still writes a `firstRun` date at launch; nothing reads it here.
- Files: `Sources/App.swift`
- Check: `grep -n 'plugged\|coffeeAsked\|askCoffee' Sources/*.swift` finds nothing.
