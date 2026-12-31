class Oxilean < Formula
  desc "Proof checker and theorem prover for Lean 4 files"
  homepage "https://github.com/cool-japan/oxilean"
  url "https://static.crates.io/crates/oxilean-cli/oxilean-cli-0.1.8.crate"
  sha256 "4d892d2fe2d69a159791e568d7a0050b19a99d96403de1f838eb748df1b7ba75"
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
    (testpath/"good.lean").write "theorem fine (p : Prop) (hp : p) : p := hp\n"
    (testpath/"bad.lean").write "theorem wrong (p q : Prop) (hp : p) : q := hp\n"

    assert_match version.to_s, shell_output("#{bin}/oxilean --version")
    assert_match "successfully", shell_output("#{bin}/oxilean check good.lean")
    assert_match "error", shell_output("#{bin}/oxilean check bad.lean 2>&1", 1)
  end
end
