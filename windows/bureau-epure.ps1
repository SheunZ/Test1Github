# Bureau épuré : masque automatiquement la barre des tâches et retire la corbeille du bureau.
# Usage : clic droit > « Exécuter avec PowerShell »  (ajouter -Restaurer pour revenir en arrière)
param([switch]$Restaurer)

# Barre des tâches : l'octet 8 de StuckRects3 vaut 3 (masquage auto) ou 2 (toujours visible)
$cle = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StuckRects3'
$v = (Get-ItemProperty -Path $cle).Settings
$v[8] = if ($Restaurer) { 2 } else { 3 }
Set-ItemProperty -Path $cle -Name Settings -Value $v

# Corbeille : 1 = masquée sur le bureau, 0 = affichée
$icones = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel'
if (-not (Test-Path $icones)) { New-Item -Path $icones -Force | Out-Null }
Set-ItemProperty -Path $icones -Name '{645FF040-5081-101B-9F08-00AA002F954E}' -Value ([int](-not $Restaurer)) -Type DWord

# Redémarre l'Explorateur pour appliquer
Stop-Process -Name explorer -Force
Write-Host $(if ($Restaurer) { 'Réglages d''origine restaurés.' } else { 'Barre des tâches masquée et corbeille retirée du bureau.' })
