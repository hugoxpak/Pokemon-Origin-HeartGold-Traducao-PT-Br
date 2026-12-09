param(
    [string]$RomPath = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\Pokemon Origin HeartGold Version (EN).nds"
)

$code = @"
using System;
using System.IO;
using System.Text;

public class GlyphDump {
    public static void Run(string romPath, uint fontNarcOff, int startGlyph, int endGlyph) {
        using (var fs = new FileStream(romPath, FileMode.Open, FileAccess.Read, FileShare.Read))
        using (var br = new BinaryReader(fs)) {
            fs.Seek(fontNarcOff + 16, SeekOrigin.Begin);
            br.ReadBytes(4); uint btafSize = br.ReadUInt32(); uint numFiles = br.ReadUInt32();
            uint s0 = br.ReadUInt32(); uint e0 = br.ReadUInt32();
            fs.Seek(fontNarcOff + 16 + btafSize, SeekOrigin.Begin);
            br.ReadBytes(4); uint btnfSize = br.ReadUInt32();
            long gmif = fontNarcOff + 16 + btafSize + btnfSize + 8;

            fs.Seek(gmif + s0, SeekOrigin.Begin);
            byte[] f0 = br.ReadBytes((int)(e0 - s0));
            uint hdrSz = BitConverter.ToUInt32(f0, 0);
            uint widthOff = BitConverter.ToUInt32(f0, 4);
            // Each glyph is 2x2 tiles of 8x8 pixels at 2bpp = 4 * 16 = 64 bytes
            for (int g = startGlyph; g <= endGlyph; g++) {
                int baseOff = (int)hdrSz + g * 64;
                if (baseOff + 64 > f0.Length) break;
                int w = f0[widthOff + g];
                Console.WriteLine(string.Format("--- 0x{0:X4} (w={1}) ---", g, w));
                for (int y = 0; y < 14; y++) {
                    StringBuilder sb = new StringBuilder();
                    int ty = y / 8;
                    int py = y % 8;
                    for (int x = 0; x < Math.Max(w, 8); x++) {
                        int tx = x / 8;
                        int px = x % 8;
                        int tileIdx = ty * 2 + tx;
                        int tileOff = baseOff + tileIdx * 16;
                        int byteOff = tileOff + py * 2 + (px / 4);
                        int shift = 6 - (px % 4) * 2;
                        int val = (f0[byteOff] >> shift) & 3;
                        sb.Append(val == 1 ? '#' : (val == 2 ? '.' : ' '));
                    }
                    string line = sb.ToString().TrimEnd();
                    if (line.Length > 0) Console.WriteLine("  " + line);
                }
            }
        }
    }
}
"@
Add-Type -TypeDefinition $code
[GlyphDump]::Run($RomPath, 0x8385600, 0x015F, 0x016A)
[GlyphDump]::Run($RomPath, 0x8385600, 0x017E, 0x019D)
