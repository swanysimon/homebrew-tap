class MiseBin < Formula
  desc "Polyglot runtime manager (asdf rust clone), installed from upstream binaries"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/releases/download/v2026.12.3/install.sh"
  sha256 "3a027e747fa1febff049b88fe28612cf058373deb1d7157a3ac9969e7baad36c"
  license "MIT"
  revision 1

  livecheck do
    url "https://github.com/jdx/mise"
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/swanysimon/tap"
    manifest_sha256 "20b626ad455f808e9cf61d16a628bdd33b08c022198565802313a798685eee49"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "6b3249329e451a95f1f96b61dae64a301bedaead6aa5d8b958f30bb3a9894adc"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "e96fa2083c9a114bc9caaa8cfa801ccd4897c4766a8c7882c7ca8efc1cdc8643"
  end

  conflicts_with "mise", because: "both install the same `mise` binary"

  def install
    # AIDEV: the script picks the right release asset per arch and checks it against
    # a checksum baked into this pinned script, so there is nothing to verify here.
    # It needs network access at build time, unlike a normal formula.
    ENV["MISE_INSTALL_PATH"] = bin/"mise"
    ENV["MISE_VERSION"] = "v#{version}"
    system "sh", "install.sh"

    lib.mkpath
    touch lib/".disable-self-update"
    (share/"fish/vendor_conf.d/mise-activate.fish").write <<~FISH
      if [ "$MISE_FISH_AUTO_ACTIVATE" != "0" ]
        #{opt_bin}/mise activate fish | source
      end
    FISH

    generate_completions_from_executable(bin/"mise", "completion")
  end

  def caveats
    "If you are using fish shell, mise will be activated for you automatically."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mise --version")

    (testpath/"mise.toml").write <<~TOML
      [tools]
      usage = "latest"
    TOML
    assert_match "usage", shell_output("#{bin}/mise ls")
  end
end
