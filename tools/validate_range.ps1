param(
    [int]$Start = 0,
    [int]$End = 10,
    [string]$EnDir = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\textos_en",
    [string]$PtDir = "C:\DEV\traducoes\Pokemon_Origin_Heartgold\textos_ptbr"
)

# Load HgssTextTool class from hgss_text.ps1 without running main action
$scriptText = Get-Content "C:\DEV\traducoes\Pokemon_Origin_Heartgold\tools\hgss_text.ps1" -Raw
$m = [regex]::Match($scriptText, '(?s)\$code = @"\r?\n(.*?)\r?\n"@')
Add-Type -TypeDefinition $m.Groups[1].Value

$ok = 0
$total = 0
for ($i = $Start; $i -le $End; $i++) {
    $total++
    $fn = "{0:D4}.txt" -f $i
    $enPath = Join-Path $EnDir $fn
    $ptPath = Join-Path $PtDir $fn
    $enLines = [System.IO.File]::ReadAllLines($enPath, [System.Text.Encoding]::UTF8)
    $ptLines = [System.IO.File]::ReadAllLines($ptPath, [System.Text.Encoding]::UTF8)
    if ($enLines.Count -ne $ptLines.Count) {
        Write-Host ("ERROR {0}: line count mismatch EN={1} PT={2}" -f $fn, $enLines.Count, $ptLines.Count)
        continue
    }
    $list = New-Object System.Collections.Generic.List[string]
    foreach ($l in $ptLines) {
        if ($l.Length -ge 7 -and $l[0] -eq '[' -and $l[5] -eq ']' -and $l[6] -eq ' ') {
            $list.Add($l.Substring(7))
        } elseif ($l.Length -ge 6 -and $l[0] -eq '[' -and $l[5] -eq ']') {
            $list.Add($l.Substring(6))
        }
    }
    try {
        $encoded = [HgssTextTool]::EncodeMsgFile($list, 0)
        $decoded = [HgssTextTool]::DecodeMsgFile($encoded)
        $mismatch = 0
        for ($s = 0; $s -lt $list.Count; $s++) {
            if ($list[$s] -ne $decoded[$s]) {
                $mismatch++
                Write-Host ("  MISMATCH {0}[{1}]: '{2}' vs '{3}'" -f $fn, $s, $list[$s], $decoded[$s])
            }
        }
        Write-Host ("{0}: {1} linhas OK | {2} bytes | mismatches={3}" -f $fn, $list.Count, $encoded.Length, $mismatch)
        if ($mismatch -eq 0) { $ok++ }
    } catch {
        Write-Host ("ERROR {0}: {1}" -f $fn, $_.Exception.InnerException.Message)
    }
}
Write-Host ("Validated {0}/{1} files cleanly." -f $ok, $total)
