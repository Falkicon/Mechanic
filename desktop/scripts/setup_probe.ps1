<#
.SYNOPSIS
    Probes used by setup_dev_env.bat. Prints one line on stdout; never throws.

.DESCRIPTION
    -Action vcvars -Arch x86|x64
        Prints the full path of the newest vcvars32.bat / vcvars64.bat with the
        C++ build tools, or nothing. vswhere is asked first; then every edition
        under "Microsoft Visual Studio" in both Program Files roots is searched,
        which covers default VS 2022+ installs in 64-bit Program Files.

    -Action libarch -Path <file.lib>
        Prints x86, x64, arm64, mixed or unknown for a COFF archive (MSVC or
        MinGW import library) by reading the machine field of each member.
#>
param(
    [Parameter(Mandatory = $true)][ValidateSet('vcvars', 'libarch')][string]$Action,
    [string]$Arch = 'x64',
    [string]$Path = ''
)

$ErrorActionPreference = 'Stop'

function Find-VcVars([string]$arch) {
    $name = if ($arch -eq 'x86') { 'vcvars32.bat' } else { 'vcvars64.bat' }
    $roots = New-Object System.Collections.Generic.List[string]
    $pf86 = ${env:ProgramFiles(x86)}
    # ProgramW6432 is the 64-bit root even when a 32-bit shell runs this script,
    # where ProgramFiles points at Program Files (x86).
    $pf64 = $env:ProgramW6432
    if (-not $pf64) { $pf64 = $env:ProgramFiles }

    if ($pf86) {
        $vswhere = Join-Path $pf86 'Microsoft Visual Studio\Installer\vswhere.exe'
        if (Test-Path -LiteralPath $vswhere) {
            try {
                $found = & $vswhere -products * -sort -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null
                foreach ($r in @($found)) { if ($r) { $roots.Add($r.Trim()) } }
            } catch { }
        }
    }

    foreach ($pf in @($pf64, $pf86) | Select-Object -Unique) {
        if (-not $pf) { continue }
        $base = Join-Path $pf 'Microsoft Visual Studio'
        if (-not (Test-Path -LiteralPath $base)) { continue }
        # Version folders are years (2019, 2022) or major versions (18 = VS 2026).
        $versions = Get-ChildItem -LiteralPath $base -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^\d+$' } |
            Sort-Object @{ Expression = { $n = [int]$_.Name; if ($n -lt 1000) { $n + 2008 } else { $n } } } -Descending
        foreach ($v in $versions) {
            Get-ChildItem -LiteralPath $v.FullName -Directory -ErrorAction SilentlyContinue |
                ForEach-Object { $roots.Add($_.FullName) }
        }
    }

    foreach ($root in $roots) {
        $candidate = Join-Path $root (Join-Path 'VC\Auxiliary\Build' $name)
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }
    return ''
}

function Get-LibArch([string]$file) {
    $map = @{ 0x14c = 'x86'; 0x8664 = 'x64'; 0xAA64 = 'arm64' }
    if (-not $file -or -not (Test-Path -LiteralPath $file)) { return 'unknown' }
    $bytes = [System.IO.File]::ReadAllBytes($file)
    if ($bytes.Length -lt 8 -or [System.Text.Encoding]::ASCII.GetString($bytes, 0, 8) -ne "!<arch>`n") {
        return 'unknown'
    }
    $seen = @{}
    $pos = 8
    while ($pos + 60 -le $bytes.Length) {
        $memberName = [System.Text.Encoding]::ASCII.GetString($bytes, $pos, 16).Trim()
        $sizeText = [System.Text.Encoding]::ASCII.GetString($bytes, $pos + 48, 10).Trim()
        $size = 0
        if (-not [int]::TryParse($sizeText, [ref]$size) -or $size -lt 0) { return 'unknown' }
        $data = $pos + 60
        if ($data + $size -gt $bytes.Length) { return 'unknown' }
        # Skip linker members and the long-name table; "/123" names are real objects.
        if ($memberName -ne '/' -and $memberName -ne '//' -and $memberName -ne '/SYM64/' -and $size -ge 8) {
            if ($bytes[$data] -eq 0 -and $bytes[$data + 1] -eq 0 -and $bytes[$data + 2] -eq 0xFF -and $bytes[$data + 3] -eq 0xFF) {
                $machine = [BitConverter]::ToUInt16($bytes, $data + 6)   # short import / anonymous object
            } else {
                $machine = [BitConverter]::ToUInt16($bytes, $data)       # COFF file header
            }
            if ($machine -ne 0) {
                $label = $map[[int]$machine]
                if (-not $label) { $label = 'other' }
                $seen[$label] = $true
            }
        }
        $pos = $data + $size + ($size % 2)
    }
    if ($seen.Count -eq 1) {
        $only = @($seen.Keys)[0]
        if ($only -eq 'other') { return 'unknown' }
        return $only
    }
    if ($seen.Count -gt 1) { return 'mixed' }
    return 'unknown'
}

try {
    if ($Action -eq 'vcvars') { Write-Output (Find-VcVars $Arch) }
    else { Write-Output (Get-LibArch $Path) }
} catch {
    if ($Action -eq 'libarch') { Write-Output 'unknown' } else { Write-Output '' }
}
