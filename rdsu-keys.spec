%def_with keypad
Name: rdsu-keys
Version: 1.0
Release: alt1
Summary: Display terminal key names
License: MIT
Group: Terminals
Source: %name-%version.tar
BuildRequires: autoconf automake libncursesw-devel

%description
Display key codes and names in a framed terminal window.

%prep
%setup

%build
%autoreconf
%if_with keypad
%configure --enable-keypad
%else
%configure --disable-keypad
%endif
%make_build

%check
%make_build check

%install
%makeinstall_std

%files
%_bindir/rdsu-keys

%changelog
* Mon Nov 30 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial release.
