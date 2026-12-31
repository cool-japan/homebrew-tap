class Oxiz < Formula
  desc "SMT solver for problems in SMT-LIB 2"
  homepage "https://github.com/cool-japan/oxiz"
  url "https://static.crates.io/crates/oxiz-cli/oxiz-cli-0.3.4.crate"
  sha256 "6f43f7a1b97fee68b0c4e5cf4877698a88ddcd888cb53de43386f70901ab8eb6"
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

    generate_completions_from_executable(bin/"oxiz", "--completions")
  end

  test do
    (testpath/"sum.smt2").write <<~SMT
      (set-logic QF_LIA)
      (declare-const x Int)
      (declare-const y Int)
      (assert (= (+ x y) 10))
      (assert (= (- x y) 4))
      (check-sat)
      (get-value (x y))
      (assert (> y x))
      (check-sat)
    SMT

    assert_match version.to_s, shell_output("#{bin}/oxiz --version")
    assert_equal "sat ((x 7) (y 3)) unsat", shell_output("#{bin}/oxiz sum.smt2").split.join(" ")
  end
end
