class Morph < Formula
  desc "Terminal-native multimodal AI agent written in pure C"
  homepage "https://github.com/oxUnd/morph"
  url "https://github.com/oxUnd/morph/archive/ad456c0da544c22102172e65f5084e10cb8c3845.tar.gz"
  version "0.5.2"
  sha256 "626690758faeb84e3aace27182e832cae1d511ea28cce03ed8a86f4bb90ceea4"
  license :cannot_represent
  revision 1

  depends_on "cmake" => :build
  depends_on "pkg-config" => :build
  depends_on "cairo"
  depends_on "curl"
  depends_on "freetype"
  depends_on "gettext"
  depends_on "glib"
  depends_on "harfbuzz"
  depends_on "libuv"
  depends_on "libxml2"
  depends_on "morph-editor"
  depends_on "mpv"
  depends_on "pango"
  depends_on "readline"
  depends_on "sqlite"
  depends_on "vips"
  depends_on "webp"

  resource "mathjax-c" do
    url "https://github.com/oxUnd/mathjax-c/archive/ea692adccc0eb56ac53261c5880d93094d22e43e.tar.gz"
    sha256 "e838ebb0766a8544dce359842bc529723ed0a41fd10b9df40b916a11d8ab3f90"
  end

  resource "morph-markdown" do
    url "https://github.com/oxUnd/morph-markdown/archive/785ad7fa38c7d61b0f8b41f1a9a9bc5ea6e213ea.tar.gz"
    sha256 "22898429c6d88c3af825eb24001a91f01270e930f09dbd71012bfa69926f1852"
  end

  resource "libunibreak" do
    url "https://github.com/adah1972/libunibreak/archive/32555542453f59101356ecbb8686f5e198f92b62.tar.gz"
    sha256 "296ee3570596aba4f24b5abf42a3be139f7f8a61f4cc953c2602e26bda7305cb"
  end

  resource "nbase" do
    url "https://codeberg.org/oxund/nothing.git",
        revision: "93e57eeb4855b262f5f5f1c702570c2d55972504"
  end

  resource "nothing-orm" do
    url "https://codeberg.org/oxund/nothing-orm.git",
        revision: "46115ce4b1cae9e1a9b68f52b1f8ebd85c4779a3"
  end

  resource "nothing-tui" do
    url "https://codeberg.org/oxund/nothing-tui.git",
        revision: "9f39b296d40a9a3de058cc7b8303c5732ce77377"
  end

  resource "quickjs" do
    url "https://bellard.org/quickjs/quickjs-2026-06-04.tar.xz"
    sha256 "b376e839b322978313d929fd20663b11ba58b75df5a46c126dd19ea2fa70ad2a"
  end

  resource "wasm3" do
    url "https://github.com/wasm3/wasm3/archive/refs/tags/v0.5.0.tar.gz"
    sha256 "b778dd72ee2251f4fe9e2666ee3fe1c26f06f517c3ffce572416db067546536c"
  end

  resource "blake3" do
    url "https://github.com/BLAKE3-team/BLAKE3/archive/refs/tags/1.8.5.tar.gz"
    sha256 "220bd81286e2a0585beac66d41ac3f4c2c33ae8a4e339fc88cf22d5e00514fe9"
  end

  resource "tree-sitter" do
    url "https://github.com/tree-sitter/tree-sitter/archive/refs/tags/v0.25.10.tar.gz"
    sha256 "ad5040537537012b16ef6e1210a572b927c7cdc2b99d1ee88d44a7dcdc3ff44c"
  end

  resource "tree-sitter-bash" do
    url "https://github.com/tree-sitter/tree-sitter-bash/archive/refs/tags/v0.25.1.tar.gz"
    sha256 "2e785a761225b6c433410ef9c7b63cfb0a4e83a35a19e0f2aec140b42c06b52d"
  end

  resource "cmark-gfm" do
    url "https://github.com/github/cmark-gfm/archive/refs/tags/0.29.0.gfm.13.tar.gz"
    sha256 "5abc61798ebd9de5660bc076443c07abad2b8d15dbc11094a3a79644b8ad243a"
  end

  def install
    resource("mathjax-c").stage buildpath/"vendor/mathjax-c"

    fetchcontent_dir = buildpath/"homebrew-fetchcontent"
    %w[
      quickjs wasm3 blake3 tree-sitter tree-sitter-bash cmark-gfm libunibreak
      morph-markdown nbase nothing-orm nothing-tui
    ].each do |name|
      resource(name).stage fetchcontent_dir/name
    end

    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_TESTS=OFF",
                    "-DFETCHCONTENT_SOURCE_DIR_QUICKJS=#{fetchcontent_dir}/quickjs",
                    "-DFETCHCONTENT_SOURCE_DIR_WASM3=#{fetchcontent_dir}/wasm3",
                    "-DFETCHCONTENT_SOURCE_DIR_BLAKE3=#{fetchcontent_dir}/blake3",
                    "-DFETCHCONTENT_SOURCE_DIR_TREE_SITTER=#{fetchcontent_dir}/tree-sitter",
                    "-DFETCHCONTENT_SOURCE_DIR_TREE_SITTER_BASH=#{fetchcontent_dir}/tree-sitter-bash",
                    "-DFETCHCONTENT_SOURCE_DIR_CMARK-GFM=#{fetchcontent_dir}/cmark-gfm",
                    "-DFETCHCONTENT_SOURCE_DIR_MORPH_MARKDOWN=#{fetchcontent_dir}/morph-markdown",
                    "-DFETCHCONTENT_SOURCE_DIR_NBASE=#{fetchcontent_dir}/nbase",
                    "-DFETCHCONTENT_SOURCE_DIR_NOTHING_ORM=#{fetchcontent_dir}/nothing-orm",
                    "-DFETCHCONTENT_SOURCE_DIR_NOTHING_TUI=#{fetchcontent_dir}/nothing-tui",
                    "-DNT_UNIBREAK_SOURCE_DIR=#{fetchcontent_dir}/libunibreak",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install fetchcontent_dir/"nbase/LICENSE" => "LICENSE.nbase"
    pkgshare.install fetchcontent_dir/"libunibreak/LICENCE" => "LICENSE.libunibreak"

    rm bin/"cmark-gfm"
    rm_r include
    rm_r lib
    rm_r share/"man"
  end

  test do
    assert_match "0.5.2", shell_output("#{bin}/morph --version")
    assert_path_exists bin/"morph-js-runner"
    assert_path_exists pkgshare/"LICENSE.nbase"
    assert_path_exists pkgshare/"morph-logo.png"
    assert_path_exists pkgshare/"share/share.css"
    assert_path_exists pkgshare/"share/share.js"
    assert_path_exists pkgshare/"fonts/STIXTwoMath-Regular.ttf"
    assert_path_exists pkgshare/"tiktoken/o200k_base.tiktoken"
    assert_path_exists pkgshare/"skills/morph-usage/SKILL.md"
    assert_path_exists pkgshare/"scripts/macos_mcp_adapter.py"
    assert_match "max_wait_ms = 600000", (pkgshare/"morph.txt").read
    assert_match "max_wait_ms = 600000", (pkgshare/"skills/morph-usage/references/configuration.md").read
  end
end
