param(
    [string]$RomPath = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\Pokemon Origin HeartGold Version (EN).nds"
)

$code = @"
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

public class NdsInspector {
    public struct FileEntry {
        public int Id;
        public string Path;
        public uint Start;
        public uint End;
        public uint Size { get { return End - Start; } }
    }

    public static List<FileEntry> ListFiles(string romPath) {
        var result = new List<FileEntry>();
        using (var fs = new FileStream(romPath, FileMode.Open, FileAccess.Read, FileShare.Read))
        using (var br = new BinaryReader(fs)) {
            string title = Encoding.ASCII.GetString(br.ReadBytes(12)).TrimEnd('\0');
            string code = Encoding.ASCII.GetString(br.ReadBytes(4));
            Console.WriteLine("Title: " + title + " | GameCode: " + code);

            fs.Seek(0x40, SeekOrigin.Begin);
            uint fntOffset = br.ReadUInt32();
            uint fntSize = br.ReadUInt32();
            uint fatOffset = br.ReadUInt32();
            uint fatSize = br.ReadUInt32();
            Console.WriteLine(string.Format("FNT: 0x{0:X} ({1} bytes) | FAT: 0x{2:X} ({3} bytes, {4} entries)", fntOffset, fntSize, fatOffset, fatSize, fatSize / 8));

            int fatCount = (int)(fatSize / 8);
            uint[] starts = new uint[fatCount];
            uint[] ends = new uint[fatCount];
            fs.Seek(fatOffset, SeekOrigin.Begin);
            for (int i = 0; i < fatCount; i++) {
                starts[i] = br.ReadUInt32();
                ends[i] = br.ReadUInt32();
            }

            // Read FNT
            fs.Seek(fntOffset, SeekOrigin.Begin);
            byte[] fnt = br.ReadBytes((int)fntSize);

            // Root directory is 0xF000
            var dirPaths = new Dictionary<int, string>();
            dirPaths[0xF000] = "";

            int totalDirs = BitConverter.ToUInt16(fnt, 6);
            Console.WriteLine("Total dirs in FNT: " + totalDirs);

            // Traverse recursively starting at 0xF000
            TraverseDir(fnt, 0xF000, "", starts, ends, result);
        }
        return result;
    }

    private static void TraverseDir(byte[] fnt, int dirId, string prefix, uint[] starts, uint[] ends, List<FileEntry> result) {
        int dirIdx = dirId & 0x0FFF;
        uint subTableOffset = BitConverter.ToUInt32(fnt, dirIdx * 8);
        int firstFileId = BitConverter.ToUInt16(fnt, dirIdx * 8 + 4);

        int pos = (int)subTableOffset;
        int curFileId = firstFileId;
        while (pos < fnt.Length) {
            byte typeLen = fnt[pos++];
            if (typeLen == 0) break;
            bool isDir = (typeLen & 0x80) != 0;
            int len = typeLen & 0x7F;
            string name = Encoding.ASCII.GetString(fnt, pos, len);
            pos += len;
            string fullPath = string.IsNullOrEmpty(prefix) ? name : (prefix + "/" + name);
            if (isDir) {
                int subDirId = BitConverter.ToUInt16(fnt, pos);
                pos += 2;
                TraverseDir(fnt, subDirId, fullPath, starts, ends, result);
            } else {
                result.Add(new FileEntry {
                    Id = curFileId,
                    Path = fullPath,
                    Start = starts[curFileId],
                    End = ends[curFileId]
                });
                curFileId++;
            }
        }
    }

    public static void InspectNarc(string romPath, uint offset, uint size) {
        using (var fs = new FileStream(romPath, FileMode.Open, FileAccess.Read, FileShare.Read))
        using (var br = new BinaryReader(fs)) {
            fs.Seek(offset, SeekOrigin.Begin);
            string magic = Encoding.ASCII.GetString(br.ReadBytes(4));
            ushort bom = br.ReadUInt16();
            ushort ver = br.ReadUInt16();
            uint fileSize = br.ReadUInt32();
            ushort headerSize = br.ReadUInt16();
            ushort numChunks = br.ReadUInt16();
            string btafMagic = Encoding.ASCII.GetString(br.ReadBytes(4));
            uint btafSize = br.ReadUInt32();
            uint numFiles = br.ReadUInt32();
            Console.WriteLine(string.Format("NARC: magic={0} size={1} chunks={2} btaf={3} numFiles={4}", magic, fileSize, numChunks, btafMagic, numFiles));
        }
    }
}
"@

Add-Type -TypeDefinition $code
$files = [NdsInspector]::ListFiles($RomPath)
Write-Host "Total named files: $($files.Count)"
$files | Where-Object { $_.Path -like "a/0/2/*" } | ForEach-Object {
    Write-Host ("  [{0}] {1} : offset=0x{2:X}, size={3}" -f $_.Id, $_.Path, $_.Start, $_.Size)
}

$msgNarc = $files | Where-Object { $_.Path -eq "a/0/2/7" }
if ($msgNarc) {
    Write-Host "`nInspecting a/0/2/7:"
    [NdsInspector]::InspectNarc($RomPath, $msgNarc.Start, $msgNarc.Size)
}
