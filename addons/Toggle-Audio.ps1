# AudioDeviceCmdlets: https://github.com/frgnca/AudioDeviceCmdlets
$PreferredOutputs = @()
$ErrorActionPreference = 'Stop'
try {
    $choicesFile = Join-Path $PSScriptRoot 'audio-outputs.txt'
    if (Test-Path $choicesFile) {
        $saved = @(Get-Content -LiteralPath $choicesFile -Encoding UTF8 | Where-Object { $_.Trim() })
        if ($saved.Count -eq 2) { $PreferredOutputs = $saved }
    }
    if ($PreferredOutputs.Count -ne 2) { throw "Choose exactly two playback devices first: open the Notchix tray menu and select 'Choose audio outputs...'." }
    Import-Module AudioDeviceCmdlets -ErrorAction Stop
    $available = @(Get-AudioDevice -List | Where-Object { $_.Type -eq 'Playback' })
    $first = $available | Where-Object { $_.Name -eq $PreferredOutputs[0] } | Select-Object -First 1
    $second = $available | Where-Object { $_.Name -eq $PreferredOutputs[1] } | Select-Object -First 1
    if (-not $first -or -not $second) {
        $missing = @()
        if (-not $first) { $missing += $PreferredOutputs[0] }
        if (-not $second) { $missing += $PreferredOutputs[1] }
        throw "Saved audio device unavailable: $($missing -join ', '). Connect it or choose devices again from the Notchix tray menu: 'Choose audio outputs...'."
    }
    $current = Get-AudioDevice -Playback
    $target = if ($current.ID -eq $first.ID) { $second } else { $first }
    Set-AudioDevice -ID $target.ID | Out-Null
} catch {
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show($_.Exception.Message, 'Notchix Audio Switch') | Out-Null
    exit 1
}
