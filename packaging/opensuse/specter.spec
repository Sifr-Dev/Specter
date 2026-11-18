#
# spec file for openSUSE (and other SUSE distributions)
#
# Build locally with:
#   rpmbuild -bb --define "_topdir $PWD/rpmbuild" packaging/opensuse/specter.spec
#

Name:           specter
Version:        0.1.1
Release:        0
Summary:        Zero-dependency TCP and HTTP first-byte latency prober

License:        MIT
Group:          Productivity/Networking/Diagnostic
URL:            https://github.com/Sifr-Dev/Specter
Source0:        %{url}/archive/refs/tags/v%{version}.tar.gz
# sha256 of Source0 (GitHub tag tarball):
# 9b9cddc8399128eb02315fc5051a133636f564e176fe6ee86979f9c80e3707d0

BuildRequires:  gcc-c++
BuildRequires:  make

%description
Specter opens one TCP connection at a time and reports how long the connect
took and, with --http, how long the server took to send the first byte of its
response to a fixed GET /. Over the samples it reports min, median, p90, p99,
max and mean, and when a sample fails it names the phase and the cause:
refused, network unreachable, host unreachable, reset by the peer, closed by
the peer or timed out.

It times connection setup, not a page load. It does not negotiate TLS,
download a body or generate load.

%prep
%autosetup -n Specter-%{version}

%build
%make_build CXX=g++ CXXFLAGS="%{optflags} -std=c++17 -Wall -Wextra"

%check
%make_build verify CXX=g++
./tests/verify ./specter

%install
install -Dpm 0755 specter %{buildroot}%{_bindir}/specter

%files
%license LICENSE
%doc README.md README.ar.md CHANGELOG.md docs
%{_bindir}/specter

%changelog
* Thu Dec 03 2026 Mohamed Salahy <264395179+mohamedsalahi@users.noreply.github.com> - 0.1.1-0
- New upstream release 0.1.1 from tag v0.1.1
* Thu Dec 03 2026 Mohamed Salahy <264395179+mohamedsalahi@users.noreply.github.com> - 0.1.0-0
- Initial openSUSE package from upstream tag v0.1.0
