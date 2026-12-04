# Generated from a complete published Lore release.
cask "lore" do
  version "0.4.0"

  on_macos do
    on_arm do
      sha256 "5eaf2e71ff06e0a4ab97145f78240eaa8a5b7ec86b1b28312522242e7cb83328"
      url "https://github.com/beprajwal/lore/releases/download/v0.4.0/lore_#{version}_darwin_arm64.tar.gz"
    end
    on_intel do
      sha256 "57faa40a742cc518f4afcf6e87a6412cd13bd22bba26e6e906fd28f3b37a89e4"
      url "https://github.com/beprajwal/lore/releases/download/v0.4.0/lore_#{version}_darwin_amd64.tar.gz"
    end
  end

  on_linux do
    on_arm do
      sha256 "4ee89b442cdd6f362a263f25d5a459e4f0a5a0b2b49e2e41799b343201ee08e4"
      url "https://github.com/beprajwal/lore/releases/download/v0.4.0/lore_#{version}_linux_arm64.tar.gz"
    end
    on_intel do
      sha256 "c9d9423b9d0f13651d8d83a8d0cbc4cb759e1a08b8b8cb6b6b53d4eccbfad273"
      url "https://github.com/beprajwal/lore/releases/download/v0.4.0/lore_#{version}_linux_amd64.tar.gz"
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
