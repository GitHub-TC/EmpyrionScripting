#requires -Version 5.1
<#
.SYNOPSIS
  Release-Ablauf fuer EmpyrionScripting in einem Schritt.

.DESCRIPTION
  Ablauf:
    1. Preconditions: Arbeitsverzeichnis sauber, Branch master
    2. Neue Version: letzter semantischer Git-Tag + Bump (patch/minor/major)
    3. Changelog aus git log <letzter Tag>..HEAD (interaktiv, editierbar mit 'E')
    4. AssemblyInfo.cs + EmpyrionScripting_Info.yaml auf neue Version setzen,
       Commit "Release x.y.z"
    5. dotnet build -c Release (ohne PostBuildEvent, lokales steamcmd-Deployment bleibt unangetastet)
    6. Staging in publish\release\EmpyrionScripting + ZIP EmpyrionScripting.zip
       (Dateiauswahl identisch zum PostBuildEvent ins Mod-Verzeichnis)
    7. git tag + push, dann gh release create mit ZIP, Titel und Changelog

.EXAMPLE
  .\release.ps1                          # patch-Bump: 13.5.1 -> 13.5.2
  .\release.ps1 -Bump minor              # 13.6.0
  .\release.ps1 -Bump major              # 14.0.0
  .\release.ps1 -DryRun                  # alles ausser Commit/Tag/Push/gh-release testen
  .\release.ps1 -Name 'Fix teleportplayer' -NotesFile changelog.md
#>
[CmdletBinding()]
param(
  [ValidateSet('patch','minor','major')]
  [string]$Bump = 'patch',

  # Release-Titel auf GitHub (Default: interaktiv erfragen)
  [string]$Name = '',

  # Eigene Changelog-Datei statt git-log-Auszug
  [string]$NotesFile = '',

  # Alles ausser Commit/Tag/Push/gh release ausfuehren
  [switch]$DryRun,

  # Ohne Rueckfragen durchlaufen ( fuer Testlaeufe)
  [switch]$Yes
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

function Step($msg)  { Write-Host "`n--- $msg ---" -ForegroundColor Cyan }
function Info($msg)  { Write-Host $msg }
function Fail($msg)  { Write-Host $msg -ForegroundColor Red; exit 1 }
function Confirm($msg) {
  if ($Yes) { return $true }
  (Read-Host "$msg [J/N]") -match '^[jJyY]'
}

function Update-TextFile($path, $patterns) {
  # Mustert (regex, ersatz)-Paare anwenden; UTF8-BOM bleibt erhalten, wenn vorhanden.
  $bytes  = [IO.File]::ReadAllBytes($path)
  $hadBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
  $text   = [IO.File]::ReadAllText($path)
  foreach ($p in $patterns) {
    if ($p -isnot [array] -or $p.Count -ne 2) { Fail "Interner Fehler: Muster-Paare falsch uebergeben fuer $path (Element: '$p')." }
    $text = [regex]::Replace($text, $p[0], $p[1])
  }
  [IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($hadBom)))
}

# ---------------------------------------------------------------------------
# 1. Preconditions
# ---------------------------------------------------------------------------
Step 'Preconditions'
if (git status --porcelain) { Fail 'Uncommitierte Aenderungen im Arbeitsverzeichnis - zuerst committen.' }
$branch = git rev-parse --abbrev-ref HEAD
if ($branch -ne 'master') { Fail "Bitte Release von master ausfuehren (aktueller Branch: $branch)." }
git fetch origin --tags --quiet
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { Fail 'gh (GitHub CLI) nicht gefunden.' }
Info "Branch: $branch"

# ---------------------------------------------------------------------------
# 2. Neue Version bestimmen
# ---------------------------------------------------------------------------
Step 'Version'
$tags    = git tag --list '[0-9]*' --sort=-v:refname | Where-Object { $_ -match '^\d+\.\d+\.\d+$' }
$lastTag = $tags | Select-Object -First 1
if (-not $lastTag) { Fail 'Keinen Versions-Tag der Form x.y.z gefunden.' }
$parts = $lastTag -split '\.'
switch ($Bump) {
  'major' { $newVersion = '{0}.0.0'                -f ([int]$parts[0] + 1) }
  'minor' { $newVersion = '{0}.{1}.0'              -f [int]$parts[0], ([int]$parts[1] + 1) }
  'patch' { $newVersion = '{0}.{1}.{2}'            -f [int]$parts[0], [int]$parts[1], ([int]$parts[2] + 1) }
}
if ($tags -contains $newVersion) { Fail "Tag $newVersion existiert bereits." }
Info "Letzter Tag: $lastTag  ->  Neue Version: $newVersion  (Bump: $Bump)"

