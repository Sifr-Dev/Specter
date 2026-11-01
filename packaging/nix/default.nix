# Specter is a single translation unit with a hand-written Makefile; there is
# no configure script and no CMake, so a plain stdenv derivation is enough.
#
# Build from a checkout:
#   nix-build packaging/nix
# Or from a pinned nixpkgs:
#   nix-build -E 'with import <nixpkgs> {}; callPackage ./packaging/nix {}'

{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "specter";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "Sifr-Dev";
    repo = "Specter";
    tag = "v${finalAttrs.version}";
    # NAR hash of the unpacked v0.1.1 tag tarball (sha256 of the .tar.gz is
    # 9b9cddc8399128eb02315fc5051a133636f564e176fe6ee86979f9c80e3707d0).
    hash = "sha256-Iq3Ex3IpRXNqyrBtx4kypauo20XnEDy8yeU+IM8mCY0=";
  };

  strictDeps = true;
  enableParallelBuilding = false;

  # Nix's compiler wrapper supplies the target compiler as `c++`; keep the
  # project's own optimisation flags and add the language standard it needs.
  makeFlags = [ "CXX=c++" ];

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    make verify
    ./tests/verify ./specter
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 specter $out/bin/specter
    install -Dm644 README.md $out/share/doc/specter/README.md
    install -Dm644 README.ar.md $out/share/doc/specter/README.ar.md
    install -Dm644 CHANGELOG.md $out/share/doc/specter/CHANGELOG.md
    install -Dm644 LICENSE $out/share/licenses/specter/LICENSE
    install -d $out/share/doc/specter/docs
    install -m644 docs/*.md $out/share/doc/specter/docs/
    runHook postInstall
  '';

  meta = {
    description = "Zero-dependency TCP and HTTP first-byte latency prober";
    homepage = "https://github.com/Sifr-Dev/Specter";
    license = lib.licenses.mit;
    mainProgram = "specter";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = [ ];
  };
})
