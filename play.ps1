# Downloads the play-only bot (first time, or when it changed) and starts it. Nothing needs admin rights.
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $url  = 'https://raw.githubusercontent.com/soccerboyforlife4-beep/claude-rl-bot/main/bot.zip'
    $hash = 'EBBAD2F64A6A3040E0BE9538613A64576AE505ABDE2FDBA028A72063C11BA7B3'
    $dir  = Join-Path $env:LOCALAPPDATA 'ClaudeRLBot'
    $mark = Join-Path $dir 'version.txt'

    if (-not (Test-Path $mark) -or (Get-Content $mark) -ne $hash) {
        Write-Host 'Downloading the bot (about 22 MB) ...'
        $zip = Join-Path $env:TEMP "ClaudeRLBot-$PID.zip"
        try {
            Invoke-WebRequest $url -OutFile $zip -UseBasicParsing
            if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $hash) { throw 'The download is damaged or was just updated. Try again in a few minutes.' }
            if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
            Expand-Archive $zip $dir
            Set-Content $mark $hash
        } finally { Remove-Item $zip -ErrorAction SilentlyContinue }
    }
    Push-Location (Join-Path $dir 'files')
    try { & .\python\python.exe -B play.pyc } finally { Pop-Location }
}
