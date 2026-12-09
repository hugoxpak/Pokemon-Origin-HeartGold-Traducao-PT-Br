param(
    [ValidateSet("extract", "verify", "pack")]
    [string]$Mode = "extract",
    [string]$RomPath = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\Pokemon Origin HeartGold Version (EN).nds",
    [string]$TextDir = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\textos_en",
    [string]$OutRomPath = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\Pokemon Origin HeartGold Version (PT-BR).nds"
)

$code = @"
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

public class HgssTextTool {
    static Dictionary<ushort, string> _decodeMap;
    static Dictionary<string, ushort> _encodeMap;

    static HgssTextTool() {
        _decodeMap = new Dictionary<ushort, string>();
        _encodeMap = new Dictionary<string, ushort>();

        // Digits 0-9: 0x0121..0x012A
        for (int i = 0; i < 10; i++) AddMap((ushort)(0x0121 + i), ((char)('0' + i)).ToString());
        // Uppercase A-Z: 0x012B..0x0144
        for (int i = 0; i < 26; i++) AddMap((ushort)(0x012B + i), ((char)('A' + i)).ToString());
        // Lowercase a-z: 0x0145..0x015E
        for (int i = 0; i < 26; i++) AddMap((ushort)(0x0145 + i), ((char)('a' + i)).ToString());
        // Latin-1 Supplement 0x00C0..0x00FD -> 0x015F..0x019C
        for (int u = 0x00C0; u <= 0x00FD; u++) {
            AddMap((ushort)(u + 0x009F), ((char)u).ToString());
        }

        // Standard HGSS EN/EU punctuation & symbols (verified against ROM font a/0/1/6)
        AddMap(0x019F, "\u0152"); // Œ
        AddMap(0x01A0, "\u0153"); // œ
        AddMap(0x01A3, "\u00AA"); // ª
        AddMap(0x01A4, "\u00BA"); // º
        AddMap(0x01A9, "\u00A1"); // ¡
        AddMap(0x01AA, "\u00BF"); // ¿
        AddMap(0x01AB, "!");
        AddMap(0x01AC, "?");
        AddMap(0x01AD, ",");
        AddMap(0x01AE, ".");
        AddMap(0x01AF, "\u2026"); // …
        AddMap(0x01B0, "\u00B7"); // ·
        AddMap(0x01B1, "/");
        AddMap(0x01B2, "\u2018"); // ‘
        AddMap(0x01B3, "'");      // ’ / apostrophe (most common in HGSS EN)
        AddMap(0x01B4, "\u201C"); // “
        AddMap(0x01B5, "\u201D"); // ”
        AddMap(0x01B6, "\u201E"); // „
        AddMap(0x01B7, "\u00AB"); // «
        AddMap(0x01B8, "\u00BB"); // »
        AddMap(0x01B9, "(");
        AddMap(0x01BA, ")");
        AddMap(0x01BB, "\u2642"); // ♂
        AddMap(0x01BC, "\u2640"); // ♀
        AddMap(0x01BD, "+");
        AddMap(0x01BE, "-");
        AddMap(0x01BF, "*");
        AddMap(0x01C0, "#");
        AddMap(0x01C1, "=");
        AddMap(0x01C2, "&");
        AddMap(0x01C3, "~");
        AddMap(0x01C4, ":");
        AddMap(0x01C5, ";");
        AddMap(0x01D1, "%");
        AddMap(0x01D2, "@");
        AddMap(0x01DE, " ");
        AddMap(0x01E0, "{PK}");
        AddMap(0x01E1, "{MN}");
        AddMap(0x01FB, "$");      // PokéDollar symbol

        // Line breaks & page breaks
        AddMap(0xE000, "\\n");
        AddMap(0x25BC, "\\f");
        AddMap(0x25BD, "\\r");
    }

    static void AddMap(ushort code, string str) {
        if (!_decodeMap.ContainsKey(code)) _decodeMap[code] = str;
        if (!_encodeMap.ContainsKey(str)) _encodeMap[str] = code;
    }

