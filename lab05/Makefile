.PHONY: all check clean
all: build/progression
build/progression: sources/progression.c
	mkdir -p build
	$(CC) -g -O0 -Wall -Wextra $< -o $@
check: all
	bash check/check-lab05.sh
clean:
	rm -f build/progression
