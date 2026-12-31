class Oxiarc < Formula
  desc "Archiver for ZIP, TAR, LZH, 7z and other formats"
  homepage "https://github.com/cool-japan/oxiarc"
  url "https://static.crates.io/crates/oxiarc-cli/oxiarc-cli-0.4.3.crate"
  sha256 "7a4382189869ad4f7ef29bef9e440201c4a48049d3b6aad2f3a03ccaa7f05376"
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

    generate_completions_from_executable(bin/"oxiarc", "completion")
    system bin/"oxiarc", "man", buildpath/"man"
    man1.install Dir["man/*.1"]
  end

  test do
    (testpath/"note.txt").write "from Homebrew\n"

    assert_match version.to_s, shell_output("#{bin}/oxiarc --version")
    %w[zip tar lzh].each do |format|
      system bin/"oxiarc", "create", "note.#{format}", "note.txt"
      system bin/"oxiarc", "test", "note.#{format}"
      system bin/"oxiarc", "extract", "note.#{format}", "--output", format
      assert_equal "from Homebrew\n", (testpath/format/"note.txt").read
    end
  end
end
