CC ?= cc
CFLAGS ?= -O2 -g -Wall -Wextra
OBJECTS := main.o output.o counter.o
PIC_OBJECTS := output.pic.o counter.pic.o
PROGRAMS := lines-direct lines-archive lines-shared
LIBRARIES := liblines.a liblines.so liblines.so.1 liblines.so.1.0

.PHONY: all check compare clean distclean
.SECONDARY: output.o counter.o
.NOTPARALLEL: liblines.a
all: $(PROGRAMS)

$(OBJECTS) $(PIC_OBJECTS): lines.h

%.o: %.c
	$(CC) $(CPPFLAGS) $(CFLAGS) -c -o $@ $<

%.pic.o: %.c
	$(CC) $(CPPFLAGS) $(CFLAGS) -fPIC -c -o $@ $<

lines-direct: $(OBJECTS)
	$(CC) $(LDFLAGS) -o $@ $^ $(LDLIBS)

liblines.a: liblines.a(output.o) liblines.a(counter.o)

lines-archive: main.o liblines.a
	$(CC) $(LDFLAGS) -o $@ main.o -L. -l:liblines.a $(LDLIBS)

liblines.so.1.0: $(PIC_OBJECTS)
	$(CC) $(LDFLAGS) -shared -Wl,-soname,liblines.so.1 -o $@ $^

liblines.so.1: liblines.so.1.0
	ln -sfn $< $@

liblines.so: liblines.so.1
	ln -sfn $< $@

lines-shared: main.o liblines.so
	$(CC) $(LDFLAGS) -o $@ main.o -L. -llines $(LDLIBS)

check: all compare

compare:
	bash compare.sh

clean:
	rm -f $(OBJECTS) $(PIC_OBJECTS)

distclean: clean
	rm -f $(PROGRAMS) $(LIBRARIES)
	rm -rf test-output
