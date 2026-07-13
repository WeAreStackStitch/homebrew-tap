# SPEC — Front C: Homebrew cask for StackStitch

**Ticket / symptom:** issue #1 (`WeAreStackStitch/homebrew-tap`). This tap repo is empty scaffolding — there is no way to `brew install --cask stackstitch`. Front C adds the cask (`Casks/stackstitch.rb`) that points at the stable DMG release asset published by Front A's pipeline, a livecheck against the stable feed manifest, a README with the install commands, and a documented cask-update strategy. **No release exists yet** (blocked on Jorge's signing secrets, per Front A SPEC §6 B1) — so this ships with clearly-marked placeholders + a first-release fill-in checklist.

**Branch / base:** `feat/issue-1` — base = `origin/main` @ `9ca028a` (seed commit).

**Toolchain (pinned):** Homebrew 6.0.6 (`/opt/homebrew`), local. **No CI in this repo** and none will be added (Jorge's LOCAL-ONLY directive: no CI config, no shared gating tooling in a contributor-facing tap). The cask's validators are `brew style` (offline rubocop) and `brew audit --cask` (structural); `brew audit --online` and a real `brew install` cannot pass until the first release exists — declared gap in §8.

---

## 1. Plain-language explanation — ALWAYS

Homebrew is the standard way Mac users install apps from the command line. To offer StackStitch that way we publish a small "tap" (a Git repo of install recipes) plus one recipe — a *cask* — that tells Homebrew where the signed installer lives, how to check it's genuinely ours, and how to notice when a newer version ships. Because the very first signed release hasn't been cut yet (it's waiting on signing secrets), the recipe is written now with obvious blanks — the version and the installer's fingerprint — and a short checklist for whoever cuts that first release to fill them in. Everything else (where to download, how to detect updates, the install command in the README) is final and matches the frozen release-feed contract from the desktop team.

*Summary:* ship a placeholder-but-final Homebrew cask that installs the stable DMG and self-detects new versions via the frozen feed, plus a README and an update runbook — with a fill-in checklist gating the first real release.

## 2. Diagram — SKIPPED

Declarative config, no non-trivial structure. The §1 paragraph + the §7 update-strategy prose carry the flow.

## 3. Root cause (one sentence)

The tap repo contains only a placeholder `README.md` and no `Casks/` directory, so `brew tap WeAreStackStitch/tap && brew install --cask stackstitch` has nothing to resolve.

## 4. Prior-art convergence — ALWAYS

**Nearest analog:** the canonical Homebrew Cask DSL for a GitHub-Releases-hosted DMG — `version` + `sha256`, a `url` interpolating `#{version}` against the release download path, a `livecheck` block, and a single `app` stanza (exactly the shape of thousands of casks in `homebrew/homebrew-cask`). This cask mirrors that 1:1.

**Surface added beyond the analog — justified:**
- `livecheck` uses `strategy :json` pointed at the feed's `latest.json` (Feed Contract §9.2/§9.3) rather than scraping GitHub tags — because Front A publishes an authoritative machine-readable manifest with a bare-SemVer `version` field; parsing it is one line and is the contract's intended consumption path for us.
- `verified:` on the `url` — required by `brew audit` because the download host path is interpolated; points at the `stackstitch-releases` repo path.
- **No** custom Ruby, **no** helper, **no** auto-bump CI (LOCAL-ONLY): the update flow is the standard `brew bump-cask-pr` command, documented not automated.

## 5. Acceptance criteria (GIVEN / WHEN / THEN)

1. **GIVEN** the tap is added, **WHEN** a user runs `brew tap WeAreStackStitch/tap && brew install --cask stackstitch` *after the first release exists and the placeholders are filled*, **THEN** Homebrew downloads `StackStitch-<version>-universal.dmg` from `stackstitch-releases`, verifies its `sha256`, and installs `StackStitch.app` into `/Applications`.
2. **GIVEN** an installed cask and a newer stable release, **WHEN** `brew livecheck --cask stackstitch` runs, **THEN** it reads the stable feed `latest.json`, extracts the `version` field, and reports the newer version as available (which `brew upgrade --cask stackstitch` then installs).
3. **GIVEN** the current state (no release published), **WHEN** the cask is inspected, **THEN** the `version` and `sha256` are unmistakably-marked placeholders and a `FIRST-RELEASE.md` checklist enumerates exactly what to replace — so no one mistakes it for installable.
4. **No-regression / hygiene:** `brew style Casks/stackstitch.rb` passes offline, and the download URL, asset names, and feed manifest URL match Feed Contract §9 **exactly** (byte-for-byte on host, repo, tag scheme `v<version>`, and asset name `StackStitch-<version>-universal.dmg`).

## 6. Gap triage

### BLOCKING — none that block direction
The feed contract is frozen (§9), so URLs/asset names/manifest shape are decided. The only unknowns are cosmetic/first-release values (below), all safely ASSUMABLE with a checklist. **This SPEC itself is the GATE#1 request** — see §9.

### ASSUMABLE (stated; feed facts cited, cosmetic facts flagged for first-release confirmation)
- **A1 — install URL & asset name.** `url` = `https://github.com/WeAreStackStitch/stackstitch-releases/releases/download/v#{version}/StackStitch-#{version}-universal.dmg`. **Cited:** Feed Contract §9.1 (asset `StackStitch-<x.y.z>-universal.dmg`; tag `v<x.y.z>`; public repo `WeAreStackStitch/stackstitch-releases`) and §9 v2 amendment (releases live in the public `stackstitch-releases` repo).
- **A2 — livecheck source & field.** `livecheck.url` = `https://github.com/WeAreStackStitch/stackstitch-releases/releases/latest/download/latest.json`; extract `json["version"]`. **Cited:** §9.2 (stable manifest URL) + §9.3 (`latest.json` has bare-SemVer `"version"`). `releases/latest` = newest non-prerelease, so beta builds never leak into the stable cask.
- **A3 — `sha256` source.** The real checksum is the contents of `StackStitch-<version>-universal.dmg.sha256` (§9.1). It cannot be known until the DMG is built → **placeholder** `sha256 "0"*64` (valid 64-hex so `brew style` passes) with a `# PLACEHOLDER` comment; filled at first release. Not `:no_check` — we want real checksum verification of a signed installer.
- **A4 — app bundle name is `StackStitch.app`.** CANNOT be code-verified (no DMG exists). Strongly implied by the product name and Front A SPEC §1 ("drag it into Applications"). Stated as an assumption; **first-release checklist item** to confirm against the actual DMG (`brew install` will error loudly if wrong — self-correcting).
- **A5 — placeholder `version`.** Use `0.2.17` (the version Front A's updater SPEC targets as the first updater release, §7.10/§9.3 examples), marked `# PLACEHOLDER`. Whatever version is actually cut first replaces it.
- **A6 — cosmetic fields (`desc`, `homepage`).** `homepage` = `https://stackstitch.dev` — **CONFIRMED by Jorge at GATE#1** (2026-07-13; see APPROVED.md), no longer a placeholder. `desc` = one-line product description; not contract-bound and not known from the repo → placeholder flagged in the first-release checklist.

### SIBLING STATES (feed/version states the cask must handle)
- **Stable vs beta:** cask tracks **stable only** — `releases/latest` excludes prereleases by definition (§9.2), and the beta manifest (`updater-beta`) is deliberately NOT referenced. A beta cask is out of scope for this ticket (capture as future work if ever wanted).
- **Feed unreachable / pre-first-release:** livecheck and install both 404 until the first stable release + `latest.json` exist. Expected and documented, not engineered around — the placeholder state is intentionally non-installable (AC-3).
- **Universal binary:** one DMG serves both arches (§9.3), so the cask needs no `on_arm`/`on_intel` split — a single `url`/`sha256` is correct.

## 7. Plan — exact change (before → after) + update strategy

Three new files; the seed `README.md` is rewritten. **NOT written until GATE#1 approval** (design-approval hook gates source edits).

**(a) `Casks/stackstitch.rb`** — proposed final content (placeholders marked):
```ruby
cask "stackstitch" do
  version "0.2.17" # PLACEHOLDER — no release cut yet; see FIRST-RELEASE.md
  sha256 "0000000000000000000000000000000000000000000000000000000000000000" # PLACEHOLDER — contents of StackStitch-<version>-universal.dmg.sha256

  url "https://github.com/WeAreStackStitch/stackstitch-releases/releases/download/v#{version}/StackStitch-#{version}-universal.dmg",
      verified: "github.com/WeAreStackStitch/stackstitch-releases/"
  name "StackStitch"
  desc "..." # PLACEHOLDER — one-line product description
  homepage "https://stackstitch.dev" # confirmed at GATE#1

  livecheck do
    url "https://github.com/WeAreStackStitch/stackstitch-releases/releases/latest/download/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  app "StackStitch.app" # confirm bundle name against first DMG

  # ponytail: no zap/uninstall stanza yet — StackStitch's on-disk footprint
  # (prefs/support paths) is unknown until first install; add at first release if needed.
end
```

**(b) `README.md`** — install commands + status banner + update strategy:
```
brew tap WeAreStackStitch/tap
brew install --cask stackstitch
```
Plus a "⚠️ not yet functional — no release published" banner pointing at `FIRST-RELEASE.md`, and the update-strategy section:
- **Detect:** `brew livecheck --cask stackstitch` (reads the feed `latest.json`).
- **Bump (primary):** `brew bump-cask-pr --version <new> WeAreStackStitch/tap/stackstitch` — computes the new `sha256` from the downloaded DMG and opens the edit.
- **Bump (manual fallback):** set `version`, replace `sha256` with the contents of `StackStitch-<new>-universal.dmg.sha256`, commit `chore: stackstitch <new>`.
- **No CI auto-bump** (LOCAL-ONLY): update is a human-run command, deliberately not a GitHub Action.

**(c) `FIRST-RELEASE.md`** — the fill-in checklist (blocks a false "installable" claim): replace `version`; replace `sha256` (from `.dmg.sha256`); confirm `app "StackStitch.app"`; set real `desc` (homepage already confirmed = `stackstitch.dev`); then run `brew style` + `brew audit --cask --online stackstitch` + a real `brew install --cask stackstitch` on a clean Mac; remove the README banner.

## 8. Test plan (TDD)

- **No RED unit test — justified.** A cask is declarative DSL; the only "logic" is the one-line livecheck lambda `json["version"]` (trivial, ponytail: no test). There is no branch/loop/parser to RED. The load-bearing machine gate is instead:
  - `brew style Casks/stackstitch.rb` — offline rubocop; MUST pass. (Runnable now on the pinned Homebrew 6.0.6.)
  - `brew audit --cask --new stackstitch` — structural (token, stanza order, `verified:` presence). The `--online`/URL-reachability subset is a **declared gap** (URL 404s pre-release). **RESULT (2026-07-13):** `brew audit` could not run on this machine — blocked by outdated Command Line Tools (`Error: Your Command Line Tools are too outdated`), an environment issue that aborts before any cask check. Recorded, not skipped silently. Offline evidence therefore rests on `brew style` (green) + `ruby -c` (Syntax OK) + the contract-match check below; the full audit is folded into the first-release gate.

- **Review round 1 (2026-07-13) — re-validated in the real tap layout.** The first `brew style` ran on a pathed file outside a tap, which loads a non-cask rubocop config: it surfaced spurious cops (`Style/FrozenStringLiteralComment`) and, critically, HID `Homebrew/OSDependsOn`. Re-running by cask token from a symlinked tap (`brew style --cask stackstitch`) is the authoritative run. It required and now passes with:
  - **`depends_on :macos`** added (the version-less form the OSDependsOn cop literally suggests; no minimum-version claim is invented — StackStitch is simply macOS-only). Reviewer MEDIUM — accepted.
  - **frozen-string-literal comment removed** — canonical cask shape; style-neutral in the tap layout. Reviewer LOW — accepted.
  - **homepage keeps its trailing slash** (`https://stackstitch.dev/`). Reviewer LOW asked to drop it, but `Cask/HomepageUrlStyling` in the real tap layout *requires* it (`'https://stackstitch.dev' must have a slash after the domain`) — without the slash `brew style` is NOT green. Domain is unchanged (`stackstitch.dev`, per GATE#1 amendment); the slash is a Homebrew style rule. Reviewer LOW — **rejected with cop-output evidence.**
  - Final in-layout result: `1 file inspected, no offenses detected` (exit 0).
- **Contract-match check (manual, load-bearing):** diff the cask's `url` / asset name / `livecheck.url` against Feed Contract §9 strings — must be exact. This is the real correctness surface (a typo'd asset name = broken install), verified by side-by-side against §9.1/§9.2/§9.3.
- **Declared runtime gap:** a real `brew install --cask stackstitch` (download → sha256 verify → mount → `StackStitch.app` → /Applications) CANNOT run until the first release exists. Terminal evidence for that path = the `FIRST-RELEASE.md` clean-Mac install step, executed when the release is cut. Recorded, not hidden.
- **Regression guard:** `brew style` stays green on every future bump.

## 9. GATE#1 — approval request (this file is the request)

This SPEC is on disk. Requesting Jorge's approval to write the three files in §7 as specified. Open confirmations Jorge may want to pin now (all have safe defaults, none block direction):
1. Placeholder `version` `0.2.17` OK, or pin a different first-release target?
2. `homepage` / `desc` — real StackStitch domain + tagline, or leave as flagged placeholders for first release?
3. Cask token `stackstitch` (→ `brew install --cask stackstitch`) OK?

On relayed approval I record `.planning/homebrew-cask/APPROVED.md` and write the files.
