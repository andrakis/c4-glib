# c4-images.sh c4ix|c4ix64 -- glib's part of c4's build-images.sh (c4ix) and of
# c4pc's src/c4pc/disk64.sh (c4ix64), which source it from c4's root
# (ports/README.md in c4), after PCRE2's (c4/needs.txt). No program and nothing
# on the disk: the static library make built (c4.mk), kept beside libc
# ($PB/lib, and the 64-bit disk's $T/lib) for what links with it, ports/mc.
case "$1" in
c4ix)   if [ -f .glib/32/libglib.c4l ]; then keep .glib/32/libglib.c4l lib/libglib.c4l; fi ;;
c4ix64) if [ -f .glib/64/libglib.c4l ]; then cp .glib/64/libglib.c4l $T/lib/libglib.c4l; fi ;;
esac
