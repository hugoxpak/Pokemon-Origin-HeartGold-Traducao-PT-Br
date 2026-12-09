param(
    [string]$RomPath = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\Pokemon Origin HeartGold Version (EN).nds"
)

$code = @"
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

public class FontAndCharCheck {
    public static void Run(string romPath) {
        using (var fs = new FileStream(romPath, FileMode.Open, FileAccess.Read, FileShare.Read))
        using (var br = new BinaryReader(fs)) {
            // Find a/0/1/6 and a/0/2/7 from FNT/FAT
            fs.Seek(0x40, SeekOrigin.Begin);
            uint fntOff = br.ReadUInt32(); uint fntSize = br.ReadUInt32();
            uint fatOff = br.ReadUInt32(); uint fatSize = br.ReadUInt32();
            int fatCount = (int)(fatSize / 8);
            uint[] starts = new uint[fatCount]; uint[] ends = new uint[fatCount];
            fs.Seek(fatOff, SeekOrigin.Begin);
            for (int i = 0; i < fatCount; i++) { starts[i] = br.ReadUInt32(); ends[i] = br.ReadUInt32(); }
            fs.Seek(fntOff, SeekOrigin.Begin);
            byte[] fnt = br.ReadBytes((int)fntSize);
            var map = new Dictionary<string, int>();
            Traverse(fnt, 0xF000, "", map);

            if (map.ContainsKey("a/0/1/6")) {
                int id = map["a/0/1/6"];
                uint off = starts[id]; uint sz = ends[id] - off;
                Console.WriteLine(string.Format("Font NARC a/0/1/6: offset=0x{0:X}, size={1}", off, sz));
                InspectFontNarc(fs, br, off);
            }
            if (map.ContainsKey("a/0/2/7")) {
                int id = map["a/0/2/7"];
                uint off = starts[id];
                CheckMsgChars(fs, br, off);
            }
        }
    }

    static void Traverse(byte[] fnt, int dirId, string prefix, Dictionary<string, int> map) {
        int idx = dirId & 0x0FFF;
        int pos = (int)BitConverter.ToUInt32(fnt, idx * 8);
        int fid = BitConverter.ToUInt16(fnt, idx * 8 + 4);
        while (pos < fnt.Length) {
            byte tl = fnt[pos++];
            if (tl == 0) break;
            bool isDir = (tl & 0x80) != 0;
            int len = tl & 0x7F;
            string name = Encoding.ASCII.GetString(fnt, pos, len);
            pos += len;
            string full = string.IsNullOrEmpty(prefix) ? name : prefix + "/" + name;
            if (isDir) {
                int sub = BitConverter.ToUInt16(fnt, pos); pos += 2;
                Traverse(fnt, sub, full, map);
            } else {
                map[full] = fid++;
            }
        }
    }

    static void InspectFontNarc(FileStream fs, BinaryReader br, uint narcOff) {
        fs.Seek(narcOff + 16, SeekOrigin.Begin);
        br.ReadBytes(4); uint btafSize = br.ReadUInt32(); uint numFiles = br.ReadUInt32();
        uint[] s = new uint[numFiles]; uint[] e = new uint[numFiles];
        for (int i = 0; i < numFiles; i++) { s[i] = br.ReadUInt32(); e[i] = br.ReadUInt32(); }
        fs.Seek(narcOff + 16 + btafSize, SeekOrigin.Begin);
        br.ReadBytes(4); uint btnfSize = br.ReadUInt32();
        long gmif = narcOff + 16 + btafSize + btnfSize + 8;
        Console.WriteLine("Font NARC files: " + numFiles);
        for (int i = 0; i < Math.Min((int)numFiles, 8); i++) {
            uint sz = e[i] - s[i];
            fs.Seek(gmif + s[i], SeekOrigin.Begin);
            byte[] hdr = br.ReadBytes((int)Math.Min(sz, 16));
            if (hdr.Length >= 16) {
                uint headerSize = BitConverter.ToUInt32(hdr, 0);
                uint widthTableOff = BitConverter.ToUInt32(hdr, 4);
                uint numGlyphs = BitConverter.ToUInt32(hdr, 8);
                byte maxW = hdr[12]; byte maxH = hdr[13]; byte glyphW = hdr[14]; byte glyphH = hdr[15];
                Console.WriteLine(string.Format("  Font[{0}]: size={1}, hdrSz={2}, widthOff=0x{3:X}, numGlyphs={4}, {5}x{6} ({7}x{8})",
                    i, sz, headerSize, widthTableOff, numGlyphs, maxW, maxH, glyphW, glyphH));
            }
        }
        // Check widths of glyphs 0x015F..0x01AA in Font[0]
        if (numFiles > 0) {
            uint sz = e[0] - s[0];
            fs.Seek(gmif + s[0], SeekOrigin.Begin);
            byte[] f0 = br.ReadBytes((int)sz);
            uint widthOff = BitConverter.ToUInt32(f0, 4);
            uint numGlyphs = BitConverter.ToUInt32(f0, 8);
            Console.WriteLine("Font[0] glyph widths for 0x015F..0x01AA (standard HGSS accented range):");
            for (int g = 0x015F; g <= 0x01AA && g < numGlyphs; g++) {
                byte w = f0[widthOff + g];
                if (w > 0) Console.Write(string.Format("{0:X4}:w{1} ", g, w));
            }
            Console.WriteLine();
        }
    }

