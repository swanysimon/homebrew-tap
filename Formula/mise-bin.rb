class MiseBin < Formula
  desc "Polyglot runtime manager (asdf rust clone), installed from upstream binaries"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/releases/download/v2026.11.15/install.sh"
  sha256 "7ee83581d8662e5aaf1645472a50cb34dec2f835c9b8a5ed071c255995d11277"
  license "MIT"

  livecheck do
    url "https://github.com/jdx/mise"
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/swanysimon/tap"
    manifest_sha256 "b9c62ee2aae3a883ea3e82e9f26170baf8e24650a2df096c46810734a8cd72f1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "40d1578f91709778a3752955ce46beb5675ddaa5b5f2fb15ba8cffc01c4f88e1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "8057728cc2ebe1e28cfbf672a1ac9ed1d60cdf2d0b53f97a9d0e437a1fa85b9b"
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
