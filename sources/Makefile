.PHONY: all check clean install
CFLAGS ?= -O2 -g -Wall -Wextra
PREFIX ?= /usr
all: rdsu-transfer random fixed-random.so library-calls signal-io protect-unlink.so
rdsu-transfer: transfer.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) $< -o $@
random: random.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) $< -o $@
fixed-random.so: fixed-random.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -fPIC -shared $< -o $@
library-calls: library-calls.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -fno-builtin $< -o $@
check: rdsu-transfer signal-io
	bash transfer-test.sh ./rdsu-transfer
	bash signal-test.sh ./signal-io signal-reference
install: rdsu-transfer signal-io
	install -Dm755 rdsu-transfer $(DESTDIR)$(PREFIX)/bin/rdsu-transfer
	install -Dm755 signal-io $(DESTDIR)$(PREFIX)/bin/rdsu-signal-io
clean:
	rm -f rdsu-transfer random fixed-random.so library-calls signal-io protect-unlink.so
signal-io: signal-io.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) $< -o $@
protect-unlink.so: protect-unlink.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -fPIC -shared $< -ldl -o $@
