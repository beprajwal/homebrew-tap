cask "graze" do
  version "0.1.0"
  sha256 "c5300db002b85a0e68dcaeae960fa81dfee199480ae5c264a64954ddb3f7614d"

  url "https://github.com/beprajwal/graze/releases/download/v#{version}/graze-#{version}-macos-arm64.tar.xz"
  name "Graze"
  desc "A stupidly simple, no-nonsense, vimesque database client written in Blood"
  homepage "https://github.com/beprajwal/graze"

  depends_on arch: :arm64
  depends_on macos: ">= :sequoia"
  depends_on formula: "libpq"

  app "Graze.app"
  binary "#{appdir}/Graze.app/Contents/Resources/graze"

  zap :not_required
end
