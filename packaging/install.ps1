# Bloodmux for the current Windows user. No admin rights required.
[CmdletBinding()]
param(
    [switch]$VerifyOnly,
    [switch]$Quiet,
    [string]$PackagePath
)
$ErrorActionPreference = 'Stop'
$version = '0.6.0'
$expected = '0136bd1bb7c0b8c4e05e80441ed3dc34911a03a63104fb50e323a67fab28773b'
$name = "Bloodmux-$version-windows-x64.msi"
$uri = "https://github.com/MadMadOctopus/bloodmux/releases/download/v$version/$name"
if ($env:OS -ne 'Windows_NT' -or ![Environment]::Is64BitOperatingSystem) {
    throw 'This installer requires 64-bit Windows.'
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ("bloodmux-" + [Guid]::NewGuid().ToString('N'))
$msi = Join-Path $temp $name
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    if ($PackagePath) {
        Copy-Item -LiteralPath $PackagePath -Destination $msi
    } else {
        Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $msi
    }
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $msi).Hash -ne $expected) {
        throw 'SHA-256 mismatch. Installation cancelled.'
    }
    Write-Output "Verified $name"
    if (!$VerifyOnly) {
        $options = '/i "' + $msi + '" /norestart'
        if ($Quiet) { $options += ' /qn' }
        $process = Start-Process -FilePath "$env:SystemRoot\System32\msiexec.exe" -ArgumentList $options -Wait -PassThru
        if ($process.ExitCode -notin 0,3010) { throw "Windows Installer exited with code $($process.ExitCode)." }
        if ($process.ExitCode -eq 3010) { Write-Warning 'Windows Installer requested a restart.' }
        Write-Output "Installed Bloodmux $version. Open a fresh terminal and run bloodmux --version."
    }
} finally {
    if (Test-Path -LiteralPath $msi -PathType Leaf) { Remove-Item -LiteralPath $msi -Force }
    [IO.Directory]::Delete($temp)
}
