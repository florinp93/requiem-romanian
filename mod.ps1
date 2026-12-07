# A Plague Tale: Requiem - Romanian translation 1.0.0 (unofficial)
# Installs / uninstalls the mod. Every file is checked by SHA-256 before and after.
# Text: the original is backed up in <game>\RO_mod_backup.
# Fonts: patched in place; only the overwritten bytes are backed up (a few hundred KB),
# so no multi-GB copy is made. Nothing unrecognised is touched.
param(
    [Parameter(Mandatory = $true)][ValidateSet('install', 'uninstall')][string]$Action,
    [string]$GamePath
)
$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Manifest = Get-Content -Raw -Encoding UTF8 (Join-Path $Here 'manifest.json') | ConvertFrom-Json

function Say($en, $ro) { Write-Host "$en`n  $ro" }
function Fail($en, $ro) { Write-Host ''; Write-Host "ERROR: $en" -ForegroundColor Red; Write-Host "  EROARE: $ro" -ForegroundColor Red; exit 1 }
function HashFile($p) { (Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash.ToLower() }
function IsGame($p) {
    $p -and (Test-Path -LiteralPath (Join-Path $p 'TRTEXT\tt01.pc')) -and (Test-Path -LiteralPath (Join-Path $p 'FONT\ENGLISH.DPC')) -and (Test-Path -LiteralPath (Join-Path $p 'UPDATE\UPDATED1.DPC'))
}

# Patch format: 'ROPATCH1', u32 count, then per range: u64 offset, u32 length, bytes.
function ReadPatch($path) {
    $br = New-Object IO.BinaryReader([IO.File]::OpenRead($path))
    try {
        if ([Text.Encoding]::ASCII.GetString($br.ReadBytes(8)) -ne 'ROPATCH1') { Fail "Damaged patch file: $path" "Fisier patch deteriorat: $path" }
        $count = $br.ReadUInt32()
        $list = New-Object System.Collections.ArrayList
        for ($i = 0; $i -lt $count; $i++) {
            $off = [long]$br.ReadUInt64(); $len = [int]$br.ReadUInt32()
            [void]$list.Add(@($off, $br.ReadBytes($len)))
        }
        return , $list
    } finally { $br.Close() }
}
function WritePatch($path, $ranges) {
    $bw = New-Object IO.BinaryWriter([IO.File]::Create($path))
    try {
        $bw.Write([Text.Encoding]::ASCII.GetBytes('ROPATCH1')); $bw.Write([uint32]$ranges.Count)
        foreach ($r in $ranges) { $bw.Write([uint64]$r[0]); $bw.Write([uint32]$r[1].Length); $bw.Write($r[1]) }
    } finally { $bw.Close() }
}
function ReadRanges($file, $ranges) {  # current bytes at the same offsets
    $fs = [IO.File]::OpenRead($file)
    try {
        $out = New-Object System.Collections.ArrayList
        foreach ($r in $ranges) {
            $buf = New-Object byte[] $r[1].Length
            [void]$fs.Seek($r[0], 'Begin'); $n = 0
            while ($n -lt $buf.Length) { $k = $fs.Read($buf, $n, $buf.Length - $n); if ($k -le 0) { break }; $n += $k }
            [void]$out.Add(@($r[0], $buf))
        }
        return , $out
    } finally { $fs.Close() }
}
function ApplyRanges($file, $ranges) {
    $fs = [IO.File]::Open($file, 'Open', 'ReadWrite')
    try { foreach ($r in $ranges) { [void]$fs.Seek($r[0], 'Begin'); $fs.Write($r[1], 0, $r[1].Length) } } finally { $fs.Close() }
}

# ---- locate the game folder
if (-not (IsGame $GamePath)) {
    foreach ($c in @($Here, (Split-Path -Parent $Here))) { if (IsGame $c) { $GamePath = $c; break } }
}
if (-not (IsGame $GamePath)) {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Select the game folder (contains APlagueTaleRequiem_x64.exe) / Alege folderul jocului'
    if ($dlg.ShowDialog() -eq 'OK') { $GamePath = $dlg.SelectedPath }
}
if (-not (IsGame $GamePath)) { Fail 'Game folder not found (it must contain TRTEXT, FONT and UPDATE).' 'Folderul jocului nu a fost gasit (trebuie sa contina TRTEXT, FONT si UPDATE).' }
Say "Game folder: $GamePath" "Folderul jocului: $GamePath"
$Backup = Join-Path $GamePath 'RO_mod_backup'
Say 'Checking game files (this can take a minute)...' 'Se verifica fisierele jocului (poate dura un minut)...'

# ---- check the current state of every file
$state = @{}
foreach ($f in $Manifest.files) {
    $h = HashFile (Join-Path $GamePath $f.game_path)
    if ($h -eq $f.original_sha256) { $state[$f.game_path] = 'original' }
    elseif ($h -eq $f.modded_sha256) { $state[$f.game_path] = 'modded' }
    else { $state[$f.game_path] = 'unknown' }
}
function BackupPath($f) {
    $name = [IO.Path]::GetFileName($f.game_path)
    if ($f.kind -eq 'patch') { $name += '.restore' }
    Join-Path $Backup $name
}

if ($Action -eq 'install') {
    foreach ($f in $Manifest.files) {
        if ($state[$f.game_path] -eq 'unknown') {
            Fail "$($f.game_path) does not match the game version this mod was made for (game updated, or another mod installed). Nothing was changed." "$($f.game_path) nu corespunde versiunii jocului pentru care a fost facut modul (joc actualizat sau alt mod instalat). Nu s-a modificat nimic."
        }
    }
    New-Item -ItemType Directory -Force -Path $Backup | Out-Null
    # back up everything first; nothing is written to the game until all backups are verified
    foreach ($f in $Manifest.files) {
        if ($state[$f.game_path] -ne 'original') { continue }
        $target = Join-Path $GamePath $f.game_path; $bak = BackupPath $f
        if ($f.kind -eq 'replace') {
            Copy-Item -LiteralPath $target -Destination $bak -Force
            if ((HashFile $bak) -ne $f.original_sha256) { Fail "Could not make a verified backup of $($f.game_path). Nothing was changed." "Nu s-a putut face o copie de siguranta verificata pentru $($f.game_path). Nu s-a modificat nimic." }
        } else {
            $orig = ReadRanges $target (ReadPatch (Join-Path $Here $f.source))
            WritePatch $bak $orig
            $chk = ReadPatch $bak
            for ($i = 0; $i -lt $orig.Count; $i++) {
                if ($chk[$i][0] -ne $orig[$i][0] -or -not [Linq.Enumerable]::SequenceEqual([byte[]]$chk[$i][1], [byte[]]$orig[$i][1])) {
                    Fail "Could not make a verified backup of $($f.game_path). Nothing was changed." "Nu s-a putut face o copie de siguranta verificata pentru $($f.game_path). Nu s-a modificat nimic."
                }
            }
        }
    }
    foreach ($f in $Manifest.files) {
        if ($state[$f.game_path] -eq 'modded') { Say "$($f.game_path): already installed" "$($f.game_path): deja instalat"; continue }
        $target = Join-Path $GamePath $f.game_path; $src = Join-Path $Here $f.source
        if ($f.kind -eq 'replace') {
            $tmp = "$target.ro_tmp"
            Copy-Item -LiteralPath $src -Destination $tmp -Force
            if ((HashFile $tmp) -ne $f.modded_sha256) { Remove-Item -LiteralPath $tmp; Fail "Damaged mod file $($f.source). Nothing was changed for this file." "Fisierul modului $($f.source) este deteriorat. Fisierul nu a fost modificat." }
            Move-Item -LiteralPath $tmp -Destination $target -Force
        } else {
            ApplyRanges $target (ReadPatch $src)
        }
        if ((HashFile $target) -ne $f.modded_sha256) {
            if ($f.kind -eq 'patch') { ApplyRanges $target (ReadPatch (BackupPath $f)) } else { Copy-Item -LiteralPath (BackupPath $f) -Destination $target -Force }
            Fail "Check failed for $($f.game_path); the original was put back." "Verificarea a esuat pentru $($f.game_path); originalul a fost pus la loc."
        }
        Say "$($f.game_path): installed" "$($f.game_path): instalat"
    }
    Write-Host ''
    Say 'Done. In the game, set the text/subtitle language to English to see Romanian.' 'Gata. In joc, alege limba English pentru text si subtitrari ca sa vezi romana.'
} else {
    foreach ($f in $Manifest.files) {
        $target = Join-Path $GamePath $f.game_path
        if ($state[$f.game_path] -eq 'original') { Say "$($f.game_path): already original" "$($f.game_path): deja original"; continue }
        $bak = BackupPath $f
        if ($state[$f.game_path] -eq 'unknown' -or -not (Test-Path -LiteralPath $bak)) {
            Fail "No valid backup for $($f.game_path). Use Steam/GOG 'Verify integrity of game files' instead." "Nu exista o copie valida pentru $($f.game_path). Foloseste 'Verify integrity of game files' din Steam/GOG."
        }
        if ($f.kind -eq 'patch') { ApplyRanges $target (ReadPatch $bak) } else { Copy-Item -LiteralPath $bak -Destination $target -Force }
        if ((HashFile $target) -ne $f.original_sha256) { Fail "Restore check failed for $($f.game_path). Use Steam/GOG 'Verify integrity of game files'." "Restaurarea a esuat pentru $($f.game_path). Foloseste 'Verify integrity of game files' din Steam/GOG." }
        Say "$($f.game_path): restored" "$($f.game_path): restaurat"
    }
    Write-Host ''
    Say 'Original files restored.' 'Fisierele originale au fost restaurate.'
}
