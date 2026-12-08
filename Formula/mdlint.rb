class Mdlint < Formula
  desc "Fast, opinionated Markdown formatter and linter"
  homepage "https://github.com/swanysimon/mdlint"
  url "https://github.com/swanysimon/mdlint/archive/refs/tags/v0.4.3.tar.gz"
  sha256 "f56930c32c42d00d8ed78c3e9fd54e89f2cb002ae1ddb34627692651503ebe00"
  license "Unlicense"
  revision 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/swanysimon/tap"
    manifest_sha256 "da16e0836d417ac705fc8eb8f95e990185c90f07ef392f9d7fa2c66eac608006"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b3e132d2bbf2cd5b5ab317b56e7a73f38d5c36e72b67d774269ae28e30783d3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fdee2cd7f92d44e3d9dd20ab33a83de68468e0cb3819f58c72c03dbe1cdb92b4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6fadc1a33ff4c52fb413481524c69660acbf679d25bd21be519d7b38502e0b26"
    sha256 cellar: :any_skip_relocation, tahoe:             "eb8c8c1bde4aad7647d311a268242dbf2321dbc5cfd719c4bc341badd61f0ecd"
    sha256 cellar: :any_skip_relocation, sequoia:           "746f8c336f9002bf471a4edd6624ea9a8599b15eeeafe238fa5826f173e15f0f"
    sha256 cellar: :any,                 arm64_linux:       "f7ea05f17b2297038536ae06f94c4b4b45e58e3a5997762852f59f93ae080a8f"
    sha256 cellar: :any,                 x86_64_linux:      "8a985c6952430131a2bbb7f4facc1b8c09176af231f91e1a2441f135dfe88e0d"
  end

  on_macos do
    on_arm do
      depends_on "rust" => :build
    end

    # AIDEV: homebrew-core has no Intel macOS bottle for rust, so brew test-bot skips any
    # formula that depends on it there. Build with the upstream toolchain instead. Bump these
    # by hand: brew bump only updates the formula's url.
    on_intel do
      resource "rustc" do
        url "https://static.rust-lang.org/dist/rustc-1.100.1-x86_64-apple-darwin.tar.xz"
        sha256 "443b5a764d1d9ab3ccd3b21d21a9fb24068efa5165eb6e202c6b53277b50db7b"
      end

      resource "cargo" do
        url "https://static.rust-lang.org/dist/cargo-1.100.1-x86_64-apple-darwin.tar.xz"
        sha256 "fdca44fb047b4a105cdf507c5698fa880990d7130edeb7ba21dcf017c4c560ba"
      end

      resource "rust-std" do
        url "https://static.rust-lang.org/dist/rust-std-1.100.1-x86_64-apple-darwin.tar.xz"
        sha256 "c3e882195d02fc6af0444a67e2929431f041d867ca1018a853acb61052108c4c"
      end
    end
  end

  on_linux do
    depends_on "rust" => :build
  end

  def install
    if OS.mac? && Hardware::CPU.intel?
      toolchain = buildpath/"rust-toolchain"
      %w[rustc cargo rust-std].each do |component|
        resource(component).stage do
          system "./install.sh", "--prefix=#{toolchain}", "--disable-ldconfig"
        end
      end
      ENV.prepend_path "PATH", toolchain/"bin"
    end

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdlint --version")
  end
end
