#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "jalali.h"
#include "jtime.h"

#ifndef ICU_DATES_CSV
#define ICU_DATES_CSV "../icu-dates-1876-2124.csv.gz"
#endif

static int open_csv(const char *path, FILE **fp_out, int *is_pipe_out) {
  size_t len = strlen(path);
  if (len > 3 && strcmp(path + len - 3, ".gz") == 0) {
    char cmd[1024];
    snprintf(cmd, sizeof(cmd), "gzip -dc \"%s\"", path);
    *fp_out = popen(cmd, "r");
    *is_pipe_out = 1;
  } else {
    *fp_out = fopen(path, "r");
    *is_pipe_out = 0;
  }
  return (*fp_out != NULL) ? 0 : -1;
}

int main(int argc, char **argv) {
  const char *csv_path = (argc > 1) ? argv[1] : getenv("ICU_DATES_CSV");
  if (!csv_path || !*csv_path) {
    csv_path = ICU_DATES_CSV;
  }

  /* Run all conversions in UTC to avoid local timezone/DST shifts. */
  setenv("TZ", "UTC", 1);
  tzset();

  FILE *fp = NULL;
  int is_pipe = 0;
  if (open_csv(csv_path, &fp, &is_pipe) != 0) {
    fprintf(stderr, "Failed to open ICU dates file: %s\n", csv_path);
    return 1;
  }

  char line[128];
  long total = 0;
  long g2j_mismatches = 0;
  long j2g_mismatches = 0;

  while (fgets(line, sizeof(line), fp) != NULL) {
    int gy, gm, gd;
    int jy, jm, jd;
    if (sscanf(line, "%d:%d:%d,%d:%d:%d", &gy, &gm, &gd, &jy, &jm, &jd) != 6) {
      continue;
    }
    total++;

    /* 1. Gregorian -> Jalali via jgmtime_r */
    struct tm g_in = {0};
    g_in.tm_year = gy - 1900;
    g_in.tm_mon = gm - 1;
    g_in.tm_mday = gd;
    g_in.tm_hour = 12;
    time_t t = mktime(&g_in);

    struct jtm j_out = {0};
    jgmtime_r(&t, &j_out);
    if (j_out.tm_year != jy || (j_out.tm_mon + 1) != jm ||
        j_out.tm_mday != jd) {
      if (g2j_mismatches < 20) {
        fprintf(stderr,
                "G->J mismatch at %04d-%02d-%02d: expected %04d-%02d-%02d, "
                "got %04d-%02d-%02d\n",
                gy, gm, gd, jy, jm, jd, j_out.tm_year, j_out.tm_mon + 1,
                j_out.tm_mday);
      }
      g2j_mismatches++;
    }

    /* 2. Jalali -> Gregorian via jmktime */
    struct jtm j_in = {0};
    j_in.tm_year = jy;
    j_in.tm_mon = jm - 1;
    j_in.tm_mday = jd;
    j_in.tm_hour = 12;
    time_t t2 = jmktime(&j_in);

    struct tm g_out = {0};
    gmtime_r(&t2, &g_out);
    if ((g_out.tm_year + 1900) != gy || (g_out.tm_mon + 1) != gm ||
        g_out.tm_mday != gd) {
      if (j2g_mismatches < 20) {
        fprintf(stderr,
                "J->G mismatch at %04d-%02d-%02d: expected %04d-%02d-%02d, "
                "got %04d-%02d-%02d\n",
                jy, jm, jd, gy, gm, gd, g_out.tm_year + 1900, g_out.tm_mon + 1,
                g_out.tm_mday);
      }
      j2g_mismatches++;
    }
  }

  int status = 0;
  if (is_pipe) {
    status = pclose(fp);
  } else {
    fclose(fp);
  }

  if (status != 0 || total == 0) {
    fprintf(stderr, "Failed to read records from %s (total=%ld, status=%d)\n",
            csv_path, total, status);
    return 1;
  }

  printf("Checked %ld date pairs from %s: G->J mismatches=%ld, "
         "J->G mismatches=%ld\n",
         total, csv_path, g2j_mismatches, j2g_mismatches);

  return (g2j_mismatches == 0 && j2g_mismatches == 0) ? 0 : 1;
}
