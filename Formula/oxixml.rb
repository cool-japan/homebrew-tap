class Oxixml < Formula
  desc "Toolkit for XML and RDF documents"
  homepage "https://github.com/cool-japan/oxixml"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/cool-japan/oxixml/releases/download/v0.2.1/oxixml-0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "2e83a41ab960423362e39ededfe3637b4dfdf73ee06c2b4bd3646a1d78179bcc"
    end
    on_intel do
      url "https://github.com/cool-japan/oxixml/releases/download/v0.2.1/oxixml-0.2.1-x86_64-apple-darwin.tar.gz"
      sha256 "30b8381c60eec4caa44d197d1a776e1c1a0f0e30dfd42ee6491d5fb5a302a6e2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cool-japan/oxixml/releases/download/v0.2.1/oxixml-0.2.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "0029b5b1fad3e3ee9d32e4d97bc710ec89539cbf80259506f0ea4a6e2c241bdb"
    end
    on_intel do
      url "https://github.com/cool-japan/oxixml/releases/download/v0.2.1/oxixml-0.2.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "53d6191ff7fd3509150a23fe929958fa0a6dee86ee5b0445090cd96eff760335"
    end
  end

  # On an older Linux, Homebrew adds its own glibc and gcc to every formula. A static program needs neither.
  def add_global_deps_to_spec(_spec); end

  def install
    bin.install "oxixml"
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
