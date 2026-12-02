#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "readline/history.h"
#include "readline/readline.h"

char *readline(const char *prompt) {
  if (prompt) {
    fputs(prompt, stdout);
    fflush(stdout);
  }

  size_t cap = 128;
  size_t len = 0;
  char *buf = malloc(cap);
  if (!buf) {
    return NULL;
  }

  int ch;
  while ((ch = fgetc(stdin)) != EOF) {
    if (ch == '\n') {
      break;
    }
    if (len + 1 >= cap) {
      size_t new_cap = cap * 2;
      char *tmp = realloc(buf, new_cap);
      if (!tmp) {
        free(buf);
        return NULL;
      }
      buf = tmp;
      cap = new_cap;
    }
    buf[len++] = (char)ch;
  }

  if (ch == EOF && len == 0) {
    free(buf);
    return NULL;
  }

  buf[len] = '\0';
  return buf;
}

void add_history(const char *line) {
  (void)line;
}
