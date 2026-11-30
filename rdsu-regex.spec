Name: rdsu-regex
Version: 1.0
Release: alt1
Summary: POSIX regex command line tools
License: MIT
Group: Text tools
Source: %name-%version.tar

%description
Match input lines and replace a POSIX extended regular expression.

%prep
%setup

%build
%make_build

%install
%makeinstall_std

%files
%_bindir/rdsu-regmatch
%_bindir/rdsu-regreplace

%changelog
* Mon Nov 30 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial release.
