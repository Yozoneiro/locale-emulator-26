if(-not (Test-Path env:CI))
{
    $kitsBin = Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\bin'
    $signExe = Get-ChildItem $kitsBin -Recurse -Filter signtool.exe -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -match '\\x64\\signtool\.exe$' } |
        Sort-Object { [Version]$_.Directory.Parent.Name } -Descending |
        Select-Object -First 1 -ExpandProperty FullName

    if(-not $signExe)
    {
        throw 'signtool.exe was not found. Install the Windows 10/11 SDK signing tools first.'
    }

    $files = Get-ChildItem '..\Build\Release\*' -Recurse -Include *.exe,LoaderDll.dll,LocaleEmulator.dll | ForEach-Object { $_.FullName }
    $timestampUrl = 'http://timestamp.digicert.com'

    & $signExe sign /a /v /fd SHA256 /tr $timestampUrl /td SHA256 $files
}
