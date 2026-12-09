param(
    [string]$RomPath = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\Pokemon Origin HeartGold Version (EN).nds"
)

$code = @"
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

public class NarcScanner {
    public static void Scan(string romPath, uint narcOffset) {
        using (var fs = new FileStream(romPath, FileMode.Open, FileAccess.Read, FileShare.Read))
        using (var br = new BinaryReader(fs)) {
            fs.Seek(narcOffset + 16, SeekOrigin.Begin);
            br.ReadBytes(4); // BTAF
            uint btafSize = br.ReadUInt32();
            uint numFiles = br.ReadUInt32();
            uint[] starts = new uint[numFiles];
            uint[] ends = new uint[numFiles];
            for (int i = 0; i < numFiles; i++) {
                starts[i] = br.ReadUInt32();
                ends[i] = br.ReadUInt32();
            }
            fs.Seek(narcOffset + 16 + btafSize, SeekOrigin.Begin);
            br.ReadBytes(4); // BTNF
            uint btnfSize = br.ReadUInt32();
            long gmifDataStart = narcOffset + 16 + btafSize + btnfSize + 8;

            int totalStrings = 0;
            int compressedStrings = 0;
            int nonZeroSeeds = 0;
            var charCounts = new Dictionary<ushort, int>();
            var ctrlCodes = new Dictionary<ushort, int>();
            var emptyFiles = 0;

            for (int fid = 0; fid < numFiles; fid++) {
                uint fSize = ends[fid] - starts[fid];
                if (fSize < 4) { emptyFiles++; continue; }
                fs.Seek(gmifDataStart + starts[fid], SeekOrigin.Begin);
                byte[] data = br.ReadBytes((int)fSize);

                ushort numStrings = BitConverter.ToUInt16(data, 0);
                ushort seed = BitConverter.ToUInt16(data, 2);
                if (seed != 0) nonZeroSeeds++;
                totalStrings += numStrings;

                for (int s = 0; s < numStrings; s++) {
                    uint key = (uint)((seed * 0x2FD) & 0xFFFF);
                    uint key2 = (uint)((key * (s + 1)) & 0xFFFF);
                    uint fullKey = key2 | (key2 << 16);
                    uint strOff = BitConverter.ToUInt32(data, 4 + s * 8) ^ fullKey;
                    uint strLen = BitConverter.ToUInt32(data, 4 + s * 8 + 4) ^ fullKey;

                    ushort skey = (ushort)((0x91BD3 * (s + 1)) & 0xFFFF);
                    int c = 0;
                    while (c < strLen) {
                        ushort ch = (ushort)(BitConverter.ToUInt16(data, (int)(strOff + c * 2)) ^ skey);
                        skey = (ushort)((skey + 0x493D) & 0xFFFF);
                        c++;

                        if (c == 1 && ch == 0xF100) {
                            compressedStrings++;
                            break;
                        }
                        if (ch == 0xFFFF) break;
                        if (ch == 0xFFFE) {
                            if (c + 1 < strLen) {
                                ushort code = (ushort)(BitConverter.ToUInt16(data, (int)(strOff + c * 2)) ^ skey);
                                skey = (ushort)((skey + 0x493D) & 0xFFFF); c++;
                                ushort argc = (ushort)(BitConverter.ToUInt16(data, (int)(strOff + c * 2)) ^ skey);
                                skey = (ushort)((skey + 0x493D) & 0xFFFF); c++;
                                if (!ctrlCodes.ContainsKey(code)) ctrlCodes[code] = 0;
                                ctrlCodes[code]++;
                                for (int a = 0; a < argc && c < strLen; a++) {
                                    skey = (ushort)((skey + 0x493D) & 0xFFFF); c++;
                                }
                            }
                            continue;
                        }
                        if (!charCounts.ContainsKey(ch)) charCounts[ch] = 0;
                        charCounts[ch]++;
                    }
                }
            }

            Console.WriteLine(string.Format("Files: {0} (empty: {1}) | Total strings: {2} | Compressed (0xF100): {3} | Non-zero seeds: {4}", numFiles, emptyFiles, totalStrings, compressedStrings, nonZeroSeeds));
            Console.WriteLine("Unique char codes: " + charCounts.Count);
            Console.WriteLine("Unique control codes (0xFFFE): " + ctrlCodes.Count);

            var sortedChars = new List<KeyValuePair<ushort, int>>(charCounts);
            sortedChars.Sort((a, b) => a.Key.CompareTo(b.Key));
            Console.WriteLine("Char code ranges / samples (count > 50 or outside 0x0121..0x01FF):");
            int extra = 0;
            foreach (var kv in sortedChars) {
                if (kv.Key < 0x0121 || kv.Key > 0x01FF) {
                    if (extra < 40) Console.Write(string.Format("0x{0:X4}({1}) ", kv.Key, kv.Value));
                    extra++;
                }
            }
            Console.WriteLine("\nTotal unique codes outside 0x0121..0x01FF: " + extra);
        }
    }
}
"@

Add-Type -TypeDefinition $code
[NarcScanner]::Scan($RomPath, 0x874D000)
