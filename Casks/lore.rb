# Generated from a complete published Lore release.
cask "lore" do
  version "0.2.0"

  on_macos do
    on_arm do
      sha256 "0a2b5e559f418eb26b492d3fa31027a47c4f9f57e21194c7565dc0a90ccf0051"
      url "https://github.com/beprajwal/lore/releases/download/v0.2.0/lore_#{version}_darwin_arm64.tar.gz"
    end
    on_intel do
      sha256 "c8cc711f0f17bdaa818ce6bc28530e0ebedbf0c75b79d7e75ebdac35d2e0f6b1"
      url "https://github.com/beprajwal/lore/releases/download/v0.2.0/lore_#{version}_darwin_amd64.tar.gz"
    end
  end

  on_linux do
    on_arm do
      sha256 "b3810359d6976d1adb8fec66f7ebd7f15d370a22c555ca14ec10a59765fda64c"
      url "https://github.com/beprajwal/lore/releases/download/v0.2.0/lore_#{version}_linux_arm64.tar.gz"
    end
    on_intel do
      sha256 "152f4d249c41cb837b58ed20cdeadd03bc12cce8c488238d391259c7f2c2eb01"
      url "https://github.com/beprajwal/lore/releases/download/v0.2.0/lore_#{version}_linux_amd64.tar.gz"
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
