# Generated from a complete published Lore release.
cask "lore" do
  version "0.5.2"

  on_macos do
    on_arm do
      sha256 "97cc4702d532f5d0d8d447257e1cd074457bb6ab8bf43f402dd50ee858492b53"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.2/lore_#{version}_darwin_arm64.tar.gz"
    end
    on_intel do
      sha256 "45ba0ee452bfa9c9070b2b25c4e52eeae2d0f8581ab067cd39c005c1cac49759"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.2/lore_#{version}_darwin_amd64.tar.gz"
    end
  end

  on_linux do
    on_arm do
      sha256 "f3e85c6c10a746624ee6676a6882a1a296ec21ca1b1d526835c54ca585b4823b"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.2/lore_#{version}_linux_arm64.tar.gz"
    end
    on_intel do
      sha256 "f743f3db6e2a5d1a900d8818c82586e577518408293280a6b649e29e27473e47"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.2/lore_#{version}_linux_amd64.tar.gz"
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
