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
    rebuild 1
    manifest_sha256 "dd2d36afd5089594a1f619464535d814c1c20985b18530d96c5414c169cd815a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ee62c433bb32cace4a9ef1d945d373a51ff664c3f3f022523cc4dd726f764bef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3312598c66a31e05deff1cee69f2c7d8c1aef621b5110aa6d49589c001d0e0d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a56165a4bcdf4b8c202c10f455893904d42561213a2162e79c3026bf46152521"
    sha256 cellar: :any,                 arm64_linux:       "b2397e07a3a7a94dc120b1fb26b807c838e724f5aeff5c4c6d5f81e04302d1b4"
    sha256 cellar: :any,                 x86_64_linux:      "ba9740f432f615aaddf0f4e50643cd6d953abe33eaaa1d33a177d1333e74f420"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdlint --version")
  end
end
