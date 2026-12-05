# Generated from a complete published Lore release.
cask "lore" do
  version "0.5.1"

  on_macos do
    on_arm do
      sha256 "c832c9127e8e0bdc0820abf966e536d8a9dc6a8b07005fc1dd647a86f574cd76"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.1/lore_#{version}_darwin_arm64.tar.gz"
    end
    on_intel do
      sha256 "5858cf975f5ed23dd5e37a08a74d1635ea2a6df951976ae2020e67dbed265976"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.1/lore_#{version}_darwin_amd64.tar.gz"
    end
  end

  on_linux do
    on_arm do
      sha256 "c7d7f18706870eeca48ac6a53ac257096ee0c630111ae161f34dff22dd91cbe1"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.1/lore_#{version}_linux_arm64.tar.gz"
    end
    on_intel do
      sha256 "dde847cb833aefec36ffcf85358bfe216cfd7a779dc621cb5bedc2b5bf5b52d0"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.1/lore_#{version}_linux_amd64.tar.gz"
    end
  end

  name "lore"
  desc "Local source-backed knowledge and decision history for people and coding agents"
  homepage "https://github.com/beprajwal/lore"

  livecheck do
    skip "Updated from published releases by this tap."
  end

  binary "lore"
  zap :not_required
end
