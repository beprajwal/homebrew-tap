cask "graze" do
  version "0.1.2"
  sha256 "40023611929e2c83372766850b20678ead76b9c8ae80284e2900abfac4bd04ec"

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
