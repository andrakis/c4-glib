// test-glib.mjs -- make test-glib (README.md here): glib's own tests (c4/tests.txt)
// on C4IX, at 32 and at 64 bits, against gcc's 32-bit build of the same files:
// what each case says must be the same. Each test is a C4IX of its own on
// c4pc-host, with the MMU, its disk the images' with gltest added.
//
//   node ports/glib/c4/tests/test-glib.mjs [32] [64] [TEST...]   (from c4's root)

import { readFileSync, writeFileSync, mkdirSync, rmSync, copyFileSync, existsSync, statSync, renameSync } from 'node:fs';
import { execFileSync, spawn, spawnSync } from 'node:child_process';
import { join, basename } from 'node:path';
import { fileURLToPath } from 'node:url';
import { requireSlot } from '../../../../libjs/hostlock.mjs';

requireSlot('test-glib');
const C4 = fileURLToPath(new URL('../../../../', import.meta.url));
const GL = fileURLToPath(new URL('../../', import.meta.url));
const T = join(C4, '.glib/t');
mkdirSync(T, { recursive: true });
const SEED = 'R02S4e2a3f1c9d8b7a6054433221100ffeed';
// the files the tests read, beside the test program, where they look
const DATA = ['keyfiletest.ini', 'keyfile.c', 'pages.ini', 'casemap.txt', 'casefold.txt'];

