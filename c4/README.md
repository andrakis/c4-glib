# glib for C4IX

This branch, `c4`, is glib at upstream's tag `2.90.2` (GNOME/glib) with C4IX's
port on top. c4 (andrakis/c4) has it as the submodule `ports/glib` and includes
`c4.mk` from it (c4's `ports/README.md`). Midnight Commander (`ports/mc`) is
what it is for.

Only glib's core is built, `glib/`: no GObject, GIO, gmodule or gthread. It
links with PCRE2 (`ports/pcre2`), for `GRegex`, and C4IX's `libiconv.c4l`.

| path | what it is |
|---|---|
| `c4.mk` | c4's rules: the units by c4lc for 32 and 64 bits (`.glib/32`, `.glib/64`), glib's tests, `gcc -m32`'s build of the same (`.glib/host`), `test-glib` |
| `c4-images.sh` | its part of c4's image builds: the library kept beside libc |
| `c4/units.txt`, `c4/needs.txt` | the units, and the port it needs first |
| `c4/include` | the headers meson would have made: `config.h` by hand, and `glibconfig.h`, `gversionmacros.h` and `glib-visibility.h` by `c4/mkglibconfig.py`; `libintl.h`, whose gettext gives the text back (no translations) |
| `c4/tests` | `test-glib` (its README.md) |

It is a static library, `libglib.c4l`, every unit in one object, which a program
links whole: c4rlink keeps only the functions it reaches.

## What is changed in glib's own files

Each is a commit of its own, and each stays as upstream has it for gcc
(`__c4_word__` is c4lc's) or means the same there.

- **Constructors** (`gconstructor.h`): c4lc has gcc's attribute, but is not gcc.
- **MD5 and SHA-1** (`gchecksum.c`) work on the message's bytes, not on words
  laid over them: at C4IX's 64 bits a `guint32` computes in 32 bits but fills 8
  bytes.
- **`glib_mem_vtable`** (`gmem.c`) is empty: static data cannot hold the address
  of a shared library's function, and nothing reads it but the deprecated
  `glib_mem_profiler_table`.
- **Callbacks** (`gc4calls.h` and the files that include it). C4 pushes arguments
  left to right, so a function given more than it takes finds the last ones, not
  the first. glib gives `g_list_sort`'s two-argument function, cast, to one that
  calls it with three, and the like in a dozen places; these go through a
  function that takes the third. `gcc -Wcast-function-type` lists such casts.
  A program that makes one of its own needs the same care.
- **GData's lock bit** (`gdatasetprivate.h`) is the pointer's top one at 32 bits:
  malloc's blocks need not be on 8 bytes there.
- **"No limit"** in `g_utf8_strdown` and its kind (`guniprop.c`) is the highest
  address as C4 compares pointers, signed.

## Not as elsewhere

- The locale is C: `g_get_charset` says the text is not UTF-8, messages are
  untranslated, and `g_unichar_*` and `g_utf8_*` work as they always do.
- `fork` is refused in a program with threads, so `g_spawn` needs none.
