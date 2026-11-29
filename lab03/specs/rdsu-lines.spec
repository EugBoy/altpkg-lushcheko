Name: rdsu-lines
Version: 1.0
Release: alt1
Summary: Print numbered command-line arguments
License: MIT
Group: Text tools
Source0: %name-%version.tar.gz

%description
Two variants of a line printer linked with archive and shared library.

%prep
%setup

%build
%make_build -j1

%check
make check

%install
install -pDm755 lines-archive %buildroot%_bindir/rdsu-lines-archive
install -pDm755 lines-shared %buildroot%_bindir/rdsu-lines-shared
install -pDm755 liblines.so.1.0 %buildroot%_libdir/liblines.so.1.0
ln -s liblines.so.1.0 %buildroot%_libdir/liblines.so.1

%files
%_bindir/rdsu-lines-archive
%_bindir/rdsu-lines-shared
%_libdir/liblines.so.1
%_libdir/liblines.so.1.0

%changelog
* Sun Nov 29 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial package.
