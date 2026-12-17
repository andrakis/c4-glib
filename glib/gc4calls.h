/* gc4calls.h -- callbacks of fewer arguments than their caller passes.
 *
 * glib gives, say, g_list_sort's GCompareFunc, which takes two, to a function
 * that calls it with three, cast to a GCompareDataFunc: the calling conventions
 * of most machines pass an extra last argument harmlessly. C4's does not
 * (arguments are pushed left to right: the callee finds the LAST two). These
 * take the third, and it is the function: g_list_sort_real (list, (GFunc)
 * g_c4_compare, compare_func).
 */
#ifndef __G_C4_CALLS_H__
#define __G_C4_CALLS_H__

#include <glib/gtypes.h>

/* a GCompareDataFunc whose user_data is the GCompareFunc */
static inline gint
g_c4_compare (gconstpointer a, gconstpointer b, gpointer func)
{
  return ((GCompareFunc) func) (a, b);
}

/* a GFunc whose user_data is the GDestroyNotify */
static inline void
g_c4_destroy (gpointer data, gpointer func)
{
  ((GDestroyNotify) func) (data);
}

/* a GCopyFunc whose data is a copy function of one argument */
static inline gpointer
g_c4_copy (gconstpointer src, gpointer func)
{
  return ((gpointer (*) (gconstpointer)) func) (src);
}

#endif
