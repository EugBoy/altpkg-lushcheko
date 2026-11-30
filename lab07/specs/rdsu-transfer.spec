Name: rdsu-transfer
Version: 1.0
Release: alt2
Summary: Checked file transfer utility
License: MIT
Group: File tools
Source: %name-%version.tar
BuildRequires: strace

%description
Copy the content of a file with error checking and remove the original on success.

%prep
%setup

%build
%make_build rdsu-transfer signal-io

%check
%make_build check

%install
%makeinstall_std

%files
%_bindir/rdsu-transfer
%_bindir/rdsu-signal-io

%changelog
* Mon Nov 30 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt2
- Add traced signal tests.

* Mon Nov 30 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial release.
