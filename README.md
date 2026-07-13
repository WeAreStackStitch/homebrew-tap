# StackStitch Homebrew Tap

Install [StackStitch](https://stackstitch.dev) on macOS with Homebrew.

```sh
brew tap WeAreStackStitch/tap
brew install --cask stackstitch
```

> ⚠️ **Not yet functional — no release is published.** The cask ships with
> clearly-marked placeholders (`version`, `sha256`, `desc`). Installing before
> the first signed release exists will fail. See
> [`FIRST-RELEASE.md`](FIRST-RELEASE.md) for the fill-in checklist.

## What this installs

`Casks/stackstitch.rb` downloads the stable universal DMG from the public
[`WeAreStackStitch/stackstitch-releases`](https://github.com/WeAreStackStitch/stackstitch-releases)
repo and installs `StackStitch.app` into `/Applications`. Asset naming and the
update feed follow the desktop team's frozen **Feed Contract v2** (StackStitch
board `.planning/archive/2026-07-12-sb-107-updater/SPEC.md` §9).

## Keeping the cask up to date

New versions are detected automatically from the stable feed manifest
(`releases/latest/download/latest.json`), which carries a bare-SemVer
`version` field.

- **Detect a new version:**

  ```sh
  brew livecheck --cask stackstitch
  ```

- **Bump the cask (primary):** let Homebrew compute the new checksum for you.

  ```sh
  brew bump-cask-pr --version <new-version> WeAreStackStitch/tap/stackstitch
  ```

- **Bump the cask (manual fallback):** set `version`, then replace `sha256`
  with the contents of `StackStitch-<new-version>-universal.dmg.sha256` from the
  release, and commit `chore: stackstitch <new-version>`.

There is intentionally **no CI auto-bump** — updating this tap is a human-run
command, keeping the repo free of shared gating tooling.
