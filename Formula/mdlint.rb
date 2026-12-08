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
