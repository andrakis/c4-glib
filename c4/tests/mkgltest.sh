#!/bin/sh
# mkgltest.sh TEST... -- writes gltest.c: glib's tests, each compiled with its
# main renamed TEST_main (a '-' a '_'), in one program, which runs the one its
# first argument names with the rest as its own: gltest string -p /string/new
# A test that runs itself again (g_test_trap_subprocess) does it with its
# argv[0] and its own arguments, so GLTEST keeps which one that is.
p () { printf '%s\n' "$1"; }
p "/* made by c4/tests/mkgltest.sh */"
p "#include <stdio.h>"
p "#include <stdlib.h>"
p "#include <string.h>"
for t in "$@"; do p "int $(p "$t" | tr - _)_main (int argc, char **argv);"; done
cat <<'END'
int main (int argc, char **argv)
{
  char *t;
  int skip = 0;
  t = getenv ("GLTEST");
  if (t == NULL)
    {
      if (argc < 2) { printf ("usage: gltest TEST [ARG...]\n"); return 2; }
      t = argv[1];
      setenv ("GLTEST", t, 1);
      argv[1] = argv[0];
      skip = 1;
    }
END
for t in "$@"; do p "  if (!strcmp (t, \"$t\")) return $(p "$t" | tr - _)_main (argc - skip, argv + skip);"; done
cat <<'END'
  printf ("gltest: no test %s\n", t);
  return 2;
}
END
