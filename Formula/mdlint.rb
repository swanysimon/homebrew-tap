class Mdlint < Formula
  desc "Fast, opinionated Markdown formatter and linter"
  homepage "https://github.com/swanysimon/mdlint"
  url "https://github.com/swanysimon/mdlint/archive/refs/tags/v0.4.3.tar.gz"
  sha256 "f56930c32c42d00d8ed78c3e9fd54e89f2cb002ae1ddb34627692651503ebe00"
  license "Unlicense"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdlint --version")
  end
end
