class MiseBin < Formula
  desc "Polyglot runtime manager (asdf rust clone), installed from upstream binaries"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/releases/download/v2026.12.5/install.sh"
  sha256 "ea8c7ff9b4c75d23d8818d4ef53486f701d3a1b7cc11b0713c12bc1361602d55"
  license "MIT"

  livecheck do
    url "https://github.com/jdx/mise"
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/swanysimon/tap"
    manifest_sha256 "4dde2ff3ecfd4287eba636e3178892663ce76c5e26d6fd4fc296af37652a1379"
    sha256                               arm64_golden_gate: "1b878756bdf5ad7a7c5fde1898e96f964b58f9603611374f47e663b83b260633"
    sha256                               arm64_tahoe:       "f352187d3ba34e325ef1ede54597e0020bdf49ea933937be50057338e90116fe"
    sha256                               arm64_sequoia:     "149a7c3bab99b16f7c7410155e03b564e272117153e9580e79fee9442d972034"
    sha256 cellar: :any_skip_relocation, tahoe:             "d1a8e11d8aae5c79843b1752244c24c2438199a432928b388fa9e6ee05103043"
    sha256 cellar: :any_skip_relocation, sequoia:           "ff56c8c9fb32f1c40879b06129e20cce7ff8087666584e29c7fa7677c7ba1e55"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "644749f79ae4881913fab50cbe388a49937a9cf0681fb9e2984cc39cf1da9df4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5dcd115214a669ec77e89453652f58269d0b5fa39549e1c32fed225a2d9ca941"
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
