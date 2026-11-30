Name: rdsu-transfer
Version: 1.0
Release: alt1
Summary: Checked file transfer utility
License: MIT
Group: File tools
Source: %name-%version.tar

%description
Copy the content of a file with error checking and remove the original on success.

%prep
%setup

%build
%make_build rdsu-transfer

%check
%make_build check

%install
%makeinstall_std

%files
%_bindir/rdsu-transfer

%changelog
* Mon Nov 30 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial release.
