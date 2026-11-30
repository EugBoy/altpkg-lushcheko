#ifdef HAVE_CONFIG_H
#include "config.h"
#endif
#include <ncurses.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#ifndef KEY_MARGIN
#define KEY_MARGIN 2
#endif
#ifndef PACKAGE_STRING
#define PACKAGE_STRING "rdsu-keys manual"
#endif
#ifndef PACKAGE_BUGREPORT
#define PACKAGE_BUGREPORT ""
#endif

int main(int argc, char **argv)
{
    if (argc == 2 && strcmp(argv[1], "--version") == 0) {
        printf("%s\n%s\n", PACKAGE_STRING, PACKAGE_BUGREPORT);
        return 0;
    }
    if (!isatty(STDIN_FILENO)) {
        fputs("standard input is not a terminal\n", stderr);
        return 2;
    }

    if (initscr() == NULL)
        return 3;
    cbreak();
    noecho();
    const int margin = KEY_MARGIN;
    if (LINES - margin * 2 < 5 || COLS - margin * 2 < 24) {
        endwin();
        fputs("terminal is too small\n", stderr);
        return 3;
    }
    WINDOW *frame = newwin(LINES - margin * 2, COLS - margin * 2, margin, margin);
    if (frame == NULL) {
        endwin();
        return 3;
    }
#ifdef ENABLE_KEYPAD
    keypad(frame, TRUE);
#endif
    box(frame, 0, 0);
    mvwaddstr(frame, 1, 2, "Press a key (q quits)");
    wrefresh(frame);
    int key;
    while ((key = wgetch(frame)) != ERR && key != 'q' && key != 27) {
        const char *name = keyname(key);
        mvwhline(frame, 2, 2, ' ', getmaxx(frame) - 4);
        mvwprintw(frame, 2, 2, "%d %s", key, name == NULL ? "?" : name);
        wrefresh(frame);
    }
    delwin(frame);
    endwin();
    return key == ERR ? 3 : 0;
}
