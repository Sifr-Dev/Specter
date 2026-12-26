# Copyright 2026 Mohamed Abdullah Salahi
# Distributed under the terms of the MIT License.

EAPI=8

inherit toolchain-funcs

DESCRIPTION="Zero-dependency TCP and HTTP first-byte latency prober"
HOMEPAGE="https://github.com/Sifr-Dev/Specter"
SRC_URI="https://github.com/Sifr-Dev/Specter/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
# sha256 of ${P}.tar.gz, computed from the GitHub tag tarball:
# 9b9cddc8399128eb02315fc5051a133636f564e176fe6ee86979f9c80e3707d0

S="${WORKDIR}/Specter-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# No configure step and no runtime dependencies beyond libc/libstdc++.
src_compile() {
	emake CXX="$(tc-getCXX)" CXXFLAGS="${CXXFLAGS} -std=c++17"
}

src_install() {
	dobin specter
	einstalldocs
	dodoc LICENSE CHANGELOG.md
}
