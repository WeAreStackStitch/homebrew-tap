# First-release checklist — `Casks/stackstitch.rb`

The cask is written against **Feed Contract v2** but ships **non-installable on
purpose**: no signed release exists yet (blocked on Jorge's signing secrets).
When the first stable release is published to
[`WeAreStackStitch/stackstitch-releases`](https://github.com/WeAreStackStitch/stackstitch-releases),
fill in the placeholders below and validate.

## Fill in

- [ ] **`version`** — replace the placeholder `0.2.17` with the actual
      first-release version (bare SemVer, no `v` prefix). The `url` and
      `livecheck` derive from it automatically.
- [ ] **`sha256`** — replace the all-zeros placeholder with the contents of the
      `StackStitch-<version>-universal.dmg.sha256` asset from the release.
- [ ] **`desc`** — replace the placeholder with the real one-line product
      description (max ~80 chars, no trailing period, per `brew style`).
- [ ] **`app "StackStitch.app"`** — confirm the bundle name matches what the DMG
      actually contains (mount the DMG or check the release notes). Correct it if
      the app bundle is named differently.

> `homepage` is already confirmed (`https://stackstitch.dev`, GATE#1 2026-07-13).

## Validate

```sh
brew style Casks/stackstitch.rb
brew audit --cask --online stackstitch          # now passes — URL resolves
brew install --cask stackstitch                 # on a clean Mac: download → sha256 → /Applications
brew livecheck --cask stackstitch               # reads latest.json, reports current version
```

## Finish

- [ ] Remove the "⚠️ Not yet functional" banner from `README.md`.
- [ ] Commit `chore: stackstitch <version> (first release)`.
