param(
    [string]$RomPath = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\Pokemon Origin HeartGold Version (EN).nds"
)

$code = @"
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

public class NarcTextProbe {
    public static void Probe(string romPath, uint narcOffset, int[] fileIds) {
        using (var fs = new FileStream(romPath, FileMode.Open, FileAccess.Read, FileShare.Read))
        using (var br = new BinaryReader(fs)) {
            fs.Seek(narcOffset + 16, SeekOrigin.Begin); // skip NARC header (16 bytes)
            // BTAF
            string btaf = Encoding.ASCII.GetString(br.ReadBytes(4));
            uint btafSize = br.ReadUInt32();
            uint numFiles = br.ReadUInt32();
            uint[] starts = new uint[numFiles];
            uint[] ends = new uint[numFiles];
            for (int i = 0; i < numFiles; i++) {
                starts[i] = br.ReadUInt32();
                ends[i] = br.ReadUInt32();
            }
            // BTNF
            fs.Seek(narcOffset + 16 + btafSize, SeekOrigin.Begin);
            string btnf = Encoding.ASCII.GetString(br.ReadBytes(4));
            uint btnfSize = br.ReadUInt32();
            // GMIF
            long gmifDataStart = narcOffset + 16 + btafSize + btnfSize + 8;

            foreach (int fid in fileIds) {
                if (fid < 0 || fid >= numFiles) continue;
                uint fStart = starts[fid];
                uint fSize = ends[fid] - fStart;
                Console.WriteLine(string.Format("=== File {0} (size={1}) ===", fid, fSize));
                if (fSize < 4) continue;
                fs.Seek(gmifDataStart + fStart, SeekOrigin.Begin);
                byte[] data = br.ReadBytes((int)fSize);

                ushort numStrings = BitConverter.ToUInt16(data, 0);
                ushort seed = BitConverter.ToUInt16(data, 2);
                Console.WriteLine(string.Format("  numStrings={0}, seed=0x{1:X4}", numStrings, seed));

                int showCount = Math.Min((int)numStrings, 8);
                for (int s = 0; s < showCount; s++) {
                    uint key = (uint)((seed * 0x2FD) & 0xFFFF);
                    uint key2 = (uint)((key * (s + 1)) & 0xFFFF);
                    uint fullKey = key2 | (key2 << 16);
                    uint strOff = BitConverter.ToUInt32(data, 4 + s * 8) ^ fullKey;
                    uint strLen = BitConverter.ToUInt32(data, 4 + s * 8 + 4) ^ fullKey;

                    Console.Write(string.Format("  [{0}] off=0x{1:X} len={2}: ", s, strOff, strLen));
                    if (strOff + strLen * 2 > data.Length || strLen > 200) {
                        Console.WriteLine("INVALID/HUGE");
                        continue;
                    }

                    // Decrypt string with standard Gen 4 key: (0x91BD3 * (s + 1)) & 0xFFFF, += 0x493D
                    ushort skey = (ushort)((0x91BD3 * (s + 1)) & 0xFFFF);
                    StringBuilder hex = new StringBuilder();
                    StringBuilder ascii = new StringBuilder();
                    int maxChars = (int)Math.Min(strLen, 40);
                    for (int c = 0; c < maxChars; c++) {
                        ushort ch = (ushort)(BitConverter.ToUInt16(data, (int)(strOff + c * 2)) ^ skey);
                        skey = (ushort)((skey + 0x493D) & 0xFFFF);
                        hex.AppendFormat("{0:X4} ", ch);
                        // Also check standard HGSS EN charmap: 0x012B='A'.., 0x0145='a'.., 0x01DE=' '
                        if (ch >= 0x012B && ch <= 0x0144) ascii.Append((char)('A' + (ch - 0x012B)));
                        else if (ch >= 0x0145 && ch <= 0x015E) ascii.Append((char)('a' + (ch - 0x0145)));
                        else if (ch >= 0x0121 && ch <= 0x012A) ascii.Append((char)('0' + (ch - 0x0121)));
                        else if (ch == 0x01DE) ascii.Append(' ');
                        else if (ch == 0xFFFF) ascii.Append("\\0");
                        else if (ch >= 0x0020 && ch <= 0x007E) ascii.Append((char)ch);
                        else ascii.Append('.');
                    }
                    Console.WriteLine(ascii.ToString() + "  |  " + hex.ToString());
                }
            }
        }
    }
}
"@

Add-Type -TypeDefinition $code
[NarcTextProbe]::Probe($RomPath, 0x874D000, @(0, 1, 2, 10, 237, 238, 720, 750))
