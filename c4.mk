# c4.mk -- glib's part of c4's Makefile. c4 includes it from ports/glib/c4.mk,
# its submodule, and runs it from c4's root, with c4's tools and variables
# (ports/README.md in c4). Without it, or without ports/pcre2, which GRegex is
# made with, c4 builds everything else, and test-glib says it was skipped.

# glib's core (glib/ alone: no GObject, GIO or gmodule), upstream's units
# compiled by c4lc against C4IX's libc, with the headers meson would have made
# (c4/include, c4/README.md). A static library, one object, which a program
# links whole: c4rlink keeps only the functions it reaches. Twice: .glib/32
# for the 32-bit disk, and .glib/64 for c4pc's 64-bit one, which takes it from
# there (c4-images.sh c4ix64).
GL        := ports/glib
ifneq ($(wildcard ports/pcre2/c4.mk),)
GL_UNITS  := $(shell cat $(GL)/c4/units.txt)
GL_HDRS   := $(wildcard $(GL)/c4/include/*.h $(GL)/c4/include/glib/*.h $(GL)/glib/*.h $(GL)/glib/deprecated/*.h $(GL)/glib/libcharset/*.h ports/pcre2/c4/include/*.h) \
             $(wildcard src/c4ix/libc/include/*.h src/c4ix/libc/include/sys/*.h) $(GL)/glib/gthread-posix.c
GL_INC    := -I $(GL)/c4/include -I $(GL)/c4/include/glib -I $(GL)/glib -I $(GL) -I ports/pcre2/c4/include
GL_DEFS   := -D HAVE_CONFIG_H -D _GNU_SOURCE -D GLIB_COMPILATION -D PCRE2_STATIC -D PCRE2_CODE_UNIT_WIDTH=8 -D 'G_LOG_DOMAIN="GLib"'
# (size_t unsigned, as C has it, and the word's width, as gsize is: libc.h)
GL_FLAGS  := -O $(IMG_G) -mfuse -conforming -fno-builtin -c -D __C4IX_UNSIGNED_SIZE_T=2 $(GL_DEFS) $(GL_INC) -I src/c4ix/libc/include

# A few of glib's own tests (glib/tests), test-glib's, in one program: each
# compiled with its main renamed, and .glib/gltest.c, made here, runs the one
# it is told. Not on the disk, which c4pc keeps in memory: test-glib brings it.
# (c4/tests.txt: a test a line, and the arguments test-glib gives it. Two of
# them call their locks what the linker has from another: renamed, with -D.)
GL_TESTS  := $(shell sed -n 's/^\([a-z][a-z0-9-]*\).*/\1/p' $(GL)/c4/tests.txt)
GL_TDEF    = -D main=$(subst -,_,$*)_main $(if $(filter rwlock,$*),-D locks=rw_locks -D owners=rw_owners)
define GL_RULES
.glib/$(1)/%.c4o: $$(GL)/glib/%.c $$(GL_HDRS) $$(C4LC_LISP) .img_g | $(3)
	@mkdir -p $$(@D)
	$(2) $$(GL_FLAGS) $$< $$@ > /dev/null
.glib/$(1)/libglib.c4l: $$(GL_UNITS:%=.glib/$(1)/%.c4o) | $(4)
	./$(4) -r $$^ -o $$@ > /dev/null
.glib/$(1)/tests/%.c4o: $$(GL)/glib/tests/%.c $$(wildcard $$(GL)/glib/tests/*.h) $$(GL_HDRS) $$(C4LC_LISP) .img_g | $(3)
	@mkdir -p .glib/$(1)/tests
	$(2) $$(GL_FLAGS) $$(GL_TDEF) $$< $$@ > /dev/null
.glib/$(1)/gltest.c4o: .glib/gltest.c $$(C4LC_LISP) .img_g | $(3)
	$(2) $$(GL_FLAGS) $$< $$@ > /dev/null
endef
$(eval $(call GL_RULES,32,$(call lc32,-c 400000),$(LC32_BIN),c4rlink32))
$(eval $(call GL_RULES,64,$(call lc64,-c 400000),$(LC64_BIN),c4rlink))
.glib/gltest.c: $(GL)/c4/tests.txt $(GL)/c4/tests/mkgltest.sh
	@mkdir -p .glib
	sh $(GL)/c4/tests/mkgltest.sh $(GL_TESTS) > $@
glib-objs: .glib/32/libglib.c4l
PORT_OBJS += glib-objs
PHONY += glib-objs
.c4pc/disk64.tar: .glib/64/libglib.c4l

# ... and by gcc for the host, 32-bit as c4 is: the same files with the same
# configuration, the reference test-glib holds C4IX's answers to. (gmessages.c
# there names gjournal-private.c's functions: Linux has the journal.)
GL_HOSTCC := gcc -m32 -O1 -w -pthread -fno-pie -no-pie $(GL_DEFS) $(GL_INC)
.glib/host/%.o: $(GL)/glib/%.c $(GL_HDRS)
	@mkdir -p $(@D)
	$(GL_HOSTCC) -c $< -o $@
.glib/host/tests/%.o: $(GL)/glib/tests/%.c $(wildcard $(GL)/glib/tests/*.h) $(GL_HDRS)
	@mkdir -p $(@D)
	$(GL_HOSTCC) $(GL_TDEF) -c $< -o $@
.glib/host/libglib.a: $(GL_UNITS:%=.glib/host/%.o) .glib/host/gjournal-private.o
	rm -f $@ && ar rcs $@ $^
.glib/host/gltest: .glib/gltest.c $(GL_TESTS:%=.glib/host/tests/%.o) .glib/host/libglib.a .pcre2/host/libpcre2.a
	$(GL_HOSTCC) -o $@ $^ -lm

# test-glib: c4/tests/test-glib.mjs (c4/tests/README.md)
GL_TOBJS   = $(GL_TESTS:%=.glib/$(1)/tests/%.c4o) .glib/$(1)/gltest.c4o .glib/$(1)/libglib.c4l
glib-tests: .glib/host/gltest $(call GL_TOBJS,32) $(call GL_TOBJS,64)
test-glib: glib-tests c4bb-images c4pc-host c4pc-host64w .c4pc/disk64.tar
	node $(GL)/c4/tests/test-glib.mjs
PORT_TESTS += test-glib
PHONY += glib-tests test-glib
endif
