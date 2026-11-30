AC_PREREQ([2.69])
AC_INIT([rdsu-keys], [1.0], [https://github.com/EugBoy/altpkg-lushcheko/issues])
AC_CONFIG_SRCDIR([keys.c])
AC_CONFIG_HEADERS([config.h])
AM_INIT_AUTOMAKE([foreign])
AC_PROG_CC
AC_CHECK_LIB([ncursesw], [initscr], [], [AC_MSG_ERROR([ncursesw development files are required])])
AC_CHECK_LIB([rdsu_absent_probe], [absent_probe], [], [:])
AC_CHECK_HEADERS([ncurses.h], [], [AC_MSG_ERROR([ncurses.h is required])])
AC_CHECK_HEADERS([unistd.h])
AC_ARG_ENABLE([keypad], [AS_HELP_STRING([--disable-keypad], [Disable function key decoding])], [], [enable_keypad=yes])
AS_CASE([$enable_keypad],
    [yes], [AC_DEFINE([ENABLE_KEYPAD], [1], [Enable function key decoding])],
    [no], [],
    [AC_MSG_ERROR([--enable-keypad expects yes or no])])
AC_ARG_WITH([margin], [AS_HELP_STRING([--with-margin=N], [Set margin in cells (0 to 9)])], [], [with_margin=2])
AS_CASE([$with_margin], [@<:@0-9@:>@], [], [AC_MSG_ERROR([margin must be a single digit])])
AC_DEFINE_UNQUOTED([KEY_MARGIN], [$with_margin], [Window margin in cells])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
