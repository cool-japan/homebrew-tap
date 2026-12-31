class Fop < Formula
  desc "XSL-FO processor for PDF, PostScript, SVG, images and plain text"
  homepage "https://github.com/cool-japan/fop"
  url "https://static.crates.io/crates/fop-cli/fop-cli-0.2.1.crate"
  sha256 "4f8985a79c8ae3fd53b7c8a135f4be8a5f3aa0801d8e1170d9567150f5234b27"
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
