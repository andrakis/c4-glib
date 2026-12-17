# test-glib

`make test-glib`, from c4's root (c4 includes this repository's `c4.mk` from
`ports/glib`), holds C4IX's glib to gcc's build of the same files with the same
configuration.

glib's own tests (`glib/tests`), those `c4/tests.txt` lists, are compiled into
one program, `gltest` (`mkgltest.sh`): by `gcc -m32` for the host, and by c4lc
for C4IX at 32 and at 64 bits. Each test runs with `--tap` and a fixed random
seed, and what C4IX's says must be what gcc's says, line for line, at both
sizes: the same cases, each with the same result.

What `tests.txt` gives a test after its name is left out of both:

- `-s PATH` skips a case: one that runs for minutes, one that needs Linux's own
  files, one that starts itself again many times, or (regex's, about a failure
  of the JIT, which is not here) one with 200,000 bytes of locals, where a C4IX
  task's stack has 256 KB at 32 bits;
- `-p PATH` runs only those (checksum, whose hundreds of cases are one
  function's).

`-m no-undefined` leaves out the cases that call a function wrongly on purpose
and expect it to abort.

`node ports/glib/c4/tests/test-glib.mjs 32 string list` runs some of them at one
size. The outputs are left in `.glib/t`.
