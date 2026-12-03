// Menguji keamanan mode produksi: tanpa token harus 403, dengan JWT sah harus 200.
// Jalankan dari folder cube:  npm run uji-token   (Cube harus sedang berjalan)
import fs from 'node:fs';
import jwt from 'jsonwebtoken';
const env = Object.fromEntries(fs.readFileSync('.env', 'utf8').split(/\r?\n/)
  .filter((l) => l.includes('=') && !l.trim().startsWith('#')).map((l) => [l.slice(0, l.indexOf('=')).trim(), l.slice(l.indexOf('=') + 1).trim()]));
const secret = env.CUBEJS_API_SECRET;
const url = 'http://localhost:4000/cubejs-api/v1/meta';
const cek = async (nama, auth) => {
  const r = await fetch(url, { headers: auth ? { Authorization: auth } : {} });
  console.log(nama.padEnd(22), r.status);
};
await cek('tanpa token', null);
await cek('token asal-asalan', 'abc.def.ghi');
await cek('JWT kunci salah', jwt.sign({ peran: 'viewer' }, 'kunci-salah', { expiresIn: '1h' }));
await cek('JWT sah', jwt.sign({ peran: 'viewer' }, secret, { expiresIn: '1h' }));
console.log('Di mode produksi yang benar: tiga baris pertama 403, baris terakhir 200.');
