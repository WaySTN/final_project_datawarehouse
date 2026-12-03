// Membuat JWT untuk dashboard (dipakai saat Cube berjalan di mode produksi).
// Jalankan dari folder cube:  npm run token
// Secret dibaca dari cube/.env (CUBEJS_API_SECRET). Jangan pernah menaruh secret di folder web/.
import fs from 'node:fs';
import jwt from 'jsonwebtoken';
const env = Object.fromEntries(fs.readFileSync('.env', 'utf8').split(/\r?\n/)
  .filter((l) => l.includes('=') && !l.trim().startsWith('#')).map((l) => [l.slice(0, l.indexOf('=')).trim(), l.slice(l.indexOf('=') + 1).trim()]));
const secret = process.env.CUBEJS_API_SECRET || env.CUBEJS_API_SECRET;
if (!secret) { console.error('CUBEJS_API_SECRET tidak ditemukan di .env'); process.exit(1); }
console.log(jwt.sign({ peran: 'viewer' }, secret, { algorithm: 'HS256', expiresIn: '2h' }));