const tests = readFileSync(join(GL, 'c4/tests.txt'), 'utf8').split('\n').filter(Boolean).map(l => { const [name, ...args] = l.split(' '); return { name, args }; });
const given = process.argv.slice(2);
const sizes = given.filter(a => a === '32' || a === '64');
const names = given.filter(a => !sizes.includes(a));
const list = tests.filter(t => !names.length || names.includes(t.name));
let fails = 0;
const check = (cond, what, extra = '') => {
  console.log(`test-glib: ${what} ${cond ? 'OK' : 'FAILED'}${!cond && extra ? '\n  ' + String(extra).slice(0, 1500).replace(/\n/g, '\n  ') : ''}`);
  if (!cond) fails++;
};
const argsOf = t => [t.name, '--tap', '-m', 'no-undefined', '--seed', SEED, ...t.args];
// the results, without the descriptions (some have addresses) and the notes of
// what was skipped or is expected to fail, which count as they are elsewhere
const results = out => out.replace(/\r/g, '').split('\n').filter(l => /^(not )?ok /.test(l)).map(l => l.replace(/^not ok (.*) # TODO.*/, 'ok $1').replace(/ (- |# (SKIP|TODO)).*/, ''));

// ---- gcc's answers
const host = new Map();
for (const t of list) {
  const r = spawnSync(join(C4, '.glib/host/gltest'), argsOf(t), { cwd: T, env: { ...process.env, LC_ALL: 'C', G_TEST_SRCDIR: join(GL, 'glib/tests') }, encoding: 'latin1', timeout: 120000 });
  writeFileSync(join(T, `${t.name}.host`), r.stdout || '');
  const res = results(r.stdout || '');
  host.set(t.name, { status: r.status, res });
  if (r.status !== 0 || !res.length) check(false, `gcc's ${t.name}`, `status ${r.status}\n${(r.stderr || '').slice(-600)}`);
}

// ---- C4IX's
// the images' disk (hard links) and these files on it as /bin/NAME: each
// beside what is there, in the manifest and c4ix.sizes
function disk(from, to, files) {
  if (!existsSync(to)) execFileSync('cp', ['-al', from, to]);
  const man = join(to, 'c4ix.vfs.txt'), siz = join(to, 'c4ix.sizes');
  let m = readFileSync(join(from, 'c4ix.vfs.txt'), 'utf8'), z = readFileSync(join(from, 'c4ix.sizes'), 'utf8');
  const key = /^(\s*)[a-z0-9]+: c4ix-[a-z0-9.-]+\.c4r\n/m.exec(m);       // one of /bin's
  let lines = '';
  for (const f of files) {
    const n = basename(f).replace(/^gltest.*/, 'gltest'), t = join(to, `x-${n}`);
    copyFileSync(f, t + '.new'); renameSync(t + '.new', t);
    lines += `${key[1]}${n}: x-${n}\n`;
    z += `${statSync(t).size} x-${n}\n`;
  }
  m = m.replace(key[0], key[0] + lines);
  // (never through a link to the images' own)
  for (const [p, s] of [[man, m], [siz, z]]) { writeFileSync(p + '.new', s); renameSync(p + '.new', p); }
}
const machines = {
  32: { link: './c4rlink32', lib: 'src/c4bb/images/build/lib', disk: 'src/c4bb/images/disk', host: './c4pc-host', kernel: 'src/c4bb/images/c4ix32.c4r' },
  64: { link: './c4rlink', lib: '.c4pc/d64/lib', disk: '.c4pc/disk64', host: './c4pc-host64w', kernel: '.c4pc/disk64/c4ix.c4r' },
};
process.chdir(C4);
for (const bits of sizes.length ? sizes : ['32', '64']) {
  const M = machines[bits], prog = join(T, `gltest${bits}.c4r`), d = join(T, `disk${bits}`), lib = M.lib;
  const r = spawnSync(M.link, [`.glib/${bits}/gltest.c4o`, ...tests.map(t => `.glib/${bits}/tests/${t.name}.c4o`), `.glib/${bits}/libglib.c4l`,
    `.pcre2/${bits}/libpcre2.c4l`, `${lib}/libiconv.c4l`, '-l', `${lib}/libc.c4s`, '-o', prog], { encoding: 'latin1' });
  if (r.status !== 0) { check(false, `${bits} bits: gltest links`, r.stdout + r.stderr); continue; }
  rmSync(d, { recursive: true, force: true });
  disk(M.disk, d, [prog, ...DATA.map(f => join(GL, 'glib/tests', f))]);
  let cases = 0;
  // (160 MB: C4IX unpacks its root archive beside the test, in 30 MB or so)
  const run = t => new Promise(done => {
    const p = spawn(M.host, ['-s', '--mmu', '-hz', '200', '-m', '160', '-d', d, M.kernel], { stdio: ['pipe', 'pipe', 'ignore'] });
    const out = [], timer = setTimeout(() => p.kill('SIGKILL'), 300000);
    p.stdout.on('data', b => out.push(b));
    p.on('close', () => { clearTimeout(timer); done(Buffer.concat(out).toString('latin1')); });
    p.stdin.on('error', () => {});
    p.stdin.end(`/bin/gltest ${argsOf(t).join(' ')}\necho EXIT $?\nshutdown\n`);
  });
  const queue = list.slice();
  const worker = async () => {
    for (let t; (t = queue.shift());) {
      const out = await run(t), want = host.get(t.name), got = results(out), st = /EXIT (\d+)/.exec(out);
      writeFileSync(join(T, `${t.name}.${bits}`), out);
      const i = want.res.findIndex((l, k) => l !== got[k]);
      const same = i < 0 && got.length === want.res.length && st && +st[1] === want.status;
      cases += want.res.length;
      check(same, `${bits} bits: ${t.name}, ${want.res.length} cases as gcc's`,
        i >= 0 ? `want ${want.res[i]}\ngot  ${got[i]}\n${out.slice(-700)}` : `exit status ${st && st[1]}, gcc's ${want.status}; ${got.length} cases\n${out.slice(-700)}`);
    }
  };
  await Promise.all([worker(), worker(), worker()]);             // three at once, a slot's processors
  console.log(`test-glib: ${bits} bits: ${list.length} tests, ${cases} cases`);
}
console.log(fails ? `test-glib: ${fails} FAILED (what each said is in .glib/t)` : 'test-glib: OK');
process.exit(fails ? 1 : 0);
