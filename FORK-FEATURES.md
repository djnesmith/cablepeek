Read this before merging upstream. Every item must still work after the merge.

# Fork features

What `djnesmith/cablepeek` changes from `diegobruegger-prog/cablepeek`. The list comes from
`git log upstream/main..djnesmith`. Rule: every change adds its entry here and a line to the
fork block at the top of `README.md`, in the same commit.

Based on upstream 0.4 (db816b1). Upstream has no tests. After a merge, run `./build.sh` and
`build/cablepeek.noindex/CablePeek.app/Contents/MacOS/CablePeek --dump`, then the checks below.

## Security

### 1. No in-app updates
Upstream 0.4 checks GitHub 20 s after launch and then daily, downloads a zip signed with
upstream's Ed25519 key, and swaps the installed app for it. That would replace this fork's
build with upstream's. `Sources/Update.swift` is deleted, and so are its start call and the
"Automatic updates" and "Check for updates" menu items in `Sources/App.swift`.
- Files: `Sources/Update.swift` (deleted), `Sources/App.swift`
- Check: `grep -rn 'Update\.' Sources` finds nothing.
  `strings build/cablepeek.noindex/CablePeek.app/Contents/MacOS/CablePeek | grep -i github` finds nothing.
  With the app running, `lsof -nP -i -a -p $(pgrep -x CablePeek)` shows no sockets.

### 2. David's signing identity and bundle ID
`build.sh` signs with `$SIGN_IDENTITY`, else this Mac's one "Apple Development" identity (it
stops if it finds none or several), with the hardened runtime, instead of upstream's ad hoc signature. The bundle ID is `com.djnesmith.cablepeek`.
No entitlements. `SIGN_IDENTITY=- ./build.sh` still gives an ad hoc build.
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
