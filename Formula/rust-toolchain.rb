class RustToolchain < Formula
  desc "Upstream's prebuilt Rust compiler, standard library and Cargo"
  homepage "https://www.rust-lang.org/"
  version "1.100.1"
  license any_of: ["Apache-2.0", "MIT"]

  livecheck do
    url "https://static.rust-lang.org/dist/channel-rust-stable.toml"
    regex(/^\[pkg\.rust\]\nversion = "(\d+(?:\.\d+)+)/m)
  end

  # AIDEV: upstream's prebuilt release tarballs, so formulae can build with Rust on Intel macOS,
  # where homebrew-core's rust has no bottle. Use it as a build dependency there. brew bump can't
  # update a url per platform, so autobump.yml's rust-toolchain job does it.
  on_macos do
    on_arm do
      url "https://static.rust-lang.org/dist/rust-1.100.1-aarch64-apple-darwin.tar.xz"
      sha256 "d3ef86b9c27587497485824d8d485146c6759041c6f343e81f962213b3ea6752"
    end
    on_intel do
      url "https://static.rust-lang.org/dist/rust-1.100.1-x86_64-apple-darwin.tar.xz"
      sha256 "fcc73fde72f0b89120cf4a163cd0632da8c1b244a962af74c37ae7c330180de4"
    end
  end
  on_linux do
    on_arm do
      url "https://static.rust-lang.org/dist/rust-1.100.1-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "480fe52727ce7372f0b2597c24e462bb3f25d1dc534a05c3e003cf7254e69153"
    end
    on_intel do
      url "https://static.rust-lang.org/dist/rust-1.100.1-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "cf0d1dc00dbccc0bc63ec0bdb3da8bafe3e969cb3fbfa36dc5e6205467a50fea"
    end
  end

  keg_only "it conflicts with the rust and rustup formulae"

  def install
    # the tarball also has docs, clippy, rustfmt, rust-analyzer and LLVM tools; building needs none
    components = (buildpath/"components").read.split.grep(/\A(?:rustc|cargo|rust-std-.+)\z/)
    system "./install.sh", "--prefix=#{prefix}", "--components=#{components.join(",")}", "--disable-ldconfig"
    # cargo's bash completion and a JSON schema; brew would move them out of the keg into the shared etc
    rm_r prefix/"etc"
  end

  test do
    (testpath/"hello.rs").write <<~RUST
      fn main() {
          println!("Hello, world!");
      }
    RUST
    system bin/"rustc", "hello.rs"
    assert_equal "Hello, world!\n", shell_output("./hello")

    system bin/"cargo", "new", "hello_cargo", "--bin"
    cd "hello_cargo" do
      assert_match "Hello, world!", shell_output("#{bin}/cargo run")
    end
  end
end
