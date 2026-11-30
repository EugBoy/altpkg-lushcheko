AC_PREREQ([2.69])
AC_INIT([rdsu-hashes], [1.0], [https://github.com/EugBoy/altpkg-lushcheko/issues])
AC_CONFIG_SRCDIR([hashes.c])
AC_CONFIG_HEADERS([config.h])
AM_INIT_AUTOMAKE([foreign])
AC_PROG_CC
AC_CHECK_LIB([rhash], [rhash_init], [], [AC_MSG_ERROR([librhash development files are required])])
AC_CHECK_HEADERS([rhash.h], [], [AC_MSG_ERROR([rhash.h is required])])
AC_ARG_ENABLE([readline], [AS_HELP_STRING([--disable-readline], [Disable line editing])], [], [enable_readline=yes])
READLINE_LIBS=
AS_IF([test "x$enable_readline" = xyes], [
    AC_CHECK_HEADER([readline/readline.h], [
        AC_CHECK_LIB([readline], [readline], [
            AC_DEFINE([HAVE_READLINE], [1], [Use GNU Readline])
            READLINE_LIBS="-lreadline"
        ])
    ])
])
AC_SUBST([READLINE_LIBS])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
