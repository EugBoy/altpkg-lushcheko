.PHONY: all check clean install
CFLAGS ?= -O2 -g -Wall -Wextra
PREFIX ?= /usr
all: rdsu-transfer random fixed-random.so library-calls
rdsu-transfer: transfer.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) $< -o $@
random: random.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) $< -o $@
fixed-random.so: fixed-random.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -fPIC -shared $< -o $@
library-calls: library-calls.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -fno-builtin $< -o $@
check: rdsu-transfer
	bash transfer-test.sh ./rdsu-transfer
install: rdsu-transfer
	install -Dm755 rdsu-transfer $(DESTDIR)$(PREFIX)/bin/rdsu-transfer
clean:
	rm -f rdsu-transfer random fixed-random.so library-calls
