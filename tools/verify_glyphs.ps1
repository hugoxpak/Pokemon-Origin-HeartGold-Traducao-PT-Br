param(
    [string]$RomPath = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\Pokemon Origin HeartGold Version (EN).nds"
)

$code = @"
using System;
using System.IO;
using System.Text;

public class VerifyGlyphs {
    public static void Run(string romPath, uint fontNarcOff, int[] codes) {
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

            // In Gen 4 NFTR/NTR fonts, char code C uses glyph index (C - 1) OR C?
            // Let's test on 0x012B ('A') and 0x0188 ('e-acute')!
            foreach (int c in codes) {
                int g = c - 1;
                int baseOff = (int)hdrSz + g * 64;
                int w = f0[widthOff + g];
                Console.WriteLine(string.Format("=== CharCode 0x{0:X4} (glyph idx 0x{1:X4}, w={2}) ===", c, g, w));
                for (int y = 0; y < 14; y++) {
                    StringBuilder sb = new StringBuilder();
                    int ty = y / 8; int py = y % 8;
                    for (int x = 0; x < Math.Max(w, 8); x++) {
                        int tx = x / 8; int px = x % 8;
                        int tileOff = baseOff + (ty * 2 + tx) * 16;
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
# Test 'A'(0x012B), 'a'(0x0145), and our mapped Portuguese accents:
# À(015F), Á(0160), Â(0161), Ã(0162), Ç(0166), É(0168), Ê(0169), Í(016C), Ó(0172), Ô(0173), Õ(0174), Ú(0179)
# à(017F), á(0180), â(0181), ã(0182), ç(0186), é(0188), ê(0189), í(018C), ó(0192), ô(0193), õ(0194), ú(0199)
[VerifyGlyphs]::Run($RomPath, 0x8385600, @(0x019D, 0x019E, 0x019F, 0x01A0, 0x01A1, 0x01A2, 0x01A3, 0x01A4, 0x01A5, 0x01A6, 0x01A7, 0x01A8, 0x01A9, 0x01AA))
