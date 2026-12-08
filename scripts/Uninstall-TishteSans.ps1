[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$fontStore = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Fonts"
$registryPath = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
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

foreach ($style in $styles) {
    $path = Join-Path $fontStore $style.File
    $keys = @($style.Registry)
    if ($style.File -like '*-Regular-*') {
        $keys += $style.Registry.Replace(' (TrueType)', ' Regular (TrueType)')
    }
    foreach ($key in $keys) {
        $current = Get-ItemPropertyValue -LiteralPath $registryPath -Name $key -ErrorAction SilentlyContinue
        if ($current -eq $path) { Remove-ItemProperty -LiteralPath $registryPath -Name $key }
    }
    if (Test-Path -LiteralPath $path) {
        Remove-Item -LiteralPath $path -Force
    }
}

Write-Host "Tishte Sans удалён. Перезапустите открытые приложения."
