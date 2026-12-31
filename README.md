# COOLJAPAN tap for Homebrew

Command-line programs of the [COOLJAPAN](https://cooljapan.tech/) ecosystem, for macOS and Linux:

```bash
brew install cool-japan/tap/oxixml
```

| Formula | What it is | Installation |
|---|---|---|
| [`oxixml`](https://github.com/cool-japan/oxixml) | toolkit for XML and RDF: format, lint, validate, XSLT, XPath and XQuery, Canonical XML, SPARQL, SVG | finished program |
| [`fop`](https://github.com/cool-japan/fop) | XSL-FO processor for PDF, PostScript, SVG, PNG, JPEG and plain text | finished program |
| [`oxiarc`](https://github.com/cool-japan/oxiarc) | archiver: ZIP, TAR, LZH, gzip, xz, zstd, Brotli and others; reads 7z, CAB and ISO 9660, too | finished program |
| [`oxigeo`](https://github.com/cool-japan/oxigeo) | geospatial files: inspect, convert, cut, warp and merge rasters and vectors | compiled |
| [`oxilean`](https://github.com/cool-japan/oxilean) | proof checker and theorem prover for Lean 4 files, with a language server | compiled |
| [`oxiz`](https://github.com/cool-japan/oxiz) | SMT solver for problems in SMT-LIB 2 | compiled |
| [`splitrs`](https://github.com/cool-japan/splitrs) | splits large Rust files into modules | compiled |

The command has the name of the formula. All of the programs are written in Rust and need no other library on your computer.

## Good to know

- **The full name matters for `fop`.** `brew install fop` is Apache FOP, another program with the same name. Homebrew cannot
  have both at the same time: `brew uninstall fop` first.
- **`oxixml`, `fop` and `oxiarc` are finished programs.** They install in seconds, with no dependency, on Macs with Apple silicon or Intel
  processors and on Linux for ARM and x86-64. The programs for Linux are static: they use no library of your distribution, and none of Homebrew.
  With large files they take up to 1.4 times as long as a program that is compiled for your system, for Canonical XML 1.8 times (measured on ARM).
  `cargo install oxixml-cli`, `cargo install fop-cli` or `cargo install oxiarc-cli` gives you a program that is compiled for your system.
  Homebrew itself [asks for a C compiler](https://docs.brew.sh/Homebrew-on-Linux#requirements) on Linux. Without one, take the archive from the release page of
  [OxiXML](https://github.com/cool-japan/oxixml/releases), [FOP](https://github.com/cool-japan/fop/releases) or
  [OxiArc](https://github.com/cool-japan/oxiarc/releases): the program in it runs as it is.
- **The others are compiled on your computer**, which takes three to ten minutes, for `oxiz` and `oxigeo` longer. The source comes from [crates.io](https://crates.io), with the
  exact versions of all dependencies (`Cargo.lock`). You need no Rust for that, and your own `cargo` and `rustc` stay in charge: the compiler is
  loaded for the build and deleted afterwards. What stays is Homebrew's `rustup` (13 MB, on Linux with the libraries that it needs). It works with
  the toolchains that you have; only `rustup self update` is not in it, because Homebrew updates it.
- Installing by the full name trusts that one formula, not the whole tap. For the short name, run `brew tap cool-japan/tap` and
  `brew trust cool-japan/tap`.

`brew upgrade` brings new versions, `brew uninstall oxixml` removes a program. All of them have been installed and
tested on Linux (ARM) and on macOS with Apple silicon. The finished programs are [tested after every change](.github/workflows/tests.yml), on Linux
for x86-64, too.

## Problems

Please report problems with a program in its own repository, and problems with the installation
[here](https://github.com/cool-japan/homebrew-tap/issues).

## For maintainers

**`oxixml`, `fop` and `oxiarc`** come from the release pages on GitHub. When the tag of a version is pushed, `.github/workflows/release.yml` of the program
attaches the archives and `SHA256SUMS.txt` to the release, and then renews the formula here, if its repository has the secret
`HOMEBREW_TAP_TOKEN`: a fine-grained personal access token for `cool-japan/homebrew-tap` alone, with the permission *Contents: read and write*.
Without the secret, one command does it. It needs [`gh`](https://cli.github.com) with a login:

```bash
scripts/update-homebrew-formula.sh oxixml          # the newest release; or: … oxixml 0.2.1
```

It writes the version and the four checksums into the formula, downloads the archives from the addresses in it, compares them with the checksums,
and starts the program for your computer.

**The compiled ones** follow the crate of the program on crates.io:

```bash
python3 scripts/bump.py                            # all of them; or: … bump.py oxilean
```

It writes the newest version and its checksum into the formula. Then install and test it in a fresh container, which needs Docker:

```bash
sh scripts/check.sh oxilean
```

Commit and push in both cases. [Tests](.github/workflows/tests.yml) then installs the finished programs on Linux and macOS, looks for dependencies,
which there must not be, and runs `brew test`. `add_global_deps_to_spec` in their formulas is not part of Homebrew's official interface; the test on
Ubuntu 22.04 shows whether it still works.

## License

Apache License, Version 2.0; see [LICENSE](LICENSE). It covers the files of this repository; each program has its own.

Copyright 2026 COOLJAPAN OU (Team KitaSan)
