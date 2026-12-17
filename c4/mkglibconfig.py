#!/usr/bin/env python3
"""mkglibconfig.py GLIB-DIR OUT-DIR -- what glib's meson.build would make for C4IX:
glibconfig.h, gversionmacros.h (from their .in files) and glib-visibility.h.

One glibconfig.h serves C4IX at 32 and at 64 bits and gcc -m32, which builds
the reference test-glib compares with. c4lc's int is the word (64 bits at 64),
its unsigned int is 32 bits at both, so gint32 is stdint.h's int32_t, and what
depends on the word is under GLIB_C4_WORD64."""
import re, subprocess, sys

glib, out = sys.argv[1:3]
ver = re.search(r"version : '(\d+)\.(\d+)\.(\d+)'", open(glib + '/meson.build').read()).groups()

both = {
 'g_af_inet': '2', 'g_af_inet6': '10', 'g_af_unix': '1',
 'g_bs_native': 'LE', 'g_bs_alien': 'BE', 'g_byte_order': 'G_LITTLE_ENDIAN',
 'g_dir_separator': '/', 'g_searchpath_separator': ':',
 'gint16': 'short', 'gint16_format': '"hi"', 'gint16_modifier': '"h"', 'guint16_format': '"hu"',
 'gint32': 'int', 'gint32_format': '"i"', 'gint32_modifier': '""', 'guint32_format': '"u"',
 'gint64': 'long long', 'gint64_constant': '(val##LL)', 'guint64_constant': '(val##ULL)',
 'gint64_format': '"lli"', 'gint64_modifier': '"ll"', 'guint64_format': '"llu"',
 'glib_extension': '', 'glib_gpi_cast': '(glong)', 'glib_gpui_cast': '(gulong)',
 'GLIB_MAJOR_VERSION': ver[0], 'GLIB_MINOR_VERSION': ver[1], 'GLIB_MICRO_VERSION': ver[2],
 'glib_os': '#define G_OS_UNIX', 'glib_vacopy': '', 'g_module_suffix': 'so',
 'g_msg_dontroute': '4', 'g_msg_oob': '1', 'g_msg_peek': '2',
 'g_pid_format': '"i"', 'g_pid_type': 'int',
 'g_pollerr': '8', 'g_pollhup': '16', 'g_pollin': '1', 'g_pollnval': '32', 'g_pollout': '4', 'g_pollpri': '2',
 'g_pollfd_format': '"%d"', 'g_threads_impl_def': 'POSIX',
}
w32 = {'glib_void_p': '4', 'glib_long': '4', 'glib_size_t': '4', 'glib_ssize_t': '4',
       'glongbits': '32', 'gsizebits': '32', 'gintbits': '32',
       'glib_intptr_type_define': 'int', 'glib_size_type_define': 'int', 'glib_msize_type': 'INT',
       'gintptr_format': '"i"', 'gintptr_modifier': '""', 'guintptr_format': '"u"',
       'gsize_format': '"u"', 'gsize_modifier': '""', 'gssize_format': '"i"', 'gssize_modifier': '""'}
w64 = {'glib_void_p': '8', 'glib_long': '8', 'glib_size_t': '8', 'glib_ssize_t': '8',
       'glongbits': '64', 'gsizebits': '64', 'gintbits': '64',
       'glib_intptr_type_define': 'long', 'glib_size_type_define': 'long', 'glib_msize_type': 'LONG',
       'gintptr_format': '"li"', 'gintptr_modifier': '"l"', 'guintptr_format': '"lu"',
       'gsize_format': '"lu"', 'gsize_modifier': '"l"', 'gssize_format': '"li"', 'gssize_modifier': '"l"'}
defined = {'GLIB_HAVE_ALLOCA_H': '1', 'GLIB_STATIC_COMPILATION': '1', 'GLIB_USING_SYSTEM_PRINTF': '1'}

def fill(line, d):
    for k, x in d.items():
        line = line.replace('@' + k + '@', x)
    return line

res, run = [], []
def flush():
    if run:
        res.append('#ifdef GLIB_C4_WORD64')
        res.extend(fill(l, w64) for l in run)
        res.append('#else')
        res.extend(fill(l, w32) for l in run)
        res.append('#endif')
        run.clear()
for line in open(glib + '/glib/glibconfig.h.in').read().split('\n'):
    m = re.match(r'#mesondefine (\w+)', line)
    if m:
        n = m.group(1)
        line = f'#define {n} {defined[n]}' if n in defined else f'/* #undef {n} */'
    line = fill(line, both)
    if fill(line, w32) != line:
        # guint is 32 bits at both sizes, gint the word: GUINT_TO_BE is not GINT_TO_BE's width
        if 'GUINT_TO' in line: line = line.replace('@gintbits@', '32'); flush(); res.append(line); continue
        run.append(line)
        continue
    flush()
    if line == 'typedef signed int gint32;':
        res += ['#ifdef __c4_int32__', 'typedef __c4_int32 gint32;   /* int is the word, 64 bits at 64 */', '#else', line, '#endif']
        continue
    res.append(line)
flush()
s = '\n'.join(res)
s = s.replace(' * This is a generated file.  Please modify \'glibconfig.h.in\'',
  ' * Made by c4/mkglibconfig.py from glibconfig.h.in, for C4IX (32 and 64 bits) and gcc -m32')
s = s.replace('#include <limits.h>\n', '#include <limits.h>\n\n#if defined(__c4_word__) && __c4_word__ == 8\n#define GLIB_C4_WORD64 1\n#endif\n\n', 1)
left = [l for l in s.split('\n') if re.search(r'@\w+@', l)]
assert not left, left
open(out + '/glibconfig.h', 'w', newline='\n').write(s)

vis = glib + '/tools/gen-visibility-macros.py'
subprocess.run([sys.executable, vis, '.'.join(ver), 'versions-macros', glib + '/glib/gversionmacros.h.in', out + '/gversionmacros.h'], check=True)
subprocess.run([sys.executable, vis, '.'.join(ver), 'visibility-macros', 'GLIB', out + '/glib-visibility.h'], check=True)
print('glib', '.'.join(ver))
