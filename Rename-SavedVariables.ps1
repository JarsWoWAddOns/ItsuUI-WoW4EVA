<#
Renames JarForever's saved variables to ItsuUI's after the addon folder rename.
WoW names the file after the addon folder, so without this Itsu:UI starts blank.

Covers the account file and every character's file under WTF\Account.
Run it with WoW closed, then deploy (update_wow4eva.ps1 removes the old JarForever install).

Usage:
  powershell -ExecutionPolicy Bypass -File Rename-SavedVariables.ps1 [-WtfPath <path>] [-WhatIf]
#>

Param(
	[Parameter()]
	[string]$WtfPath = "C:\Games\World of Warcraft\_forever_\WTF",
	[switch]$WhatIf
)

if (-not (Test-Path $WtfPath)) {
	Write-Host "No WTF folder at $WtfPath"
	exit 1
}

# the game rewrites these files on logout, renaming under it would just get undone
$running = Get-Process -Name "Wow*" -ErrorAction SilentlyContinue
if ($running) {
	Write-Host "WoW is running, close it first."
	exit 1
}

$files = Get-ChildItem -Path (Join-Path $WtfPath "Account") -Recurse -File |
	Where-Object { $_.Name -eq "JarForever.lua" -or $_.Name -eq "JarForever.lua.bak" }

if (-not $files) {
	Write-Host "No JarForever.lua files found, nothing to do."
	exit 0
}

foreach ($file in $files) {
	$newName = $file.Name -replace '^JarForever', 'ItsuUI'
	$target = Join-Path $file.DirectoryName $newName
	if (Test-Path $target) {
		# an ItsuUI file is already there, the game made it on a run before this. keep it aside
		$aside = "$target.old"
		if ($WhatIf) { Write-Host "Would move existing $target -> $aside" }
		else { Move-Item -Path $target -Destination $aside -Force }
	}
	if ($WhatIf) {
		Write-Host "Would rename $($file.FullName) -> $newName"
	} else {
		Rename-Item -Path $file.FullName -NewName $newName
		Write-Host "Renamed $($file.FullName) -> $newName"
	}
}

Write-Host "Done."
