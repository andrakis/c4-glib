/* libintl.h -- no message catalogues: each message is its own translation.
 * For glib and what is built with it (mc), on C4IX and, for the reference
 * builds, the host, so that both say the same. */
#ifndef C4_LIBINTL_H
#define C4_LIBINTL_H 1
#define gettext(s) ((char *) (s))
#define dgettext(d, s) ((void) (d), (char *) (s))
#define dcgettext(d, s, c) ((void) (d), (void) (c), (char *) (s))
#define ngettext(s, p, n) ((char *) ((n) == 1 ? (s) : (p)))
#define dngettext(d, s, p, n) ((void) (d), (char *) ((n) == 1 ? (s) : (p)))
#define textdomain(d) ((char *) (d))
#define bindtextdomain(d, p) ((char *) (p))
#define bind_textdomain_codeset(d, c) ((char *) (c))
#endif
