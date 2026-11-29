Name: rdsu-tasks
Version: 1.1
Release: alt2
Summary: Task list for shell and dialog
License: MIT
Group: Other
BuildArch: noarch
Source0: %name-%version.sh

%description
Manage a local task list with a shell or terminal menu.

%install
install -pDm755 %SOURCE0 %buildroot%_bindir/%name

%files
%_bindir/%name

%changelog
* Sun Nov 29 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.1-alt2
- Add pending task count.

* Sun Nov 29 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial package.
