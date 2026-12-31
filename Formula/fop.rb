class Fop < Formula
  desc "XSL-FO processor for PDF, PostScript, SVG, images and plain text"
  homepage "https://github.com/cool-japan/fop"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/cool-japan/fop/releases/download/v0.2.1/fop-0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "5faf908a021fa660b3dc3946ec52ed7cab5c36874023ec2e1f1ae7c1781cfc12"
    end
    on_intel do
      url "https://github.com/cool-japan/fop/releases/download/v0.2.1/fop-0.2.1-x86_64-apple-darwin.tar.gz"
      sha256 "19901494bac54ddf4b7e2141184b67fb9b65046c1dd461a7076c4616684e6661"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cool-japan/fop/releases/download/v0.2.1/fop-0.2.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "39d6e8d1282e6db60e0b6c820fe7b1426346db7269fb2c9fec033b64931efc2b"
    end
    on_intel do
      url "https://github.com/cool-japan/fop/releases/download/v0.2.1/fop-0.2.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "eed22caf8671f6a87594e69908e9abdcb528f3d42f7bfc080b0db17478d8fbd6"
    end
  end

  # On an older Linux, Homebrew adds its own glibc and gcc to every formula. A static program needs neither.
  def add_global_deps_to_spec(_spec); end

  def install
    bin.install "fop"
  end

  test do
    (testpath/"bill.xml").write "<bill><total>42.00</total></bill>\n"
    (testpath/"bill.xsl").write <<~XSL
      <xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                      xmlns:fo="http://www.w3.org/1999/XSL/Format">
        <xsl:template match="/bill">
          <fo:root>
            <fo:layout-master-set>
              <fo:simple-page-master master-name="page" page-width="210mm" page-height="297mm" margin="20mm">
                <fo:region-body/>
              </fo:simple-page-master>
            </fo:layout-master-set>
            <fo:page-sequence master-reference="page">
              <fo:flow flow-name="xsl-region-body">
                <fo:block>Total <xsl:value-of select="total"/> EUR</fo:block>
              </fo:flow>
            </fo:page-sequence>
          </fo:root>
        </xsl:template>
      </xsl:stylesheet>
    XSL

    assert_match version.to_s, shell_output("#{bin}/fop --version")
    system bin/"fop", "--xml", "bill.xml", "--xsl", "bill.xsl", "--pdf", "bill.pdf", "--validate"
    assert_equal "%PDF-", File.binread("bill.pdf", 5)
    assert_match "Total 42.00 EUR", shell_output("#{bin}/fop -q --xml bill.xml --xsl bill.xsl --txt -")
  end
end
