[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$fontStore = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Fonts"
$registryPath = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
$styles = @(
    @{ File = "TishteSerif-Regular-v1200.ttf"; Registry = "Tishte Serif (TrueType)" },
    @{ File = "TishteSerif-Bold-v1200.ttf"; Registry = "Tishte Serif Bold (TrueType)" },
    @{ File = "TishteSerif-Italic-v1200.ttf"; Registry = "Tishte Serif Italic (TrueType)" },
    @{ File = "TishteSerif-BoldItalic-v1200.ttf"; Registry = "Tishte Serif Bold Italic (TrueType)" }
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

Write-Host "Tishte Serif удалён. Перезапустите открытые приложения."
