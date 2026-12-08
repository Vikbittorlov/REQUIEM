param(
    [string]$Log,
    [int]$MinDraws = 1000,
    [switch]$SelfTest
)

$ErrorActionPreference = 'Stop'
$Culture = [Globalization.CultureInfo]::InvariantCulture

$Pattern = '(?<fps>\d+(?:\.\d+)?) fps,\s*(?<ms>\d+(?:\.\d+)?) ms/frame.*?,\s*(?<draws>\d+) draws/frame;.*?\((?<pending>\d+) being made\).*?card about (?<gpu>\d+)% busy'

if ($SelfTest) {
    $Lines = @(
        '30.0 fps, 33.3 ms/frame (test), 1 draws/frame; (0 being made), the card about 10% busy'
        '10.0 fps, 100.0 ms/frame (test), 4000 draws/frame; (500 being made), the card about 95% busy'
        '20.0 fps, 50.0 ms/frame (test), 4000 draws/frame; (0 being made), the card about 90% busy'
    )
} else {
    if (!$Log) { throw 'Provide -Log or -SelfTest.' }
    $Lines = Get-Content -LiteralPath $Log
}

$Samples = @(
    foreach ($Line in $Lines) {
        $M = [regex]::Match(
            ($Line -replace '\x1b\[[0-9;]*m',''),
            $Pattern
        )

        if ($M.Success) {
            [PSCustomObject]@{
                FPS = [double]::Parse($M.Groups['fps'].Value,$Culture)
                FrameTime = [double]::Parse($M.Groups['ms'].Value,$Culture)
                Draws = [int]$M.Groups['draws'].Value
                Pending = [int]$M.Groups['pending'].Value
                GPU = [int]$M.Groups['gpu'].Value
            }
        }
    }
)

$Gameplay = @($Samples | Where-Object {
    $_.Draws -ge $MinDraws -and $_.Pending -eq 0
})

if (!$Gameplay.Count) {
    throw 'No qualifying gameplay samples.'
}

$Stats = $Gameplay.FPS | Measure-Object -Average -Minimum -Maximum

$Result = [PSCustomObject]@{
    TotalSamples = $Samples.Count
    GameplaySamples = $Gameplay.Count
    MeanSampleFPS = [math]::Round($Stats.Average,2)
    MinimumSampleFPS = $Stats.Minimum
    MaximumSampleFPS = $Stats.Maximum
    MeanFrameTimeMs = [math]::Round(
        ($Gameplay.FrameTime | Measure-Object -Average).Average,2
    )
    MeanGPUPercent = [math]::Round(
        ($Gameplay.GPU | Measure-Object -Average).Average,2
    )
}

if ($SelfTest) {
    if ($Result.TotalSamples -ne 3 -or
        $Result.GameplaySamples -ne 1 -or
        $Result.MeanSampleFPS -ne 20) {
        throw 'Self-test failed.'
    }
}

$Result
