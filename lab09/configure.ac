AC_INIT([rdsu-messages],[1.0],[student@example.invalid])
AM_INIT_AUTOMAKE([foreign])
AC_CONFIG_SRCDIR([src/messages.c])
AC_CONFIG_HEADERS([config.h])
AC_PROG_CC
AM_GNU_GETTEXT_VERSION([0.21])
AM_GNU_GETTEXT([external])
AC_ARG_ENABLE([extra],AS_HELP_STRING([--enable-extra],[show additional information]),[],[enable_extra=no])
AS_IF([test "x$enable_extra" = xyes],[AC_DEFINE([ENABLE_EXTRA],[1],[Enable extra output])])
AC_CONFIG_FILES([Makefile src/Makefile po/Makefile.in])
AC_OUTPUT
