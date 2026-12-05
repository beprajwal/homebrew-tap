# Generated from a complete published Lore release.
cask "lore" do
  version "0.5.0"

  on_macos do
    on_arm do
      sha256 "6e7d9b041d7bfb391cf911b10d5d4077f3ad8684089f127af626e0c1590113b3"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.0/lore_#{version}_darwin_arm64.tar.gz"
    end
    on_intel do
      sha256 "a0166161cd9cc0aa5ec8f614a15b38bf134e4d9aa3955ae85a780b79d3254be2"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.0/lore_#{version}_darwin_amd64.tar.gz"
    end
  end

  on_linux do
    on_arm do
      sha256 "ea92068c901c8482ee8ed19f2ce3b59aa438f6a9a4f9753ab3fdf278f9ac6071"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.0/lore_#{version}_linux_arm64.tar.gz"
    end
    on_intel do
      sha256 "265ba5f9dcd1efeb8556b2cf7640341dd400446b254b6f7660afb9824984223d"
      url "https://github.com/beprajwal/lore/releases/download/v0.5.0/lore_#{version}_linux_amd64.tar.gz"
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
