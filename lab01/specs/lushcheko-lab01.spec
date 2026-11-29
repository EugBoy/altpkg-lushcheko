Name: lushcheko-lab01
Version: 1.0
Release: alt1
Summary: Shell script for Lab 1
License: MIT
Group: Other
BuildArch: noarch
Source0: %name-%version.sh

%description
Prints the student name, group and lab number.

%install
install -pDm755 %SOURCE0 %buildroot%_bindir/%name

%files
%_bindir/%name

%changelog
