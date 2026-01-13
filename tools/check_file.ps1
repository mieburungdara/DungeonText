function Check-File([string]$res_path) {

    $output = & $godot_path `
        --headless `
        --path "$project_root" `
        -s "res://tools/syntax_runner.gd" `
        $res_path 2>&1

    $exitCode = if ($LASTEXITCODE -ne $null) { $LASTEXITCODE } else { -1 }

    if ($exitCode -ne 0) {
        Write-Host "Checking: $res_path [ERROR]" -ForegroundColor Red
        if ($output) {
            Write-Host ($output -join "`n") -ForegroundColor Yellow
        } else {
            Write-Host "Godot exited with code $exitCode (no output)" -ForegroundColor DarkRed
        }
        return 2
    }

    Write-Host "Checking: $res_path [OK]" -ForegroundColor Green
    return 0
}
