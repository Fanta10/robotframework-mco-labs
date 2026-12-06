# Lance la routine de vérification du matin (Windows / PowerShell).
# Usage : powershell -ExecutionPolicy Bypass -File scripts\lancer_routine.ps1 -Env recette
# Code de sortie = nombre de tâches en échec (0 = tout va bien), lu par le Planificateur de tâches.
param(
  [ValidateSet("recette", "production")][string]$Env = "recette",
  [Parameter(ValueFromRemainingArguments = $true)][string[]]$OptionsRobot = @()
)

Set-Location (Join-Path $PSScriptRoot "..")
$ConservationJours = 30
$Horodatage = Get-Date -Format "yyyyMMdd-HHmmss"
$Dossier = "resultats\$Env\$Horodatage"

if (Test-Path ".venv\Scripts\Activate.ps1") { . ".venv\Scripts\Activate.ps1" }

# Les secrets viennent de l'environnement de la tâche planifiée ou du coffre-fort, jamais de ce script.
robot --argumentfile "args\$Env.args" --outputdir $Dossier @OptionsRobot tasks\
$Code = $LASTEXITCODE

New-Item -ItemType Directory -Force -Path historique | Out-Null
robotdashboard -o "$Dossier\output.xml:$Env" -d historique\resultats.db `
  -n historique\tableau_de_bord.html -l false *> $null
if ($LASTEXITCODE -ne 0) { Write-Warning "Tableau de bord non mis à jour" }

Get-ChildItem "resultats\$Env" -Directory |
  Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$ConservationJours) } |
  Remove-Item -Recurse -Force

Add-Content historique\journal_executions.log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Env code=$Code dossier=$Dossier"
exit $Code