$commits = git log "$lastTag..HEAD" --pretty=format:'- %s'
if (-not $commits) { Info 'WARNUNG: keine Commits seit dem letzten Tag.' }

# ---------------------------------------------------------------------------
# 3. Changelog + Titel
# ---------------------------------------------------------------------------
Step 'Changelog'
$staging   = Join-Path $PSScriptRoot 'publish\release'
$modDir    = Join-Path $staging 'EmpyrionScripting'
$zipPath   = Join-Path $staging 'EmpyrionScripting.zip'
$notesPath = Join-Path $staging 'release-notes.md'
if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
New-Item -ItemType Directory -Path $modDir -Force | Out-Null

if ($NotesFile) {
  if (-not (Test-Path $NotesFile)) { Fail "NotesFile nicht gefunden: $NotesFile" }
  $notes = Get-Content $NotesFile -Raw
  Info "Changelog aus Datei: $NotesFile"
} else {
  $notes = if ($commits) { ($commits -join "`r`n") } else { '' }
  [IO.File]::WriteAllText($notesPath, $notes, (New-Object System.Text.UTF8Encoding($false)))
  if ($notes) { Write-Host $notes }
  if (-not $Yes) {
    $mode = Read-Host 'Changelog verwenden? [J] ja  [N] leer  [E] in Notepad bearbeiten'
    if ($mode -match '^[eE]') {
      Start-Process notepad -ArgumentList "`"$notesPath`"" -Wait
      $notes = Get-Content $notesPath -Raw
    } elseif ($mode -match '^[nN]') {
      $notes = ''
    }
  }
}
[IO.File]::WriteAllText($notesPath, $notes, (New-Object System.Text.UTF8Encoding($false)))

if (-not $Name) {
  if ($Yes) { $Name = "Version $newVersion" }
  else {
    $t = Read-Host "Release-Titel (Default: 'Version $newVersion')"
    $Name = if ($t) { $t } else { "Version $newVersion" }
  }
}
Info "Release-Titel: $Name"

if (-not (Confirm "Release $lastTag -> $newVersion durchfuehren$(if ($DryRun) { ' (DRYRUN: ohne Commit/Tag/Push/Release)' } else { '' })?")) {
  Fail 'Abgebrochen.'
}

# ---------------------------------------------------------------------------
# 4. Versionsdateien aktualisieren + Commit
# ---------------------------------------------------------------------------
Step 'Versionsetzung'
$assemblyInfo = Join-Path $PSScriptRoot 'EmpyrionScripting\Properties\AssemblyInfo.cs'
$infoYaml     = Join-Path $PSScriptRoot 'EmpyrionScripting\EmpyrionScripting_Info.yaml'
if (-not (Test-Path $assemblyInfo)) { Fail "nicht gefunden: $assemblyInfo" }
if (-not (Test-Path $infoYaml))     { Fail "nicht gefunden: $infoYaml" }

if ($DryRun) {
  Info 'DryRun: AssemblyInfo.cs und EmpyrionScripting_Info.yaml werden nicht geaendert.'
} else {
  Update-TextFile $assemblyInfo @(
    @('(?<=\[assembly: AssemblyVersion\(")[\d.]+(?="\)\])',    "$newVersion.0"),
    @('(?<=\[assembly: AssemblyFileVersion\(")[\d.]+(?="\)\])', "$newVersion.0")
  )
  # @( @(...) ) mit NUR EINEM Paar flattet in PowerShell die Innenliste -> Unary-Comma erzwingt Verschachtelung.
  Update-TextFile $infoYaml @(
    , @('(?m)^Version: .*$'  , "Version: $newVersion")
  )
  git add $assemblyInfo $infoYaml
  git commit -m "Release $newVersion" | Out-Null
  if ($LASTEXITCODE -ne 0) { Fail 'git commit fehlgeschlagen.' }
  Info "Commit 'Release $newVersion' angelegt."
}

# ---------------------------------------------------------------------------
# 5. Release-Build
# ---------------------------------------------------------------------------
Step 'Build'
# PostBuildEvent unterdruecken: das lokale steamcmd-Mod-Verzeichnis bleibt unangetastet,
# die Release-Dateien landen nur im Staging-Verzeichnis.
dotnet build 'EmpyrionScripting\EmpyrionScripting.csproj' -c Release -v m --nologo -p:PostBuildEvent=
if ($LASTEXITCODE -ne 0) { Fail 'Build fehlgeschlagen.' }

# ---------------------------------------------------------------------------
# 6. Staging + ZIP (Dateiauswahl wie PostBuildEvent)
# ---------------------------------------------------------------------------
Step 'Staging + ZIP'
$bin = Join-Path $PSScriptRoot 'EmpyrionScripting\bin\Release'
Copy-Item (Join-Path $bin '*.dll')    $modDir -ErrorAction SilentlyContinue
Copy-Item (Join-Path $bin '*.pdb')    $modDir -ErrorAction SilentlyContinue
Copy-Item (Join-Path $bin '*.config') $modDir -ErrorAction SilentlyContinue
Copy-Item (Join-Path $bin '*.json')   $modDir -ErrorAction SilentlyContinue
Copy-Item (Join-Path $bin '*.yaml')   $modDir -ErrorAction SilentlyContinue
if (Test-Path (Join-Path $bin 'x64')) { Copy-Item (Join-Path $bin 'x64\*.dll') $modDir -ErrorAction SilentlyContinue }

$staged = Get-ChildItem $modDir -File
Info ("Staging: {0} Dateien, {1:N1} MB" -f $staged.Count, (($staged | Measure-Object Length -Sum).Sum / 1MB))

if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Compress-Archive -Path $modDir -DestinationPath $zipPath
Info ("ZIP: {0} ({1:N1} MB)" -f $zipPath, ((Get-Item $zipPath).Length / 1MB))

# Plausibilitaet: DLL-Version muss zur neuen Version passen
$dllVersion = (Get-Item (Join-Path $modDir 'EmpyrionScripting.dll')).VersionInfo.ProductVersion
if ($dllVersion -notlike "$newVersion*") {
  if ($DryRun) { Info "Hinweis (DryRun): DLL-Version $dllVersion stammt noch von $lastTag (AssemblyInfo wurde nicht bump-geaendert)." }
  else { Fail "Versioncheck fehlgeschlagen: EmpyrionScripting.dll ist $dllVersion, erwartet $newVersion.*" }
} else {
  Info "Versioncheck OK: EmpyrionScripting.dll = $dllVersion"
}

if ($DryRun) {
  Step 'DryRun abgeschlossen'
  Info ('Kein Commit/Tag/Push/gh-Release. Geplanter Release: {0} ({1})' -f $newVersion, $Name)
  exit 0
}

# ---------------------------------------------------------------------------
# 7. Tag, Push, GitHub Release
# ---------------------------------------------------------------------------
Step 'Tag + Push'
git tag $newVersion
git push origin $branch
git push origin $newVersion

Step 'GitHub Release'
# ZIP-Upload vom Temp-Verzeichnis: gh-Lesefehler auf gemappten/Netz-Laufwerken (Z:) und Pfade mit '#' vermeiden.
$tmpZip = Join-Path ([IO.Path]::GetTempPath()) 'EmpyrionScripting.zip'
Copy-Item $zipPath $tmpZip -Force
gh release create $newVersion $tmpZip --title $Name --notes-file $notesPath --target $branch
if ($LASTEXITCODE -ne 0) { Fail 'gh release create fehlgeschlagen (ZIP/Tag erstellt).' }

Step 'Fertig'
Info "Release $newVersion published. ZIP: $zipPath"
Info 'Hinweis: Da der Release-Build ohne PostBuildEvent lief, wurde das lokale steamcmd-Mod-Verzeichnis NICHT ueberschrieben.'
