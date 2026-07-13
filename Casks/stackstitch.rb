# frozen_string_literal: true

cask "stackstitch" do
  # PLACEHOLDER version + sha256 — no release cut yet; see FIRST-RELEASE.md.
  # sha256 = contents of StackStitch-<version>-universal.dmg.sha256 at first release.
  version "0.2.17"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/WeAreStackStitch/stackstitch-releases/releases/download/v#{version}/StackStitch-#{version}-universal.dmg",
      verified: "github.com/WeAreStackStitch/stackstitch-releases/"
  name "StackStitch"
  desc "Placeholder description — set at first release" # PLACEHOLDER — one-line product description
  homepage "https://stackstitch.dev/"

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
