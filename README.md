# COOLJAPAN tap for Homebrew

Command-line programs of the [COOLJAPAN](https://cooljapan.tech/) ecosystem, for macOS with Apple silicon and for Linux:

```bash
brew install cool-japan/tap/oxixml
```

| Formula | What it is | Command |
|---|---|---|
| [`oxixml`](https://github.com/cool-japan/oxixml) | toolkit for XML and RDF: format, lint, validate, XSLT, XPath and XQuery, Canonical XML, SPARQL, SVG | `oxixml` |
| [`fop`](https://github.com/cool-japan/fop) | XSL-FO processor for PDF, PostScript, SVG, PNG, JPEG and plain text | `fop` |
| [`oxiarc`](https://github.com/cool-japan/oxiarc) | archiver: ZIP, TAR, LZH, gzip, xz, zstd, Brotli and others; reads 7z, CAB and ISO 9660, too | `oxiarc` |
| [`oxigeo`](https://github.com/cool-japan/oxigeo) | geospatial files: inspect, convert, cut, warp and merge rasters and vectors | `oxigeo` |
| [`oxilean`](https://github.com/cool-japan/oxilean) | proof checker and theorem prover for Lean 4 files, with a language server | `oxilean` |
| [`oxiz`](https://github.com/cool-japan/oxiz) | SMT solver for problems in SMT-LIB 2 | `oxiz` |
| [`splitrs`](https://github.com/cool-japan/splitrs) | splits large Rust files into modules | `splitrs` |

All of them are written in Rust and need no other library on your computer.

## Good to know

- **The full name matters for `fop`.** `brew install fop` is Apache FOP, another program with the same name. Homebrew cannot
  have both at the same time: `brew uninstall fop` first.
- **The programs are compiled on your computer**, which takes three to ten minutes each. The source comes from [crates.io](https://crates.io), with the
  exact versions of all dependencies (`Cargo.lock`).
- **You need no Rust for that, and your own `cargo` and `rustc` stay in charge.** The compiler is loaded for the build and deleted afterwards. What stays
  is Homebrew's `rustup` (13 MB). It works with the toolchains that you have; only `rustup self update` is not in it, because Homebrew updates it.
- Installing by the full name trusts that one formula, not the whole tap. For the short name, run `brew tap cool-japan/tap` and
  `brew trust cool-japan/tap`.

`brew upgrade` brings new versions, `brew uninstall oxixml` removes a program. Each formula is tested on Linux (ARM); `oxiarc`, `oxixml` and
`splitrs` are tested on macOS with Apple silicon, too.

## Problems

Please report problems with a program in its own repository, and problems with the installation
[here](https://github.com/cool-japan/homebrew-tap/issues).

## For maintainers

A formula follows the crate of its program on crates.io. After a release:

```bash
python3 scripts/bump.py            # all formulas; or: python3 scripts/bump.py oxixml
```

It writes the newest version and its checksum into the formula. Then install and test it in a fresh container, commit and push:

```bash
sh scripts/check.sh oxixml
```

## License

Apache License, Version 2.0; see [LICENSE](LICENSE). It covers the files of this repository; each program has its own.

Copyright 2026 COOLJAPAN OU (Team KitaSan)
