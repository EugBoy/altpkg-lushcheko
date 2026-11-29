#define _POSIX_C_SOURCE 200809L
#include <curses.h>
#include <stdio.h>
#include <stdlib.h>

struct text {
    char **line;
    size_t count;
    size_t capacity;
};

static void release(struct text *text)
{
    for (size_t i = 0; i < text->count; ++i)
        free(text->line[i]);
    free(text->line);
}

static int load(FILE *file, struct text *text)
{
    char *line = NULL;
    size_t allocated = 0;
    ssize_t length;
    while ((length = getline(&line, &allocated, file)) >= 0) {
        if (length && line[length - 1] == '\n')
            line[length - 1] = '\0';
        if (text->count == text->capacity) {
            size_t capacity = text->capacity ? 2 * text->capacity : 32;
            char **grown = realloc(text->line, capacity * sizeof(*grown));
            if (!grown) {
                free(line);
                return -1;
            }
            text->line = grown;
            text->capacity = capacity;
        }
        text->line[text->count++] = line;
        line = NULL;
        allocated = 0;
    }
    free(line);
    return feof(file) ? 0 : -1;
}

static int display(const char *filename, const struct text *text)
{
    if (!initscr())
        return -1;
    noecho();
    cbreak();
    size_t first = 0;
    int result = 0;
    for (;;) {
        if (LINES < 2 || COLS < 2) {
            result = -1;
            break;
        }
        erase();
        mvaddnstr(0, 0, filename, COLS - 1);
        refresh();
        int rows = LINES - 1;
        WINDOW *body = newwin(rows, COLS, 1, 0);
        if (!body) {
            result = -1;
            break;
        }
        keypad(body, TRUE);
        for (int row = 0; row < rows && first + (size_t)row < text->count; ++row)
            mvwaddnstr(body, row, 0, text->line[first + (size_t)row], COLS - 1);
        wrefresh(body);
        int key = wgetch(body);
        delwin(body);
        if (key == 'q' || key == 'Q' || key == 27)
            break;
        if (key == ERR) {
            result = -1;
            break;
        }
        if ((key == ' ' || key == KEY_NPAGE) && first + (size_t)rows < text->count)
            first += (size_t)rows;
    }
    endwin();
    return result;
}

int main(int argc, char **argv)
{
    if (argc != 2) {
        fputs("Usage: Show FILE\n", stderr);
        return EXIT_FAILURE;
    }
    FILE *file = fopen(argv[1], "r");
    if (!file) {
        perror(argv[1]);
        return EXIT_FAILURE;
    }
    struct text text = {0};
    int result = load(file, &text);
    fclose(file);
    if (!result)
        result = display(argv[1], &text);
    if (result)
        fprintf(stderr, "Show: could not read or display %s\n", argv[1]);
    release(&text);
    return result ? EXIT_FAILURE : EXIT_SUCCESS;
}
