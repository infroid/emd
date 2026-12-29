// A small QR code writer: bytes, lowest error correction, versions 1 to 10. Returns rows of booleans.
const EC = [0, 7, 10, 15, 20, 26, 18, 20, 24, 30, 18], BLOCKS = [0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 4], TOTAL = [0, 26, 44, 70, 100, 134, 172, 196, 242, 292, 346];
const ALIGN = [[], [], [6, 18], [6, 22], [6, 26], [6, 30], [6, 34], [6, 22, 38], [6, 24, 42], [6, 26, 46], [6, 28, 50]];
const EXP = [], LOG = [];
for (let i = 0, x = 1; i < 255; i++) { EXP[i] = x; LOG[x] = i; x = (x << 1) ^ (x & 128 ? 0x11d : 0); }
const mul = (a, b) => (a && b ? EXP[(LOG[a] + LOG[b]) % 255] : 0);
function rest(data, n) {
  let g = [1];
  for (let i = 0; i < n; i++) { const next = Array(g.length + 1).fill(0); g.forEach((c, j) => { next[j] ^= c; next[j + 1] ^= mul(c, EXP[i]); }); g = next; }
  const r = [...data, ...Array(n).fill(0)];
  for (let i = 0; i < data.length; i++) { const f = r[i]; if (f) g.forEach((c, j) => { r[i + j] ^= mul(c, f); }); }
  return r.slice(data.length);
}
export function qr(text) {
  const bytes = [...new TextEncoder().encode(text)];
  let v = 1;
  while (v < 10 && bytes.length > TOTAL[v] - EC[v] * BLOCKS[v] - (v < 10 ? 2 : 3)) v++;
  const room = TOTAL[v] - EC[v] * BLOCKS[v], bits = [];
  const put = (x, n) => { for (let i = n - 1; i >= 0; i--) bits.push((x >> i) & 1); };
  put(4, 4); put(bytes.length, v < 10 ? 8 : 16); bytes.slice(0, room - 3).forEach((b) => put(b, 8)); put(0, Math.min(4, room * 8 - bits.length));
  while (bits.length % 8) bits.push(0);
  const data = []; for (let i = 0; i < bits.length; i += 8) data.push(parseInt(bits.slice(i, i + 8).join(''), 2));
  for (let p = 0xec; data.length < room; p ^= 0xec ^ 0x11) data.push(p);
  const nb = BLOCKS[v], small = Math.floor(room / nb), longs = room % nb, blocks = [];
  for (let i = 0, at = 0; i < nb; i++) { const len = small + (i >= nb - longs ? 1 : 0); blocks.push(data.slice(at, at + len)); at += len; }
  const ecc = blocks.map((b) => rest(b, EC[v])), out = [];
  for (let i = 0; i <= small; i++) blocks.forEach((b) => i < b.length && out.push(b[i]));
  for (let i = 0; i < EC[v]; i++) ecc.forEach((e) => out.push(e[i]));
  const n = 17 + 4 * v, m = Array.from({ length: n }, () => Array(n).fill(null));
  const set = (x, y, on) => { if (x >= 0 && y >= 0 && x < n && y < n) m[y][x] = on; };
  const eye = (cx, cy) => { for (let y = -4; y <= 4; y++) for (let x = -4; x <= 4; x++) { const d = Math.max(Math.abs(x), Math.abs(y)); set(cx + x, cy + y, d !== 2 && d !== 4); } };
  eye(3, 3); eye(n - 4, 3); eye(3, n - 4);
  for (const a of ALIGN[v]) for (const b of ALIGN[v]) if (m[a][b] === null) for (let y = -2; y <= 2; y++) for (let x = -2; x <= 2; x++) set(b + x, a + y, Math.max(Math.abs(x), Math.abs(y)) !== 1);
  for (let i = 8; i < n - 8; i++) { m[6][i] ??= i % 2 === 0; m[i][6] ??= i % 2 === 0; }
  const fmt = [1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0, 0, 1, 0, 0].map(Boolean);   // level L, mask 0
  for (let i = 0; i < 15; i++) { const f = fmt[i]; if (i < 6) m[8][i] = f; else if (i === 6) m[8][7] = f; else if (i === 7) m[8][8] = f; else if (i === 8) m[7][8] = f; else m[14 - i][8] = f; if (i < 7) m[n - 1 - i][8] = f; else m[8][n - 15 + i] = f; }
  m[n - 8][8] = true;
  if (v >= 7) { let r = v; for (let i = 0; i < 12; i++) r = (r << 1) ^ ((r >> 11) * 0x1f25); const b = (v << 12) | r; for (let i = 0; i < 18; i++) { const on = !!((b >> i) & 1), a = n - 11 + (i % 3), c = Math.floor(i / 3); m[c][a] = on; m[a][c] = on; } }
  let i = 0;
  for (let x = n - 1; x > 0; x -= 2) { if (x === 6) x--; for (let k = 0; k < n; k++) { const up = ((x + 1) & 2) === 0, y = up ? n - 1 - k : k; for (const c of [x, x - 1]) if (m[y][c] === null) { const bit = i < out.length * 8 ? (out[i >> 3] >> (7 - (i & 7))) & 1 : 0; i++; m[y][c] = !!(bit ^ ((c + y) % 2 === 0 ? 1 : 0)); } } }
  return m;
}
