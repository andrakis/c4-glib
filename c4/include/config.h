/* config.h -- glib's, for C4IX: what meson.build would find in C4IX's libc
 * (c4's src/c4ix/libc), by hand. gcc -m32 builds the reference of test-glib
 * with it too, so both take the same paths through the code. */
#ifndef GLIB_C4_CONFIG_H
#define GLIB_C4_CONFIG_H 1

#include <limits.h>                /* __GLIBC__, if it is */

#define GETTEXT_PACKAGE "glib20"
#define GLIB_LOCALE_DIR "/usr/share/locale"
#define LIBDIR "/usr/lib"          /* libcharset: where charset.alias would be */
#define GLIB_LOCALSTATEDIR "/var"
#define GLIB_RUNSTATEDIR "/run"
#define GLIB_SYSCONFDIR "/etc"
#define GLIB_BINARY_AGE 9002
#define GLIB_INTERFACE_AGE 2

#define SIZEOF_CHAR 1
#define SIZEOF_SHORT 2
#if defined(__c4_word__) && __c4_word__ == 8
#define SIZEOF_INT 8
#define SIZEOF_LONG 8
#define SIZEOF_SIZE_T 8
#define SIZEOF_SSIZE_T 8
#define SIZEOF_VOID_P 8
#else
#define SIZEOF_INT 4
#define SIZEOF_LONG 4
#define SIZEOF_SIZE_T 4
#define SIZEOF_SSIZE_T 4
#define SIZEOF_VOID_P 4
#endif
#define SIZEOF_LONG_LONG 8
#define SIZEOF_WCHAR_T 4

#define THREADS_POSIX 1
#define USE_SYSTEM_PRINTF 1
#define HAVE_C99_SNPRINTF 1
#define HAVE_C99_VSNPRINTF 1
#define HAVE_UNIX98_PRINTF 1

#define HAVE_ALLOCA_H 1
#define HAVE_DIRENT_H 1
#define HAVE_FLOAT_H 1
#define HAVE_GRP_H 1
#define HAVE_INTTYPES_H 1
#define HAVE_LIMITS_H 1
#define HAVE_LOCALE_H 1
#define HAVE_POLL_H 1
#define HAVE_PWD_H 1
#define HAVE_SCHED_H 1
#define HAVE_STDINT_H 1
#define HAVE_STDLIB_H 1
#define HAVE_STRING_H 1
#define HAVE_STRINGS_H 1
#define HAVE_SYS_PARAM_H 1
#define HAVE_SYS_RESOURCE_H 1
#define HAVE_SYS_SELECT_H 1
#define HAVE_SYS_STAT_H 1
#define HAVE_SYS_STATVFS_H 1
#define HAVE_SYS_TIME_H 1
#define HAVE_SYS_TYPES_H 1
#define HAVE_SYS_WAIT_H 1
#define HAVE_SYSLOG_H 1
#define HAVE_TERMIOS_H 1
#define HAVE_UNISTD_H 1
#define HAVE_WCHAR_H 1

#define HAVE_CLOCK_GETTIME 1
#define HAVE_FSYNC 1
#define HAVE_GETPWNAM_R 1
#define HAVE_GETPWUID_R 1
#define HAVE_GETRESUID 1
#define HAVE_GMTIME_R 1
#define HAVE_LINK 1
#define HAVE_LOCALTIME_R 1
#define HAVE_LSTAT 1
#define HAVE_NANOSLEEP 1
#define HAVE_NL_LANGINFO 1
#define HAVE_LANGINFO_CODESET 1
#define HAVE_CODESET 1
#define HAVE_LANGINFO_TIME 1
#define HAVE_POLL 1
#define HAVE_POSIX_MEMALIGN 1
#define HAVE_PTHREAD_ATTR_SETSTACKSIZE 1
#define HAVE_PTHREAD_CONDATTR_SETCLOCK 1
#define HAVE_READLINK 1
#define HAVE_SETENV 1
#define HAVE_STRERROR_R 1
#ifdef __GLIBC__                   /* the reference: glibc's own, with _GNU_SOURCE */
#define STRERROR_R_CHAR_P 1
#endif
#define HAVE_STRNLEN 1
#define HAVE_STRSIGNAL 1
#define HAVE_SYMLINK 1
#define HAVE_TIMEGM 1
#define HAVE_UNSETENV 1
#define HAVE_UTIMES 1
#define HAVE_UTIMENSAT 1
#define HAVE_VASPRINTF 1
#define HAVE_VSNPRINTF 1

#endif
