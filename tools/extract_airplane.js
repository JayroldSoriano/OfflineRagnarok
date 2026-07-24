const fs = require('fs');
const zlib = require('zlib');
const path = require('path');

const grfPath = String.raw`c:\Users\tobyroman\Desktop\RO_Offline\client\data.grf`;
const outDir = String.raw`c:\Users\tobyroman\Desktop\RO_Offline\tools\grf_sys_extract`;
fs.mkdirSync(outDir, { recursive: true });

const fd = fs.openSync(grfPath, 'r');
function read(off, len) {
  const buf = Buffer.alloc(len);
  fs.readSync(fd, buf, 0, len, off);
  return buf;
}

const header = read(0, 46);
console.log('sig', header.slice(0, 15).toString('ascii'));
const key = header.readUInt32LE(16);
const ftoff = header.readUInt32LE(20);
const seed = header.readUInt32LE(24);
const fcount = header.readUInt32LE(28);
console.log({ key: key.toString(16), ftoff, seed, fcount, version: (key >> 8).toString(16) });

const headerSize = 46;
const tableOff = ftoff + headerSize;
const sizes = read(tableOff, 8);
const compSize = sizes.readUInt32LE(0);
const uncompSize = sizes.readUInt32LE(4);
console.log({ compSize, uncompSize, tableOff });

const comp = read(tableOff + 8, compSize);
let table;
try {
  table = zlib.inflateSync(comp);
} catch (e) {
  console.error('table decompress failed', e.message);
  process.exit(1);
}
console.log('table len', table.length);

let pos = 0;
const found = [];
while (pos < table.length) {
  let z = table.indexOf(0, pos);
  if (z < 0) break;
  const nameBuf = table.slice(pos, z);
  pos = z + 1;
  if (pos + 17 > table.length) break;
  const packedSize = table.readUInt32LE(pos);
  const aligned = table.readUInt32LE(pos + 4);
  const realSize = table.readUInt32LE(pos + 8);
  const flags = table.readUInt8(pos + 12);
  const offset = table.readUInt32LE(pos + 13);
  pos += 17;
  const name = nameBuf.toString('latin1');
  if (/PrivateAirplane/i.test(name)) {
    found.push({ name, packedSize, aligned, realSize, flags, offset });
  }
}

console.log('matches', found.length);
for (const e of found) {
  console.log(e);
  const start = headerSize + e.offset;
  let blob = read(start, e.packedSize);
  try {
    blob = zlib.inflateSync(blob);
  } catch (_) {}
  const safe = e.name.replace(/[\\\/]/g, '_');
  const out = path.join(outDir, safe);
  fs.writeFileSync(out, blob);
  console.log('wrote', out, blob.length, 'head', [...blob.slice(0, 16)]);
}

fs.closeSync(fd);
