import struct, zlib, os, sys

path = r"c:\Users\tobyroman\Desktop\RO_Offline\client\data.grf"
out_dir = r"c:\Users\tobyroman\Desktop\RO_Offline\tools\grf_sys_extract"
os.makedirs(out_dir, exist_ok=True)

with open(path, "rb") as f:
    data = f.read()

sig = data[:15]
print("sig", sig)
# GRF 0x200 header
# 0:16 signature, 16:4 key, 20:4 fileTableOffset, 24:4 seed, 28:4 filesCount
key, ftoff, seed, fcount = struct.unpack_from("<IIII", data, 16)
print(hex(key), "ftoff", ftoff, "seed", seed, "fcount_raw", fcount)
version = key >> 8
print("version", hex(version))
# For 0x200, real file count = fcount - 7 - seed? Actually:
# file_count = filesCount - 7
real_count = fcount - 7
print("real_count", real_count)

# file table at ftoff+46? Actually offset is from after header start...
# Standard: file table starts at fileTableOffset + 46 (header size) for some libs
# Tokeiburu: HeaderSize=46, table at FileTableOffset+HeaderSize

header_size = 46
table_off = ftoff + header_size
# table begins with compressed size, uncompressed size
comp_size, uncomp_size = struct.unpack_from("<II", data, table_off)
print("table comp", comp_size, "uncomp", uncomp_size)
comp = data[table_off+8:table_off+8+comp_size]
try:
    table = zlib.decompress(comp)
except Exception as e:
    print("decompress fail", e)
    # try without size header variant
    sys.exit(1)

print("table len", len(table))
# Parse entries - for 0x200 each entry: name\0, then 4 uints: compressed, compressed_aligned, uncompressed, flags, offset? 
# Actually: null-terminated name, then packed_size, length_aligned, real_size, flags, position

pos = 0
found = []
while pos < len(table) and len(found) < 500000:
    z = table.find(b"\x00", pos)
    if z < 0: break
    name = table[pos:z]
    pos = z + 1
    if pos + 17 > len(table):
        break
    packed_size, length_aligned, real_size, flags, offset = struct.unpack_from("<IIIIB", table, pos)[:5] if False else struct.unpack_from("<IIII", table, pos)
    # flags is mixed - structure is 4+4+4+1+4 = 17 bytes: packed, aligned, real, type, offset
    packed_size, length_aligned, real_size, typ, offset = struct.unpack_from("<IIIBi", table, pos) if False else None
    packed_size, length_aligned, real_size, flags, offset = struct.unpack_from("<IIII I".replace(" ",""), table, pos)
    # Correct 0x200: uint32 compressed_size, uint32 compressed_size_aligned, uint32 real_size, uint8 flags, uint32 offset = 17 bytes
    packed_size, length_aligned, real_size, flags, offset = struct.unpack_from("<IIIBixxx", table, pos) if False else struct.unpack_from("<IIIBi", table, pos)
    pos += 17
    try:
        n = name.decode("euc-kr", errors="replace")
    except:
        n = repr(name)
    if b"PrivateAirplane" in name or b"privateairplane" in name.lower() or "Airplane" in n:
        found.append((n, packed_size, real_size, flags, offset))
        print("FOUND", n, "flags", flags, "off", offset, "real", real_size)

print("total airplane matches", len(found))
for n, packed_size, real_size, flags, offset in found:
    # data starts at header_size + offset for type file
    start = header_size + offset
    blob = data[start:start+packed_size]
    if flags & 1:  # check cycle / compressed
        try:
            blob = zlib.decompress(blob)
        except Exception as e:
            # try decompress regardless
            try:
                blob = zlib.decompress(blob)
            except Exception as e2:
                print("fail decompress", n, e2)
                continue
    else:
        try:
            blob = zlib.decompress(blob)
        except:
            pass
    safe = n.replace("\\","_").replace("/","_").replace(" ","_")
    outp = os.path.join(out_dir, safe)
    with open(outp, "wb") as o:
        o.write(blob)
    print("wrote", outp, len(blob), "head", blob[:20])
