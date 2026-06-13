# fix_isar_web.ps1
# Run after: flutter pub run build_runner build --delete-conflicting-outputs
# Fixes Isar large integer IDs that break dart2js compilation for web

$libPath = "$PSScriptRoot\lib"
$map = @{
    'user_profile_entity'   = @(10001)
    'exercise_entity'       = @(10002, 20001)
    'program_entity'        = @(10003)
    'program_day_entity'    = @(10004)
    'program_exercise_entity' = @(10005)
    'workout_session_entity'  = @(10006)
    'set_log_entity'        = @(10007)
    'body_measurement_entity' = @(10008)
}

$fixed = 0

foreach ($key in $map.Keys) {
    $files = Get-ChildItem -Recurse $libPath -Filter "$key.g.dart"
    if (-not $files) { continue }

    foreach ($f in $files) {
        $lines = Get-Content $f.FullName
        $ids = $map[$key]
        $idIdx = 0
        $currentFile = $false

        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^\s+id:\s+(-?\d{10,}),?\s*$' -and $idIdx -lt $ids.Count) {
                $oldId = $matches[1]
                $newId = $ids[$idIdx]
                $lines[$i] = "  id: $newId,"
                Write-Host "  $($f.Name):$($i+1) $oldId -> $newId"
                $idIdx++
                $fixed++
                $currentFile = $true
            }
        }
        Set-Content $f.FullName -Value ($lines -join "`r`n") -NoNewline
    }
}

Write-Host "`nFixed $fixed large integer IDs across $(($map.Keys | Measure-Object).Count) files."
Write-Host "Now you can run: flutter build web"
