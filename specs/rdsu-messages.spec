%def_disable extra
Name: rdsu-messages
Version: 1.0
Release: alt1
Summary: Laboratory gettext example
License: MIT
Group: Development/Other
Source: %name-%version.tar
BuildRequires: gcc make autoconf automake gettext-tools
%description
Example demonstrating gettext translations and plural forms.
%prep
%setup
%build
%autoreconf
%configure %{subst_enable extra}
%make_build
%install
%makeinstall_std
%files
%_bindir/rdsu-messages
%_datadir/locale/*/LC_MESSAGES/rdsu-messages.mo
%changelog
* Fri Dec 18 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial package.
