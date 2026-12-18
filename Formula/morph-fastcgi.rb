class MorphFastcgi < Formula
  desc "FastCGI backend, Web console and Canvas relay for Morph"
  homepage "https://github.com/oxUnd/morph"
  url "https://github.com/oxUnd/morph/archive/dec4fa7711e0c7702c2ecbb179813b722d88ebd6.tar.gz"
  version "0.5.3.2"
  sha256 "d43017d5081badbb6a5a5efa0c20313f02675745fbc50be5274601d7f67bd630"
  license :cannot_represent

  depends_on "cmake" => :build
  depends_on "pkg-config" => :build
  depends_on "cairo"
  depends_on "curl"
  depends_on "fcgi"
  depends_on "ffmpeg"
  depends_on "freetype"
  depends_on "gettext"
  depends_on "glib"
  depends_on "harfbuzz"
  depends_on "libuv"
  depends_on "libxml2"
  depends_on :macos
  depends_on "nginx"
  depends_on "node@24"
  depends_on "pango"
  depends_on "python@3.14"
  depends_on "readline"
  depends_on "sqlite"
  depends_on "vips"
  depends_on "webp"

  resource "mathjax-c" do
    url "https://github.com/oxUnd/mathjax-c/archive/ea692adccc0eb56ac53261c5880d93094d22e43e.tar.gz"
    sha256 "e838ebb0766a8544dce359842bc529723ed0a41fd10b9df40b916a11d8ab3f90"
  end

  resource "morph-markdown" do
    url "https://github.com/oxUnd/morph-markdown/archive/ba72882ac8671be2a5fd91db89605b561d879954.tar.gz"
    sha256 "6c39f64efee28d871006360e00b20501ec6ab376ee784e102d2db8bcd42a067a"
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
        revision: "54273016f9e4414cfc1672935703f24fd19e4835"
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
                    "-DBUILD_TESTS=OFF", "-DBUILD_FASTCGI=ON",
                    "-DCURL_ROOT=#{formula_opt_prefix("curl")}",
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
    system "cmake", "--build", "build", "--target", "morph-fastcgi", "morph-js-runner"

    ENV.prepend_path "PATH", formula_opt_bin("node@24")
    cd "web" do
      system "npm", "ci", "--ignore-scripts", "--no-audit", "--no-fund"
      system "npm", "run", "build"
    end

    # Keep the runner and all executable-relative data private to this keg.
    (libexec/"bin").install "build/bin/morph-fastcgi", "build/bin/morph-js-runner"
    (libexec/"share").install "build/share/morph"
    (libexec/"share/morph").install fetchcontent_dir/"nbase/LICENSE" => "LICENSE.nbase"
    libexec.install "web/dist" => "web"
    libexec.install "web/relay-dist", "web/deploy/nginx.conf"
    libexec.install_symlink etc/"nginx/mime.types"
    (libexec/"bin/node").make_relative_symlink formula_opt_bin("node@24")/"node"
    (libexec/"bin/nginx").make_relative_symlink formula_opt_bin("nginx")/"nginx"
    inreplace libexec/"nginx.conf", "/etc/nginx/", "#{etc}/nginx/"
    inreplace "scripts/morph-web.py", "#!/usr/bin/env python3", "#!#{formula_opt_bin("python@3.14")}/python3.14"
    libexec.install "scripts/morph_web_ports.py"
    libexec.install "scripts/morph_config_env.py"
    libexec.install "scripts/morph-web.py" => "morph-web"
    bin.install_symlink libexec/"bin/morph-fastcgi", libexec/"morph-web"
  end

  def caveats
    <<~EOS
      Run morph-web start and open the reported URL (normally http://127.0.0.1:38271).
      Use morph-web status or morph-web stop to manage the local service.
      Configuration and data live under ~/.morph/web.
      The morph-fastcgi executable speaks FastCGI, not HTTP.
    EOS
  end

  test do
    assert_path_exists libexec/"morph_web_ports.py"
    assert_path_exists libexec/"morph_config_env.py"
    assert_path_exists libexec/"bin/morph-js-runner"
    assert_path_exists libexec/"share/morph/tiktoken/o200k_base.tiktoken"
    assert_path_exists libexec/"share/morph/skills/morph-usage/SKILL.md"
    assert_path_exists libexec/"web/index.html"
    assert_path_exists libexec/"relay-dist/morph-canvas.cjs"
    assert_match "fastcgi stopped", shell_output("#{bin}/morph-web status", 1)
    port = free_port
    ENV["MORPH_WEB_PORT"] = port.to_s
    # The relay must find a different port without disturbing the Web address.
    ENV["MORPH_CANVAS_PORT"] = port.to_s
    begin
      assert_match "127.0.0.1:#{port} healthy", shell_output("#{bin}/morph-web start")
      assert_match "healthy", shell_output("#{bin}/morph-web status")
      assert_match "Morph", shell_output("curl -fsS http://127.0.0.1:#{port}/")
      assert_path_exists testpath/".morph/web/log/fastcgi.log"
    ensure
      system bin/"morph-web", "stop"
    end
  end
end
