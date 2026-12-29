class GrazeLinux < Formula
  desc "A lightweight, fast and native database client written in Blood"
  homepage "https://github.com/beprajwal/graze"
  url "https://github.com/beprajwal/graze/releases/download/v0.1.1/graze-0.1.1-linux-x86_64.tar.xz"
  version "0.1.1"
  sha256 "ddb2dc92c7f1e6fcc57a177e00c084ae4c9495d33c77018e158f3f22fffe5c28"
  license :cannot_represent

  depends_on arch: :x86_64
  depends_on :linux
  depends_on "libpq"
  depends_on "sqlite"

  resource "wgpu-native" do
    url "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip"
    sha256 "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a"
  end

  def install
    libexec.install Dir["*"], ".build"
    resource("wgpu-native").stage do
      (libexec/".build").install "lib/libwgpu_native.so"
    end
    (bin/"graze").write_env_script libexec/"graze",
                         LD_LIBRARY_PATH: "#{libexec}/.build:#{Formula["libpq"].opt_lib}:#{Formula["sqlite"].opt_lib}"
  end

  def caveats
    "The native window needs a Vulkan driver, X11 or Wayland, HarfBuzz, Fontconfig, FreeType and xkbcommon."
  end

  test do
    ENV["GRAZE_HOME"] = testpath/"workspace"
    assert_match "Graze #{version}", shell_output("#{bin}/graze --version")
    assert_equal [], JSON.parse(shell_output("#{bin}/graze list"))["connections"]
  end
end
