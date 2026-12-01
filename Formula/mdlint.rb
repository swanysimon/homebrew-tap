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

  bottle do
    root_url "https://ghcr.io/v2/swanysimon/tap"
    manifest_sha256 "f18fb6e6fbe14296f48c214cef6cadf8835c962aeb6d3850302ca454ffc52e62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "0037cb74cdb6885f4c2edcd933be7b8ca9b1cda663da8839c7d4e04ba885d800"
    sha256 cellar: :any,                 x86_64_linux: "3c8689b25abd289217d99bf8bd17c7aeb9c4934a7af381642feffb7e82c83ebf"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdlint --version")
  end
end