    public static byte[] ReadNarcFromRom(string romPath, out uint narcOffset, out uint narcSize, out int fatIndex, out uint fatOffset) {
        using (var fs = new FileStream(romPath, FileMode.Open, FileAccess.Read, FileShare.Read))
        using (var br = new BinaryReader(fs)) {
            fs.Seek(0x40, SeekOrigin.Begin);
            uint fntOff = br.ReadUInt32(); uint fntSize = br.ReadUInt32();
            fatOffset = br.ReadUInt32(); uint fatSize = br.ReadUInt32();
            int fatCount = (int)(fatSize / 8);
            uint[] starts = new uint[fatCount]; uint[] ends = new uint[fatCount];
            fs.Seek(fatOffset, SeekOrigin.Begin);
            for (int i = 0; i < fatCount; i++) { starts[i] = br.ReadUInt32(); ends[i] = br.ReadUInt32(); }
            fs.Seek(fntOff, SeekOrigin.Begin);
            byte[] fnt = br.ReadBytes((int)fntSize);
            var map = new Dictionary<string, int>();
            Traverse(fnt, 0xF000, "", map);
            if (!map.ContainsKey("a/0/2/7")) throw new Exception("a/0/2/7 not found in ROM");
            fatIndex = map["a/0/2/7"];
            narcOffset = starts[fatIndex];
            narcSize = ends[fatIndex] - narcOffset;
            fs.Seek(narcOffset, SeekOrigin.Begin);
            return br.ReadBytes((int)narcSize);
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

    public static List<byte[]> UnpackNarc(byte[] narc) {
        uint btafSize = BitConverter.ToUInt32(narc, 20);
        uint numFiles = BitConverter.ToUInt32(narc, 24);
        uint[] s = new uint[numFiles]; uint[] e = new uint[numFiles];
        for (int i = 0; i < numFiles; i++) {
            s[i] = BitConverter.ToUInt32(narc, 28 + i * 8);
            e[i] = BitConverter.ToUInt32(narc, 28 + i * 8 + 4);
        }
        int btnfOff = 16 + (int)btafSize;
        uint btnfSize = BitConverter.ToUInt32(narc, btnfOff + 4);
        int gmifData = btnfOff + (int)btnfSize + 8;

        var files = new List<byte[]>((int)numFiles);
        for (int i = 0; i < numFiles; i++) {
            int sz = (int)(e[i] - s[i]);
            byte[] buf = new byte[sz];
            Buffer.BlockCopy(narc, gmifData + (int)s[i], buf, 0, sz);
            files.Add(buf);
        }
        return files;
    }

    public static byte[] PackNarc(List<byte[]> files) {
        using (var ms = new MemoryStream())
        using (var bw = new BinaryWriter(ms)) {
            int numFiles = files.Count;
            int btafSize = 12 + numFiles * 8;
            int btnfSize = 16; // minimal BTNF
            int gmifDataSize = 0;
            uint[] starts = new uint[numFiles];
            uint[] ends = new uint[numFiles];
            for (int i = 0; i < numFiles; i++) {
                starts[i] = (uint)gmifDataSize;
                gmifDataSize += files[i].Length;
                ends[i] = (uint)gmifDataSize;
                // Pad each file to 4 bytes
                while ((gmifDataSize & 3) != 0) gmifDataSize++;
            }
            int gmifSize = 8 + gmifDataSize;
            int totalSize = 16 + btafSize + btnfSize + gmifSize;

            // NARC header
            bw.Write(Encoding.ASCII.GetBytes("NARC"));
            bw.Write((ushort)0xFFFE);
            bw.Write((ushort)0x0100);
            bw.Write((uint)totalSize);
            bw.Write((ushort)16);
            bw.Write((ushort)3);

            // BTAF
            bw.Write(Encoding.ASCII.GetBytes("BTAF"));
            bw.Write((uint)btafSize);
            bw.Write((uint)numFiles);
            for (int i = 0; i < numFiles; i++) {
                bw.Write(starts[i]);
                bw.Write(ends[i]);
            }

            // BTNF
            bw.Write(Encoding.ASCII.GetBytes("BTNF"));
            bw.Write((uint)btnfSize);
            bw.Write((uint)4);
            bw.Write((ushort)0);
            bw.Write((ushort)1);

            // GMIF
            bw.Write(Encoding.ASCII.GetBytes("GMIF"));
            bw.Write((uint)gmifSize);
            for (int i = 0; i < numFiles; i++) {
                bw.Write(files[i]);
                int pad = (4 - (files[i].Length & 3)) & 3;
                for (int p = 0; p < pad; p++) bw.Write((byte)0xFF);
            }
            return ms.ToArray();
        }
    }

    static List<ushort> Decompress9Bit(List<ushort> raw) {
        // raw[0] == 0xF100, remaining words contain 9-bit packed characters
        var result = new List<ushort>();
        int bitBuf = 0;
        int bitCount = 0;
        for (int i = 1; i < raw.Count; i++) {
            ushort w = raw[i];
            if (w == 0xFFFF) break;
            bitBuf |= ((int)w << bitCount);
            bitCount += 15; // wait: in Gen 4 0xF100 uses 15-bit words (low 15 bits) or 16-bit? Let's use exact Gen 4 algorithm!
        }
        return result;
    }

    // Exact Gen 4 0xF100 9-bit decompressor (used in DPPt / HGSS)
    static List<ushort> DecodeRawString(byte[] data, uint strOff, uint strLen, int strIndex) {
        ushort skey = (ushort)((0x91BD3 * (strIndex + 1)) & 0xFFFF);
        var raw = new List<ushort>((int)strLen);
        for (int c = 0; c < strLen; c++) {
            ushort ch = (ushort)(BitConverter.ToUInt16(data, (int)(strOff + c * 2)) ^ skey);
            skey = (ushort)((skey + 0x493D) & 0xFFFF);
            raw.Add(ch);
        }
        if (raw.Count > 0 && raw[0] == 0xF100) {
            var decomp = new List<ushort>();
            int container = 0;
            int bits = 0;
            for (int i = 1; i < raw.Count; i++) {
                if (raw[i] == 0xFFFF) break;
                container |= ((raw[i] & 0x7FFF) << bits);
                bits += 15;
                while (bits >= 9) {
                    int val = container & 0x1FF;
                    container >>= 9;
                    bits -= 9;
                    if (val == 0x1FF) {
                        decomp.Add(0xFFFF);
                        return decomp;
                    }
                    decomp.Add((ushort)val);
                }
            }
            if (decomp.Count == 0 || decomp[decomp.Count - 1] != 0xFFFF) decomp.Add(0xFFFF);
            return decomp;
        }
        return raw;
    }

    public static List<string> DecodeMsgFile(byte[] data) {
        var lines = new List<string>();
        if (data.Length < 4) return lines;
        ushort numStrings = BitConverter.ToUInt16(data, 0);
        ushort seed = BitConverter.ToUInt16(data, 2);

        for (int s = 0; s < numStrings; s++) {
            uint key = (uint)((seed * 0x2FD) & 0xFFFF);
            uint key2 = (uint)((key * (s + 1)) & 0xFFFF);
            uint fullKey = key2 | (key2 << 16);
            uint strOff = BitConverter.ToUInt32(data, 4 + s * 8) ^ fullKey;
            uint strLen = BitConverter.ToUInt32(data, 4 + s * 8 + 4) ^ fullKey;

            var chars = DecodeRawString(data, strOff, strLen, s);
            var sb = new StringBuilder();
            int i = 0;
            while (i < chars.Count) {
                ushort ch = chars[i++];
                if (ch == 0xFFFF) break;
                if (ch == 0xFFFE) {
                    if (i + 1 < chars.Count) {
                        ushort code = chars[i++];
                        ushort argc = chars[i++];
                        sb.Append("{VAR:" + code.ToString("X4"));
                        for (int a = 0; a < argc && i < chars.Count; a++) {
                            sb.Append("," + chars[i++].ToString("X4"));
                        }
                        sb.Append("}");
                    } else {
                        sb.Append("{0xFFFE}");
                    }
                    continue;
                }
                string mapped;
                if (_decodeMap.TryGetValue(ch, out mapped)) {
                    sb.Append(mapped);
                } else {
                    sb.Append("{0x" + ch.ToString("X4") + "}");
                }
            }
            lines.Add(sb.ToString());
        }
        return lines;
    }

    // Exact Gen 4 0xF100 9-bit compressor (bit-exact with ARM9 0x0202703C String_Decompress!)
    // Packs 9-bit chars (<= 0x01FE) LSB-first into 15-bit words (bit 15 = 0).
    // Any remaining bits in a partial 15-bit word are filled with 1s (0x1FF) so ARM9 0x0202703C
    // stops cleanly at val == 0x1FF (either in the partial word or combined with trailing 0xFFFF).
    static List<ushort> Compress9Bit(List<ushort> chars) {
        // chars includes trailing 0xFFFF; verify all payload chars fit in 9 bits (<= 0x01FE)
        int payloadLen = chars.Count;
        if (payloadLen > 0 && chars[payloadLen - 1] == 0xFFFF) payloadLen--;
        if (payloadLen == 0) return chars; // empty string stays { 0xFFFF }
        for (int i = 0; i < payloadLen; i++) {
            if (chars[i] >= 0x01FF) return chars; // cannot compress (contains tag/newline/etc.)
        }
        var res = new List<ushort>();
        res.Add(0xF100);
        int bitBuf = 0;
        int bitCount = 0;
        for (int i = 0; i < payloadLen; i++) {
            bitBuf |= ((int)chars[i] << bitCount);
            bitCount += 9;
            while (bitCount >= 15) {
                res.Add((ushort)(bitBuf & 0x7FFF));
                bitBuf >>= 15;
                bitCount -= 15;
            }
        }
        if (bitCount > 0) {
            // Fill remaining (15 - bitCount) bits with 1s (0x1FF terminator)
            bitBuf |= (0x1FF << bitCount);
            res.Add((ushort)(bitBuf & 0x7FFF));
        }
        res.Add(0xFFFF);
        return res;
    }

    public static byte[] EncodeMsgFile(List<string> lines, ushort seed = 0, bool use9BitCompression = false) {
        int numStrings = lines.Count;
        var encodedStrings = new List<List<ushort>>(numStrings);

        for (int s = 0; s < numStrings; s++) {
            string line = lines[s];
            var chars = new List<ushort>();
            int i = 0;
            while (i < line.Length) {
                char c = line[i];
                if (c == '\\' && i + 1 < line.Length) {
                    char next = line[i + 1];
                    if (next == 'n') { chars.Add(0xE000); i += 2; continue; }
                    if (next == 'f') { chars.Add(0x25BC); i += 2; continue; }
                    if (next == 'r') { chars.Add(0x25BD); i += 2; continue; }
                }
                if (c == '{') {
                    int close = line.IndexOf('}', i + 1);
                    if (close > i) {
                        string tag = line.Substring(i + 1, close - i - 1);
                        if (tag == "PK") { chars.Add(0x01E0); i = close + 1; continue; }
                        if (tag == "MN") { chars.Add(0x01E1); i = close + 1; continue; }
                        if (tag.StartsWith("VAR:")) {
                            string[] parts = tag.Substring(4).Split(',');
                            chars.Add(0xFFFE);
                            chars.Add(Convert.ToUInt16(parts[0], 16));
                            chars.Add((ushort)(parts.Length - 1));
                            for (int p = 1; p < parts.Length; p++) {
                                chars.Add(Convert.ToUInt16(parts[p], 16));
                            }
                            i = close + 1;
                            continue;
                        }
                        if (tag.StartsWith("0x")) {
                            chars.Add(Convert.ToUInt16(tag.Substring(2), 16));
                            i = close + 1;
                            continue;
                        }
                    }
                }
                // Normal single character
                string single = c.ToString();
                ushort code;
                if (_encodeMap.TryGetValue(single, out code)) {
                    chars.Add(code);
                } else if (c == '"') {
                    // Fallback ASCII double quote -> opening/closing smart quote
                    chars.Add(0x01B4);
                } else {
                    throw new Exception(string.Format("Unsupported character '{0}' (U+{1:X4}) in string {2}: {3}", c, (int)c, s, line));
                }
                i++;
            }
            chars.Add(0xFFFF);
            if (use9BitCompression) {
                chars = Compress9Bit(chars);
            }
            encodedStrings.Add(chars);
        }

        using (var ms = new MemoryStream())
        using (var bw = new BinaryWriter(ms)) {
            bw.Write((ushort)numStrings);
            bw.Write(seed);
            uint curOff = (uint)(4 + numStrings * 8);
            for (int s = 0; s < numStrings; s++) {
                uint key = (uint)((seed * 0x2FD) & 0xFFFF);
                uint key2 = (uint)((key * (s + 1)) & 0xFFFF);
                uint fullKey = key2 | (key2 << 16);
                uint len = (uint)encodedStrings[s].Count;
                bw.Write(curOff ^ fullKey);
                bw.Write(len ^ fullKey);
                curOff += len * 2;
            }
            for (int s = 0; s < numStrings; s++) {
                ushort skey = (ushort)((0x91BD3 * (s + 1)) & 0xFFFF);
                var chars = encodedStrings[s];
                for (int c = 0; c < chars.Count; c++) {
                    bw.Write((ushort)(chars[c] ^ skey));
                    skey = (ushort)((skey + 0x493D) & 0xFFFF);
                }
            }
            return ms.ToArray();
        }
    }

    public static void ExtractAll(string romPath, string outDir) {
        Directory.CreateDirectory(outDir);
        uint narcOff, narcSz, fatOff; int fatIdx;
        byte[] narc = ReadNarcFromRom(romPath, out narcOff, out narcSz, out fatIdx, out fatOff);
        var files = UnpackNarc(narc);

        var indexSb = new StringBuilder();
        indexSb.AppendLine("# Indice dos Arquivos de Texto (a/0/2/7 - msg.narc)");
        indexSb.AppendLine("");
        indexSb.AppendLine(string.Format("Total de arquivos: **{0}**", files.Count));
        indexSb.AppendLine("");
        indexSb.AppendLine("| Arquivo | Linhas | Exemplo / Conteudo |");
        indexSb.AppendLine("| --- | ---: | --- |");

        int totalStrings = 0;
        var utf8NoBom = new UTF8Encoding(false);

        for (int i = 0; i < files.Count; i++) {
            var lines = DecodeMsgFile(files[i]);
            totalStrings += lines.Count;
            string fileName = string.Format("{0:D4}.txt", i);
            string fullPath = Path.Combine(outDir, fileName);

            using (var sw = new StreamWriter(fullPath, false, utf8NoBom)) {
                for (int s = 0; s < lines.Count; s++) {
                    sw.WriteLine(string.Format("[{0:D4}] {1}", s, lines[s]));
                }
            }

            // Build short preview
            var samples = new List<string>();
            for (int s = 0; s < lines.Count && samples.Count < 3; s++) {
                string clean = lines[s].Replace("|", "/").Trim();
                if (clean.Length > 0 && !clean.StartsWith("{VAR:")) {
                    if (clean.Length > 45) clean = clean.Substring(0, 45) + "...";
                    samples.Add(clean);
                }
            }
            string preview = samples.Count > 0 ? string.Join(" ; ", samples) : "(vazio / codigos)";
            indexSb.AppendLine(string.Format("| `{0}` | {1} | {2} |", fileName, lines.Count, preview));
        }

        string indexPath = Path.Combine(Path.GetDirectoryName(outDir), "INDICE_TEXTOS.md");
        File.WriteAllText(indexPath, indexSb.ToString(), utf8NoBom);
        Console.WriteLine(string.Format("Extracted {0} files ({1} strings) to {2}", files.Count, totalStrings, outDir));
        Console.WriteLine("Index written to " + indexPath);
    }

    public static void VerifyRoundTrip(string romPath, string textDir) {
        uint narcOff, narcSz, fatOff; int fatIdx;
        byte[] narc = ReadNarcFromRom(romPath, out narcOff, out narcSz, out fatIdx, out fatOff);
        var origFiles = UnpackNarc(narc);
        int mismatches = 0;
        int checkedStrings = 0;

        for (int i = 0; i < origFiles.Count; i++) {
            string path = Path.Combine(textDir, string.Format("{0:D4}.txt", i));
            var txtLines = ReadTxtFile(path);
            byte[] reencoded = EncodeMsgFile(txtLines, 0, i == 719);
            var origDecoded = DecodeMsgFile(origFiles[i]);
            var reDecoded = DecodeMsgFile(reencoded);
            if (origDecoded.Count != reDecoded.Count) {
                Console.WriteLine(string.Format("File {0:D4}: count mismatch {1} vs {2}", i, origDecoded.Count, reDecoded.Count));
                mismatches++;
                continue;
            }
            for (int s = 0; s < origDecoded.Count; s++) {
                checkedStrings++;
                if (origDecoded[s] != reDecoded[s]) {
                    if (mismatches < 10) {
                        Console.WriteLine(string.Format("Mismatch in {0:D4}[{1}]:\n  ORIG: {2}\n  REEN: {3}", i, s, origDecoded[s], reDecoded[s]));
                    }
                    mismatches++;
                }
            }
        }
        Console.WriteLine(string.Format("Round-trip verification complete: {0} strings checked, {1} mismatches.", checkedStrings, mismatches));
    }

    static List<string> ReadTxtFile(string path) {
        var lines = new List<string>();
        foreach (string rawLine in File.ReadAllLines(path, Encoding.UTF8)) {
            if (rawLine.Length >= 7 && rawLine[0] == '[' && rawLine[5] == ']' && rawLine[6] == ' ') {
                lines.Add(rawLine.Substring(7));
            } else if (rawLine.Length >= 6 && rawLine[0] == '[' && rawLine[5] == ']') {
                lines.Add(rawLine.Substring(6));
            }
        }
        return lines;
    }

    public static void PackToRom(string romPath, string textDir, string outRomPath) {
        uint narcOff, narcSz, fatOff; int fatIdx;
        byte[] origNarc = ReadNarcFromRom(romPath, out narcOff, out narcSz, out fatIdx, out fatOff);
        var origFiles = UnpackNarc(origNarc);
        var newFiles = new List<byte[]>(origFiles.Count);

        for (int i = 0; i < origFiles.Count; i++) {
            string path = Path.Combine(textDir, string.Format("{0:D4}.txt", i));
            if (File.Exists(path)) {
                var txtLines = ReadTxtFile(path);
                // File 0719 (Trainer Names) MUST use 0xF100 9-bit compression because ARM9 0x020725B2
                // copies trainer names into a fixed u16[8] buffer (fits up to 10 chars when 9-bit compressed).
                newFiles.Add(EncodeMsgFile(txtLines, 0, i == 719));
            } else {
                newFiles.Add(origFiles[i]);
            }
        }

        byte[] newNarc = PackNarc(newFiles);
        byte[] romBytes = File.ReadAllBytes(romPath);

        uint newStart, newEnd;
        byte[] outRom;
        if (newNarc.Length <= narcSz) {
            // Fits in-place!
            outRom = romBytes;
            Buffer.BlockCopy(newNarc, 0, outRom, (int)narcOff, newNarc.Length);
            newStart = narcOff;
            newEnd = narcOff + (uint)newNarc.Length;
        } else {
            // Append aligned to 0x200 at end of ROM and update FAT + ROM size header
            int alignedEnd = (romBytes.Length + 0x1FF) & ~0x1FF;
            int finalLen = (alignedEnd + newNarc.Length + 0x1FF) & ~0x1FF;
            outRom = new byte[finalLen];
            Buffer.BlockCopy(romBytes, 0, outRom, 0, romBytes.Length);
            Buffer.BlockCopy(newNarc, 0, outRom, alignedEnd, newNarc.Length);
            newStart = (uint)alignedEnd;
            newEnd = newStart + (uint)newNarc.Length;
            // Update total used ROM size at header 0x80
            byte[] szBytes = BitConverter.GetBytes((uint)finalLen);
            Buffer.BlockCopy(szBytes, 0, outRom, 0x80, 4);
        }

        // Update FAT entry for a/0/2/7
        int fatEntryOff = (int)fatOff + fatIdx * 8;
        Buffer.BlockCopy(BitConverter.GetBytes(newStart), 0, outRom, fatEntryOff, 4);
        Buffer.BlockCopy(BitConverter.GetBytes(newEnd), 0, outRom, fatEntryOff + 4, 4);

        // Recalculate NDS header CRC16 (0x000..0x15D -> stored at 0x15E)
        ushort crc = CalcCrc16(outRom, 0, 0x15E);
        Buffer.BlockCopy(BitConverter.GetBytes(crc), 0, outRom, 0x15E, 2);

        File.WriteAllBytes(outRomPath, outRom);
        Console.WriteLine(string.Format("Packed new ROM to {0} (a/0/2/7: 0x{1:X}..0x{2:X}, size={3} bytes)", outRomPath, newStart, newEnd, newNarc.Length));
    }

    static ushort CalcCrc16(byte[] data, int offset, int length) {
        ushort crc = 0xFFFF;
        for (int i = offset; i < offset + length; i++) {
            crc ^= data[i];
            for (int b = 0; b < 8; b++) {
                if ((crc & 1) != 0) crc = (ushort)((crc >> 1) ^ 0xA001);
                else crc >>= 1;
            }
        }
        return crc;
    }
}
"@

Add-Type -TypeDefinition $code

if ($Mode -eq "extract") {
    [HgssTextTool]::ExtractAll($RomPath, $TextDir)
} elseif ($Mode -eq "verify") {
    [HgssTextTool]::VerifyRoundTrip($RomPath, $TextDir)
} elseif ($Mode -eq "pack") {
    [HgssTextTool]::PackToRom($RomPath, $TextDir, $OutRomPath)
}
