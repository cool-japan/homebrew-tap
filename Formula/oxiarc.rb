class Oxiarc < Formula
  desc "Archiver for ZIP, TAR, LZH, 7z and other formats"
  homepage "https://github.com/cool-japan/oxiarc"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/cool-japan/oxiarc/releases/download/v0.4.3/oxiarc-0.4.3-aarch64-apple-darwin.tar.gz"
      sha256 "ab77e22de1c0799d9284a8cc0d187fcccc93545480003a53cf4e7f08800be5ea"
    end
    on_intel do
      url "https://github.com/cool-japan/oxiarc/releases/download/v0.4.3/oxiarc-0.4.3-x86_64-apple-darwin.tar.gz"
      sha256 "5072d1c90e6e9426ab9c19ee34665883ca25e882b8e4802b471858989e78f771"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cool-japan/oxiarc/releases/download/v0.4.3/oxiarc-0.4.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "25d1998ceed8511e15aa70f4aef33f3f9a21ebbc49d1c6544ed1cd1d2de5baf4"
    end
    on_intel do
      url "https://github.com/cool-japan/oxiarc/releases/download/v0.4.3/oxiarc-0.4.3-x86_64-unknown-linux-musl.tar.gz"
      sha256 "f0291cbb280c8f49ed67b62819e999cb79cbe43ade2ff40b699d753a67a84a81"
    end
  end

  # On an older Linux, Homebrew adds its own glibc and gcc to every formula. A static program needs neither.
  def add_global_deps_to_spec(_spec); end

  def install
    bin.install "oxiarc"
    man1.install Dir["man/*.1"]
    bash_completion.install "completions/oxiarc.bash" => "oxiarc"
    zsh_completion.install "completions/_oxiarc"
    fish_completion.install "completions/oxiarc.fish"
  end

  test do
    (testpath/"note.txt").write "from Homebrew\n"

    assert_match version.to_s, shell_output("#{bin}/oxiarc --version")
    %w[zip tar lzh tar.zst].each do |format|
      system bin/"oxiarc", "create", "note.#{format}", "note.txt"
      system bin/"oxiarc", "test", "note.#{format}"
      system bin/"oxiarc", "extract", "note.#{format}", "--output", format
      assert_equal "from Homebrew\n", (testpath/format/"note.txt").read
    end
  end
end
