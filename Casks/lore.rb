# Generated from a complete published Lore release.
cask "lore" do
  version "0.3.0"

  on_macos do
    on_arm do
      sha256 "e543a9a52d0d6170f3a3fa5b867ffa8d9c6a48715e4935eb49b0cdffca3580f0"
      url "https://github.com/beprajwal/lore/releases/download/v0.3.0/lore_#{version}_darwin_arm64.tar.gz"
    end
    on_intel do
      sha256 "a7a98233b4699fe9feb29f856edc06d0f8cdcce19d35e9b5a0405d812e25863b"
      url "https://github.com/beprajwal/lore/releases/download/v0.3.0/lore_#{version}_darwin_amd64.tar.gz"
    end
  end

  on_linux do
    on_arm do
      sha256 "c39214b3f3f9b3d5c153b0c34f6d87a9022dbeea13aef2058aa0a73e8204c59c"
      url "https://github.com/beprajwal/lore/releases/download/v0.3.0/lore_#{version}_linux_arm64.tar.gz"
    end
    on_intel do
      sha256 "7f8535024b06c6a5a8a31eb33fa347c7667d0fb08ae6eecd4324e23632efe50f"
      url "https://github.com/beprajwal/lore/releases/download/v0.3.0/lore_#{version}_linux_amd64.tar.gz"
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
