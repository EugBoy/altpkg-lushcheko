Name: fzy
Version: 1.0
Release: alt1
Summary: Fast fuzzy text selector
License: MIT
Group: Text tools
Url: https://github.com/jhawthorn/fzy
Source: %name-%version.tar
Patch0: 0001-build-flags.patch
Patch1: 0002-prefix.patch
Patch2: 0003-version.patch
BuildRequires: gcc make
%description
Fzy selects and ranks matching lines using a fuzzy matching algorithm.
%prep
%setup
%autopatch -p1
%build
%make_build CFLAGS="%optflags -Wall -Wextra -std=c99 -Ideps" LDFLAGS="%optflags"
%install
%makeinstall_std PREFIX=%_prefix
%check
printf 'alpha\nbeta\nalphabet\n' | ./fzy -e alp > result
printf 'alpha\nalphabet\n' > expected
cmp expected result
%files
%_bindir/fzy
%_man1dir/fzy.1*
%doc LICENSE README.md ALGORITHM.md ALT-NOTES
%changelog
* Fri Dec 18 2026 Evgen Lushcheko <68354581+EugBoy@users.noreply.github.com> 1.0-alt1
- Initial package.
