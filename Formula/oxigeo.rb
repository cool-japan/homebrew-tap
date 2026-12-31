class Oxigeo < Formula
  desc "Tools for geospatial raster and vector files"
  homepage "https://github.com/cool-japan/oxigeo"
  url "https://static.crates.io/crates/oxigeo-cli/oxigeo-cli-0.2.4.crate"
  sha256 "62f81a0647096c991486a03a15a38a2a2f532d47143e0c9bd12d9a8166c4b38b"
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

    generate_completions_from_executable(bin/"oxigeo", "completions")
  end

  test do
    (testpath/"city.geojson").write <<~JSON
      {"type": "FeatureCollection", "features": [
        {"type": "Feature", "properties": {"name": "Tokyo"}, "geometry": {"type": "Point", "coordinates": [139.77, 35.68]}},
        {"type": "Feature", "properties": {"name": "Osaka"}, "geometry": {"type": "Point", "coordinates": [135.5, 34.69]}}
      ]}
    JSON

    assert_match version.to_s, shell_output("#{bin}/oxigeo --version")
    assert_match "139.77", shell_output("#{bin}/oxigeo info city.geojson --format json")
  end
end
