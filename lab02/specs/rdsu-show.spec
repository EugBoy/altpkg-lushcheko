Name: rdsu-show
Version: 1.0
Release: alt1
Summary: Terminal file pager
License: MIT
Group: Text tools
Source0: %name-%version.tar.gz
BuildRequires: libncurses-devel pkg-config

%description
Show displays a text file one page at a time with ncurses.

%prep
%setup

%build
%make_build

%install
install -pDm755 Show %buildroot%_bindir/Show

%files
%_bindir/Show

%changelog
* Sun Nov 29 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial package.
