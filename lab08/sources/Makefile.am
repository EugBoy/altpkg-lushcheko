bin_PROGRAMS = rdsu-keys
rdsu_keys_SOURCES = keys.c
rdsu_keys_CFLAGS = -Wall -Wextra
TESTS = no-terminal.sh
EXTRA_DIST = no-terminal.sh

.PHONY: clean-generated
clean-generated:
	git -C "$(abs_srcdir)" clean -fdX -- aclocal.m4 autom4te.cache compile \
	  config.h.in config.h.in~ configure configure~ configure.scan \
	  autoscan.log autoscan-default.log depcomp install-sh missing Makefile.in test-driver
