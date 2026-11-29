CC ?= cc
CFLAGS ?= -O2 -g -Wall -Wextra
CPPFLAGS += $(shell pkg-config --cflags ncurses)
LDLIBS ?= $(shell pkg-config --libs ncurses)

.PHONY: all clean
all: Show

Show: show.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LDLIBS)

clean:
	rm -f Show show.o
