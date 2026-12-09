<#
.SYNOPSIS
    Ensures android/app/src/main/AndroidManifest.xml declares the INTERNET permission.
.DESCRIPTION
    Checks android/app/src/main/AndroidManifest.xml in the repository root and inserts
    <uses-permission android:name="android.permission.INTERNET"/> directly inside <manifest>
    if it is not already present.
#>

$ErrorActionPreference = 'Stop'

$manifestPath = Join-Path $PSScriptRoot '..\android\app\src\main\AndroidManifest.xml'
$resolvedPath = [System.IO.Path]::GetFullPath($manifestPath)

if (-not (Test-Path -Path $resolvedPath)) {
    Write-Error "AndroidManifest.xml not found at: $resolvedPath`nRun 'flutter create --platforms=android --org edu.dyci .' first."
    exit 1
}

[xml]$xml = Get-Content -Path $resolvedPath -Raw
$androidNs = 'http://schemas.android.com/apk/res/android'

$permissions = @($xml.manifest.GetElementsByTagName('uses-permission'))
$existing = $permissions | Where-Object {
    $_ -is [System.Xml.XmlElement] -and
    $_.GetAttribute('name', $androidNs) -eq 'android.permission.INTERNET'
}

if ($null -ne $existing -and @($existing).Count -gt 0) {
    Write-Host 'OK: android.permission.INTERNET is already declared in AndroidManifest.xml.' -ForegroundColor Green
    exit 0
}

$permissionNode = $xml.CreateElement('uses-permission')
$nameAttr = $xml.CreateAttribute('android', 'name', $androidNs)
$nameAttr.Value = 'android.permission.INTERNET'
$permissionNode.Attributes.Append($nameAttr) | Out-Null

$applicationNode = $xml.manifest.SelectSingleNode('application')
if ($null -ne $applicationNode) {
    $xml.manifest.InsertBefore($permissionNode, $applicationNode) | Out-Null
} else {
    $xml.manifest.AppendChild($permissionNode) | Out-Null
}

$xml.Save($resolvedPath)
Write-Host 'ADDED: <uses-permission android:name="android.permission.INTERNET"/> to AndroidManifest.xml.' -ForegroundColor Cyan
