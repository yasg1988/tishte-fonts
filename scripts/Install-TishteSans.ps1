[CmdletBinding()]
param(
    [string]$FontDirectory = (Join-Path $PSScriptRoot "..\fonts\ttf")
)

$ErrorActionPreference = "Stop"
$fontStore = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Fonts"
$registryPath = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
New-Item -ItemType Directory -Path $fontStore -Force | Out-Null
if (-not (Test-Path -LiteralPath $registryPath)) { New-Item -Path $registryPath | Out-Null }

$styles = @(
    @{ File = "TishteSans-Regular-v1200.ttf"; Registry = "Tishte Sans (TrueType)" },
    @{ File = "TishteSans-Italic-v1200.ttf"; Registry = "Tishte Sans Italic (TrueType)" },
    @{ File = "TishteSans-Medium-v1200.ttf"; Registry = "Tishte Sans Medium (TrueType)" },
    @{ File = "TishteSans-MediumItalic-v1200.ttf"; Registry = "Tishte Sans Medium Italic (TrueType)" },
    @{ File = "TishteSans-SemiBold-v1200.ttf"; Registry = "Tishte Sans SemiBold (TrueType)" },
    @{ File = "TishteSans-SemiBoldItalic-v1200.ttf"; Registry = "Tishte Sans SemiBold Italic (TrueType)" },
    @{ File = "TishteSans-Bold-v1200.ttf"; Registry = "Tishte Sans Bold (TrueType)" },
    @{ File = "TishteSans-BoldItalic-v1200.ttf"; Registry = "Tishte Sans Bold Italic (TrueType)" },
    @{ File = "TishteSans-ExtraBold-v1200.ttf"; Registry = "Tishte Sans ExtraBold (TrueType)" },
    @{ File = "TishteSans-ExtraBoldItalic-v1200.ttf"; Registry = "Tishte Sans ExtraBold Italic (TrueType)" }
)

# Resolve all inputs before changing an existing registration.
foreach ($style in $styles) {
    $null = Resolve-Path -LiteralPath (Join-Path $FontDirectory $style.File)
}
foreach ($style in $styles) {
    $source = (Resolve-Path -LiteralPath (Join-Path $FontDirectory $style.File)).Path
    $destination = Join-Path $fontStore $style.File
    Copy-Item -LiteralPath $source -Destination $destination -Force
    New-ItemProperty -Path $registryPath -Name $style.Registry -Value $destination `
        -PropertyType String -Force | Out-Null
    if ($style.File -like '*-Regular-*') {
        # Prior per-user installations may also have an explicit Regular alias.
        $alias = $style.Registry.Replace(' (TrueType)', ' Regular (TrueType)')
        $old = Get-ItemPropertyValue -LiteralPath $registryPath -Name $alias -ErrorAction SilentlyContinue
        if ($old -and [IO.Path]::GetFileName($old) -like 'TishteSans-Regular-v*.ttf') {
            Set-ItemProperty -LiteralPath $registryPath -Name $alias -Value $destination
        }
    }
}

Write-Host "Tishte Sans установлен. Перезапустите открытые приложения."
