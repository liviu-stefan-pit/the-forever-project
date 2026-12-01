# Copies the account's AdventureLog.lua (website sync) from WoW's SavedVariables folder to
# Documents\TheForeverProject\GuideWebExport.lua, then keeps watching and copies
# it again after every /reload or logout. Close the window to stop.
#
# Why: WoW is usually installed under Program Files, and Chrome / Edge refuse to
# open files there for a website ("contains system files"). A copy in Documents
# can be picked once on the guide site's Profile page; its Sync button then
# re-reads the same copy.
#
# Started by "Copy to Documents.bat" (in this folder). Windows PowerShell 5.1.
# Reads only that file; writes only the folder in Documents.
#
#   -WowRoot <path>   the _forever_ folder, if this script is not inside it
#   -Once             copy once and exit (no watching)
#   -IntervalSeconds  how often to check for a new export (default 2)

param(
    [string]$WowRoot,
    [switch]$Once,
    [int]$IntervalSeconds = 2
)

$ErrorActionPreference = 'Stop'
# The copy keeps its name: browsers remember the file that was chosen on the site.
$FileName = 'GuideWebExport.lua'
$SourceNames = @('AdventureLog.lua', 'GuideWebExport.lua')

function Write-Info([string]$Text) { Write-Host $Text }
function Write-Warn([string]$Text) { Write-Host $Text -ForegroundColor Yellow }

# The folder that holds WTF\ (normally World of Warcraft\_forever_). This script
# lives in _forever_\Interface\AddOns\AdventureLog, so walk up from there.
function Find-WowRoot([string]$Start) {
    $dir = $Start
    while ($dir) {
        if (Test-Path -LiteralPath (Join-Path $dir 'WTF\Account') -PathType Container) { return $dir }
        $parent = Split-Path -Parent $dir
        if (-not $parent -or $parent -eq $dir) { break }
        $dir = $parent
    }
    foreach ($base in @(${env:ProgramFiles(x86)}, $env:ProgramFiles)) {
        if (-not $base) { continue }
        $guess = Join-Path $base 'World of Warcraft\_forever_'
        if (Test-Path -LiteralPath (Join-Path $guess 'WTF\Account') -PathType Container) { return $guess }
    }
    return $null
}

# Newest WTF\Account\<account>\SavedVariables\AdventureLog.lua (or GuideWebExport.lua,
# from the old addon) with the export in it. Several accounts can exist; the one
# written last is the character played last.
function Find-Export([string]$Root) {
    $accounts = Join-Path $Root 'WTF\Account'
    $files = @(Get-ChildItem -LiteralPath $accounts -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        foreach ($name in $SourceNames) {
            $f = Join-Path $_.FullName "SavedVariables\$name"
            if (Test-Path -LiteralPath $f -PathType Leaf) { Get-Item -LiteralPath $f }
        }
    } | Sort-Object LastWriteTimeUtc -Descending)
    foreach ($f in $files) {
        if (Select-String -LiteralPath $f.FullName -Pattern 'GuideWebExportDB' -SimpleMatch -Quiet -ErrorAction SilentlyContinue) { return $f }
    }
    return $null
}

# Copy through a temp file in the target folder, so the site never reads a
# half-written file. Retries while WoW still has the source open.
function Copy-Export([System.IO.FileInfo]$Source, [string]$Target) {
    $temp = "$Target.tmp"
    $lastError = $null
    for ($try = 1; $try -le 5; $try++) {
        try {
            [System.IO.File]::Copy($Source.FullName, $temp, $true)
            if ([System.IO.File]::Exists($Target)) {
                [System.IO.File]::Replace($temp, $Target, [NullString]::Value)
            } else {
                [System.IO.File]::Move($temp, $Target)
            }
            return $true
        } catch {
            $lastError = $_.Exception.Message
            Start-Sleep -Milliseconds (400 * $try)
        }
    }
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
    Write-Warn "Could not copy $($Source.FullName): $lastError"
    return $false
}

if ($WowRoot) {
    if (-not (Test-Path -LiteralPath (Join-Path $WowRoot 'WTF\Account') -PathType Container)) {
        Write-Warn "No WTF\Account folder in $WowRoot. Pass the _forever_ folder, for example:"
        Write-Warn '  "Copy to Documents.bat" -WowRoot "C:\Program Files (x86)\World of Warcraft\_forever_"'
        exit 1
    }
    $root = (Resolve-Path -LiteralPath $WowRoot).Path
} else {
    $root = Find-WowRoot $PSScriptRoot
}
if (-not $root) {
    Write-Warn 'Could not find the WoW Forever folder (the one with WTF\Account in it).'
    Write-Warn 'Put this addon in World of Warcraft\_forever_\Interface\AddOns\AdventureLog, or run:'
    Write-Warn '  "Copy to Documents.bat" -WowRoot "C:\Program Files (x86)\World of Warcraft\_forever_"'
    exit 1
}

# MyDocuments follows OneDrive and other folder redirection.
$documents = [Environment]::GetFolderPath('MyDocuments')
if (-not $documents) { $documents = Join-Path $env:USERPROFILE 'Documents' }
$outDir = Join-Path $documents 'TheForeverProject'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$target = Join-Path $outDir $FileName

Write-Info "WoW Forever folder: $root"
Write-Info "Copy goes to:       $target"
Write-Info ''

$lastCopied = $null
$announced = $false
$warnedMissing = $false
while ($true) {
    $source = Find-Export $root
    if (-not $source) {
        if (-not $warnedMissing) {
            Write-Warn "No export yet. In game: tick AdventureLog under AddOns, log in, type /gwe, then /reload."
            $warnedMissing = $true
        }
    } elseif ($lastCopied -ne "$($source.FullName)|$($source.LastWriteTimeUtc.Ticks)") {
        # Let WoW finish writing before copying.
        Start-Sleep -Milliseconds 800
        $source = Get-Item -LiteralPath $source.FullName
        if (Copy-Export $source $target) {
            $lastCopied = "$($source.FullName)|$($source.LastWriteTimeUtc.Ticks)"
            $warnedMissing = $false
            Write-Info ("{0}  copied the export from {1} (written {2})" -f (Get-Date -Format 'HH:mm:ss'), $source.Directory.Parent.Name, $source.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))
        }
    }
    if ($Once) { break }
    if ($lastCopied -and -not $announced) {
        Write-Info ''
        Write-Info 'On the guide site: Profile > Game sync > choose this file once (Documents\TheForeverProject).'
        Write-Info 'Leave this window open while you play: every /reload or logout is copied again. Close it to stop.'
        $announced = $true
    }
    Start-Sleep -Seconds ([Math]::Max(1, $IntervalSeconds))
}
if (-not $lastCopied) { exit 1 }
exit 0
