cask "graze" do
  version "0.1.1"
  sha256 "ce1e189b99a64d1e24c45e4f89c0b4c8d7f408ca2b4ebd773d4bf6660b40943f"

  url "https://github.com/beprajwal/graze/releases/download/v#{version}/graze-#{version}-macos-arm64.tar.xz"
  name "Graze"
  desc "A lightweight, fast and native database client written in Blood"
  homepage "https://github.com/beprajwal/graze"

  depends_on arch: :arm64
  depends_on macos: :sequoia
  depends_on formula: "libpq"

  app "Graze.app"
  binary "#{appdir}/Graze.app/Contents/Resources/graze"

  zap :not_required
end
