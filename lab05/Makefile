.PHONY: all check clean
all: build/progression
build/progression: sources/progression.c
	mkdir -p build
	$(CC) -g -O0 -Wall -Wextra $< -o $@
build/total-broken: sources/total.c
	mkdir -p build
	$(CC) -g -O0 -Wall -Wextra $< -o $@ 2>/dev/null
build/total-fixed: sources/total-fixed.c
	mkdir -p build
	$(CC) -g -O0 -Wall -Wextra $< -o $@
check: all build/total-broken build/total-fixed
	bash check/check-lab05.sh
clean:
	rm -f build/progression build/total-broken build/total-fixed
