# Builds the program on Windows and puts it, with what it needs, in build/bloodisk-VERSION-windows-x64.zip.
#
# Needs Blood, LLVM and the Visual Studio Build Tools. With -Test it checks and tests first.
param([switch]$Test)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Set-Location "$PSScriptRoot/.."
$version = (Select-String -Path cli.blood -Pattern '^pub const VERSION: str = "(.+)"$').Matches[0].Groups[1].Value
$null = New-Item -ItemType Directory -Force build
if ($Test) {
    blood check
    blood lint
    blood test
}
blood build bloodisk.main -o build/bloodisk.exe
$name = "bloodisk-$version-windows-x64"
$out = "build/$name"
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
$null = New-Item -ItemType Directory "$out/fonts"
Copy-Item build/bloodisk.exe "$out/bloodisk-cli.exe"
# The same program for a double click: marked as one without a console, or a black window opens too.
$bytes = [IO.File]::ReadAllBytes("$PWD/build/bloodisk.exe")
$subsystem = [BitConverter]::ToInt32($bytes, 0x3c) + 0x5c
if ($bytes[$subsystem] -ne 3) { throw 'Expected a console program' }
$bytes[$subsystem] = 2
[IO.File]::WriteAllBytes("$PWD/$out/Bloodisk.exe", $bytes)
Copy-Item assets/fonts/* "$out/fonts/"
Copy-Item LICENSE $out
# the terms of what is in the program, where they are at hand
$kit = Split-Path (Split-Path (Get-Command blood).Source)
foreach ($f in 'LICENSE', 'THIRD-PARTY-NOTICES.md', 'UNICODE-LICENSE.txt') {
    if (Test-Path "$kit/$f") { Copy-Item "$kit/$f" "$out/Blood-$f" }
}
Compress-Archive -Path $out -DestinationPath "$out.zip" -Force
Write-Output "$PWD/$out.zip"