    static void CheckMsgChars(FileStream fs, BinaryReader br, uint narcOff) {
        fs.Seek(narcOff + 16, SeekOrigin.Begin);
        br.ReadBytes(4); uint btafSize = br.ReadUInt32(); uint numFiles = br.ReadUInt32();
        uint[] s = new uint[numFiles]; uint[] e = new uint[numFiles];
        for (int i = 0; i < numFiles; i++) { s[i] = br.ReadUInt32(); e[i] = br.ReadUInt32(); }
        fs.Seek(narcOff + 16 + btafSize, SeekOrigin.Begin);
        br.ReadBytes(4); uint btnfSize = br.ReadUInt32();
        long gmif = narcOff + 16 + btafSize + btnfSize + 8;
        var counts = new SortedDictionary<ushort, int>();
        for (int fid = 0; fid < numFiles; fid++) {
            uint sz = e[fid] - s[fid];
            if (sz < 4) continue;
            fs.Seek(gmif + s[fid], SeekOrigin.Begin);
            byte[] d = br.ReadBytes((int)sz);
            ushort n = BitConverter.ToUInt16(d, 0);
            for (int st = 0; st < n; st++) {
                uint off = BitConverter.ToUInt32(d, 4 + st * 8);
                uint len = BitConverter.ToUInt32(d, 4 + st * 8 + 4);
                ushort skey = (ushort)((0x91BD3 * (st + 1)) & 0xFFFF);
                for (int c = 0; c < len; c++) {
                    ushort ch = (ushort)(BitConverter.ToUInt16(d, (int)(off + c * 2)) ^ skey);
                    skey = (ushort)((skey + 0x493D) & 0xFFFF);
                    if (c == 0 && ch == 0xF100) break;
                    if (ch == 0xFFFF) break;
                    if (ch == 0xFFFE) {
                        if (c + 2 < len) {
                            skey = (ushort)((skey + 0x493D) & 0xFFFF); c++;
                            ushort argc = (ushort)(BitConverter.ToUInt16(d, (int)(off + c * 2)) ^ skey);
                            skey = (ushort)((skey + 0x493D) & 0xFFFF); c++;
                            for (int a = 0; a < argc && c + 1 < len; a++) { skey = (ushort)((skey + 0x493D) & 0xFFFF); c++; }
                        }
                        continue;
                    }
                    if (ch >= 0x015F && ch <= 0x01FF) {
                        if (!counts.ContainsKey(ch)) counts[ch] = 0;
                        counts[ch]++;
                    }
                }
            }
        }
        Console.WriteLine("Used char codes in 0x015F..0x01FF:");
        foreach (var kv in counts) Console.Write(string.Format("0x{0:X4}({1}) ", kv.Key, kv.Value));
        Console.WriteLine();
    }
}
"@

Add-Type -TypeDefinition $code
[FontAndCharCheck]::Run($RomPath)
