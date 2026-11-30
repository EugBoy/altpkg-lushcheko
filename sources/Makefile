.PHONY: all clean install
CFLAGS ?= -O2 -g -Wall -Wextra
PREFIX ?= /usr
all: rdsu-regmatch rdsu-regreplace
rdsu-regmatch: match.c regex-common.h
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) $< -o $@
rdsu-regreplace: replace.c regex-common.h
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) $< -o $@
install: all
	install -Dm755 rdsu-regmatch $(DESTDIR)$(PREFIX)/bin/rdsu-regmatch
	install -Dm755 rdsu-regreplace $(DESTDIR)$(PREFIX)/bin/rdsu-regreplace
clean:
	rm -f rdsu-regmatch rdsu-regreplace
