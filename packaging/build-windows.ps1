# Run in an x64 Developer PowerShell with Blood, LLVM and the Windows SDK.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$WixBin,
    [switch]$ReuseBinaries
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$wix = (Resolve-Path -LiteralPath $WixBin).Path
$version = [regex]::Match((Get-Content "$root\package.blood" -Raw),'version:\s*"(\d+\.\d+\.\d+)"').Groups[1].Value
if (!$version) { throw 'Missing release version' }
$out = "$root\dist\release-$version"
$bin = "$root\dist\windows-$version"
$work = "$root\dist\stage-$([guid]::NewGuid().ToString('N'))"
$app = "$work\Bloodmux"
New-Item -ItemType Directory -Force -Path $out,$bin,$app,"$app\benchmark","$app\docs","$app\linux","$app\wsl","$app\skills" | Out-Null

function Build-BloodProgram([string]$folder, [string]$name) {
    Push-Location -LiteralPath $folder
    try {
        & blood build --release -o "$bin\$name"
        if ($LASTEXITCODE) { throw "Building $name failed" }
    } finally { Pop-Location }
}

if (!$ReuseBinaries) {
    # Blood 0.0.26 supplies the dynamic CRT input names. Select the equivalent
    # static x64 libraries for these three builds without modifying the SDK.
    $originalLib = $env:LIB
    $crt = "$work\crt"
    New-Item -ItemType Directory -Path $crt | Out-Null
    $libraries = @{'libcmt.lib'='msvcrt.lib';'libvcruntime.lib'='vcruntime.lib';'libucrt.lib'='ucrt.lib'}
    foreach ($name in $libraries.Keys) {
        $path = $originalLib.Split(';') | Where-Object { $_ -and (Test-Path -LiteralPath "$_\$name") } | Select-Object -First 1
        if (!$path) { throw "Missing x64 $name in LIB" }
        Copy-Item -LiteralPath "$path\$name" -Destination "$crt\$($libraries[$name])"
    }
    try {
        $env:LIB = "$crt;$originalLib"
        Build-BloodProgram $root 'bloodmux.exe'
        Build-BloodProgram "$root\benchmark" 'muxbench.exe'
        Build-BloodProgram "$root\portable" 'Run-Benchmark.exe'
    } finally { $env:LIB = $originalLib }
}
if ((& "$bin\bloodmux.exe" --version) -ne "Bloodmux $version") { throw 'Wrong Windows version' }
Copy-Item -LiteralPath "$bin\bloodmux.exe","$bin\Run-Benchmark.exe","$root\LICENSE","$root\bloodmux.ico","$root\bloodmux.conf.example","$root\package.lock","$root\portable\START-HERE.txt" -Destination $app
Copy-Item -LiteralPath "$root\skills\bloodmux" -Recurse -Destination "$app\skills"
Copy-Item -LiteralPath "$root\notices" -Recurse -Destination $app
Copy-Item -LiteralPath "$root\docs\commands.md","$root\docs\licensing.md" -Destination "$app\docs"
Copy-Item -LiteralPath "$root\linux\README.md" -Destination "$app\linux"
Copy-Item -LiteralPath "$root\wsl\bloodmux" -Destination "$app\wsl"
Copy-Item -LiteralPath "$bin\muxbench.exe","$root\benchmark\README.md","$root\benchmark\bloodmux.json" -Destination "$app\benchmark"

$license = (Get-Content -LiteralPath "$root\LICENSE" -Raw).Replace('\','\\').Replace('{','\{').Replace('}','\}')
$license = '{\rtf1\ansi\deff0{\fonttbl{\f0\fmodern Courier New;}}\f0\fs16 ' + ($license -replace '\r?\n', '\par ') + '}'
[IO.File]::WriteAllText("$work\license.rtf",$license,[Text.Encoding]::ASCII)
$msi = "Bloodmux-$version-windows-x64.msi"
& "$wix\candle.exe" -nologo "-dApp=$app" "-dVersion=$version" "-dLicense=$work\license.rtf" -out "$work\installer.wixobj" "$PSScriptRoot\windows.wxs"
if ($LASTEXITCODE) { throw 'WiX compilation failed' }
& "$wix\light.exe" -nologo -spdb -ext "$wix\WixUIExtension.dll" -out "$work\$msi" "$work\installer.wixobj"
if ($LASTEXITCODE) { throw 'WiX linking failed' }
Copy-Item -LiteralPath "$work\$msi" -Destination $out -Force

$manifest = Get-ChildItem -LiteralPath $app -File -Recurse | Sort-Object FullName | ForEach-Object {
    $relative = $_.FullName.Substring($app.Length+1).Replace('\','/')
    (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant() + '  ' + $relative
}
[IO.File]::WriteAllText("$app\SHA256SUMS.txt",($manifest -join [char]10) + [char]10,[Text.Encoding]::ASCII)
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = "Bloodmux-$version-windows-x64-portable.zip"
[IO.Compression.ZipFile]::CreateFromDirectory($app,"$work\$zip",[IO.Compression.CompressionLevel]::Optimal,$true)
Copy-Item -LiteralPath "$work\$zip" -Destination $out -Force

# Use POSIX member names even when building the cross-platform skill on Windows.
Add-Type -AssemblyName System.IO.Compression
$skillZip = "Bloodmux-$version-skill.zip"
$archive = [IO.Compression.ZipFile]::Open("$work\$skillZip",[IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($file in Get-ChildItem -LiteralPath "$app\skills\bloodmux" -File -Recurse) {
        $entry = $file.FullName.Substring("$app\skills\".Length).Replace('\','/')
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive,$file.FullName,$entry)
    }
    [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive,"$root\LICENSE","bloodmux/LICENSE")
} finally { $archive.Dispose() }
Copy-Item -LiteralPath "$work\$skillZip" -Destination $out -Force
Get-FileHash -Algorithm SHA256 -LiteralPath "$out\$msi","$out\$zip","$out\$skillZip"
