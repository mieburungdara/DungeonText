param (
    [string]$TargetFile = ""
)

# ================= CONFIG =================
$ErrorActionPreference = "Stop"

$godot_path   = "C:\Users\Administrator\Desktop\Godot_v4.5.1-stable_win64.exe"
$project_root = "C:\Users\Administrator\Documents\GitHub\DungeonText"
$runner       = "res://tools/editor_full_check.gd"
# =========================================

function Check-File([string]$res_path) {
    Write-Host "Checking: $res_path" -ForegroundColor Cyan
    
    # Menggunakan cmd /c untuk mengatur env var dan menjalankan Godot sesuai instruksi user
    $cmd = "set GODOT_CLI_CHECK=1 && `"$godot_path`" --headless --path `"$project_root`" -s `"$runner`" `"$res_path`""
    
    $proc = Start-Process `
        -FilePath "cmd.exe" `
        -ArgumentList "/c", $cmd `
        -NoNewWindow `
        -Wait `
        -PassThru `
        -RedirectStandardOutput "$env:TEMP\godot_out.txt" `
        -RedirectStandardError  "$env:TEMP\godot_err.txt"

    $stdout = Get-Content "$env:TEMP\godot_out.txt" -ErrorAction SilentlyContinue
    $stderr = Get-Content "$env:TEMP\godot_err.txt" -ErrorAction SilentlyContinue
    $exitCode = $proc.ExitCode

    if ($exitCode -ne 0) {
        Write-Host "Result: [ERROR]" -ForegroundColor Red

        if ($stderr -and $stderr.Count -gt 0) {
            Write-Host ($stderr -join "`n") -ForegroundColor Yellow
        } elseif ($stdout -and $stdout.Count -gt 0) {
            Write-Host ($stdout -join "`n") -ForegroundColor Yellow
        } else {
            Write-Host "Godot exited with code $exitCode (no output)" -ForegroundColor DarkRed
        }

        return 2
    }

    Write-Host "Result: [OK]" -ForegroundColor Green
    return 0
}


Write-Host "--- Godot Full Syntax Check (Strict Mode) ---" -ForegroundColor Cyan

# ===== SINGLE FILE MODE =====
if ($TargetFile -ne "") {
    exit (Check-File $TargetFile)
}

# ===== SCAN MODE =====
$errors = 0
$warnings = 0

$files = Get-ChildItem `
    -Path "$project_root\src", "$project_root\tests" `
    -Recurse -Include *.gd

foreach ($file in $files) {
    $rel = $file.FullName.Substring($project_root.Length + 1).Replace("\", "/")
    $res = Check-File ("res://" + $rel)

    if ($res -eq 2) { $errors++ }
}

Write-Host "--- Finished ---" -ForegroundColor Cyan
Write-Host "Total Errors: $errors"

if ($errors -gt 0) {
    exit 1
}

exit 0