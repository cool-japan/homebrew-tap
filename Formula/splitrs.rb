class Splitrs < Formula
  desc "Refactoring tool that splits large Rust files into modules"
  homepage "https://github.com/cool-japan/splitrs"
  url "https://static.crates.io/crates/splitrs/splitrs-0.3.5.crate"
  sha256 "c7c91cace413c60dda70d7f42d888d36bfebc4fe1fbba8dd2b4e3034cba45868"
  license "Apache-2.0"

  # Not "rust": it would come before the cargo of a rustup that is already there, and it needs LLVM.
  depends_on "rustup" => :build

  deny_network_access!

  def fetch
    # A fixed toolchain, in the home directory of the build, which is deleted afterwards
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "1.95.0"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"shape.rs").write <<~RUST
      pub struct Shape {
          pub side: f64,
      }

      impl Shape {
          pub fn area(&self) -> f64 {
              self.side * self.side
          }
      }

      pub fn twice(x: f64) -> f64 {
          x * 2.0
      }
    RUST

    assert_match version.to_s, shell_output("#{bin}/splitrs --version")
    system bin/"splitrs", "--input", "shape.rs", "--output", "shape"
    assert_match "pub struct Shape", (testpath/"shape/types.rs").read
    assert_match "pub fn twice", (testpath/"shape/functions.rs").read
  end
end
