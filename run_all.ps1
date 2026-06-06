#!/usr/bin/env pwsh
$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $root

$venvPath = Join-Path $root ".venv"
if (-not (Test-Path $venvPath)) {
    Write-Host "Creating virtual environment at $venvPath"
    python -m venv $venvPath
} else {
    Write-Host "Using existing virtual environment at $venvPath"
}

$py = Join-Path $venvPath "Scripts\python.exe"

Write-Host "Upgrading pip and installing requirements..."
& $py -m pip install --upgrade pip
& $py -m pip install -r (Join-Path $root 'requirements.txt')

Write-Host "Running all .py files (outputs -> <file>.out.txt)"
Get-ChildItem -Path $root -Recurse -Filter *.py |
    Where-Object { $_.FullName -notmatch '\\.venv\\' } |
    ForEach-Object {
        Write-Host "Running $($_.FullName)"
        & $py $_.FullName *>&1 | Out-File -FilePath ($_.FullName + '.out.txt') -Encoding utf8
    }

Write-Host "Executing all .ipynb notebooks (inplace)"
Get-ChildItem -Path $root -Recurse -Filter *.ipynb |
    Where-Object { $_.FullName -notmatch '\\.venv\\' } |
    ForEach-Object {
        Write-Host "Executing notebook $($_.FullName)"
        & $py -m nbconvert --to notebook --execute --inplace $_.FullName *>&1 | Out-File -FilePath ($_.FullName + '.nbconvert.out.txt') -Encoding utf8
    }

Write-Host "All done. Check .out.txt and .nbconvert.out.txt files for outputs and errors."
