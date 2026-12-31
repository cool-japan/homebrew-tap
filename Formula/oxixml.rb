class Oxixml < Formula
  desc "Toolkit for XML and RDF documents"
  homepage "https://github.com/cool-japan/oxixml"
  url "https://static.crates.io/crates/oxixml-cli/oxixml-cli-0.2.1.crate"
  sha256 "100ddf391f2f83f2daee8da32f943249e1a230bc07fbe1c66643f0f5942c6bde"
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
    (testpath/"in.xml").write "<list><item n='2'>b</item><item n='1'>a</item></list>\n"
    (testpath/"sort.xsl").write <<~XSL
      <xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
        <xsl:output method="text"/>
        <xsl:template match="/list">
          <xsl:for-each select="item"><xsl:sort select="@n"/><xsl:value-of select="."/></xsl:for-each>
        </xsl:template>
      </xsl:stylesheet>
    XSL
    (testpath/"broken.xml").write "<list>"

    assert_match version.to_s, shell_output("#{bin}/oxixml --version")
    assert_equal "ab", shell_output("#{bin}/oxixml transform --xsl sort.xsl in.xml").strip
    assert_equal '<list><item n="2">b</item><item n="1">a</item></list>',
                 shell_output("#{bin}/oxixml canon --algorithm c14n in.xml").strip
    shell_output("#{bin}/oxixml lint broken.xml 2>&1", 3)
  end
end
