class MiseWithIntel < Formula
  desc "Polyglot runtime manager (asdf rust clone), with Intel macOS bottles"
  homepage "https://mise.jdx.dev/"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # AIDEV: upstream's prebuilt release tarballs, because homebrew-core's from-source build needs
  # llvm and rust, which have no Intel macOS bottles. Linux uses the static musl builds so the
  # binary doesn't depend on the host's glibc.
  on_macos do
    on_arm do
      url "https://github.com/jdx/mise/releases/download/v2026.12.4/mise-v2026.12.4-macos-arm64.tar.gz"
      sha256 "d2bd2ce93a69419d4e7ef6221549e5da7cde8ccb1a3d77dcef752250a9283b64"
    end
    on_intel do
      url "https://github.com/jdx/mise/releases/download/v2026.12.4/mise-v2026.12.4-macos-x64.tar.gz"
      sha256 "b1d07090341d6adc2cd43b3788cd7181fa776cd0c6bef0278a95f8ad57cc15a3"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/jdx/mise/releases/download/v2026.12.4/mise-v2026.12.4-linux-arm64-musl.tar.gz"
      sha256 "8154706d830c133a71375fafa69b59ff688604d32106ad4aa1a1882f02ce99a1"
    end
    on_intel do
      url "https://github.com/jdx/mise/releases/download/v2026.12.4/mise-v2026.12.4-linux-x64-musl.tar.gz"
      sha256 "d4134d27d37c3d8dff6a366a4ddb0eabe0e1528c4426dd8158e23153aff88467"
    end
  end

  conflicts_with "mise", because: "both install the same `mise` binary"

  def install
    bin.install "bin/mise"
    man1.install "man/man1/mise.1"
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
