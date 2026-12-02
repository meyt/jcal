#include <assert.h>
#include <stdio.h>
#include <stdlib.h>

#include "jalali.h"
#include "jtime.h"

int main(void) {
  setenv("LC_ALL", "C", 1);
  setenv("LC_TIME", "fa_IR.UTF-8", 1);
  setenv("LANG", "fa_IR.UTF-8", 1);
  assert(jalali_is_persian_locale() == 0);

  unsetenv("LC_ALL");
  setenv("LC_TIME", "fa_IR.UTF-8", 1);
  setenv("LANG", "en_US.UTF-8", 1);
  assert(jalali_is_persian_locale() == 1);

  unsetenv("LC_TIME");
  setenv("LANG", "fa", 1);
  assert(jalali_is_persian_locale() == 1);

  setenv("LANG", "fr_FR.UTF-8", 1);
  assert(jalali_is_persian_locale() == 0);

  setenv("LC_ALL", "fa_AF", 1);
  assert(jalali_is_persian_locale() == 1);

  printf("locale_test: all assertions passed\n");
  return 0;
}
