<#
.SYNOPSIS
    Codemagic API helper for triggering, checking, and inspecting iOS builds.
    Reads CODEMAGIC_API_TOKEN and CODEMAGIC_APP_ID from .env (zero hardcoding).
#>
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("list", "trigger", "status", "logs")]
    [string]$Action,

    [string]$WorkflowId = "ios-dry-run",
    [string]$Branch = "main",
    [string]$BuildId = ""
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$EnvFile = Join-Path $RepoRoot ".env"

if (Test-Path $EnvFile) {
    Get-Content $EnvFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $parts = $line.Split("=", 2)
            $key = $parts[0].Trim()
            $val = $parts[1].Trim().Trim('"').Trim("'")
            if (-not [Environment]::GetEnvironmentVariable($key)) {
                [Environment]::SetEnvironmentVariable($key, $val)
            }
        }
    }
}

$Token = $env:CODEMAGIC_API_TOKEN
if (-not $Token) {
    Write-Error "CODEMAGIC_API_TOKEN is missing. Add it to .env (see .env.example)."
    exit 1
}

$Headers = @{
    "x-auth-token" = $Token
    "Content-Type" = "application/json"
}

switch ($Action) {
    "list" {
        $resp = Invoke-RestMethod -Uri "https://api.codemagic.io/apps" -Headers $Headers -Method Get
        $resp.applications | ForEach-Object {
            [PSCustomObject]@{
                Id         = $_._id
                AppName    = $_.appName
                RepoUrl    = $_.repository.htmlUrl
                LastBuild  = $_.builds.Count
            }
        } | Format-Table -AutoSize
    }
    "trigger" {
        $AppId = $env:CODEMAGIC_APP_ID
        if (-not $AppId) {
            Write-Error "CODEMAGIC_APP_ID is missing. Run with -Action list and save your app ID to .env."
            exit 1
        }
        $body = @{
            appId      = $AppId
            workflowId = $WorkflowId
            branch     = $Branch
        } | ConvertTo-Json
        $resp = Invoke-RestMethod -Uri "https://api.codemagic.io/builds" -Headers $Headers -Method Post -Body $body
        Write-Output "BUILD_ID=$($resp.buildId)"
    }
    "status" {
        if (-not $BuildId) {
            Write-Error "BuildId is required for -Action status."
            exit 1
        }
        $resp = Invoke-RestMethod -Uri "https://api.codemagic.io/builds/$BuildId" -Headers $Headers -Method Get
        $b = $resp.build
        Write-Output "BUILD_ID=$($b._id)"
        Write-Output "STATUS=$($b.status)"
        Write-Output "WORKFLOW=$($b.fileWorkflowId)"
        Write-Output "BRANCH=$($b.branch)"
        if ($b.message) { Write-Output "MESSAGE=$($b.message)" }
        Write-Output "STEPS:"
        $b.buildActions | ForEach-Object {
            Write-Output "  - [$($_.status)] $($_.name)"
        }
    }
    "logs" {
        if (-not $BuildId) {
            Write-Error "BuildId is required for -Action logs."
            exit 1
        }
        $resp = Invoke-RestMethod -Uri "https://api.codemagic.io/builds/$BuildId" -Headers $Headers -Method Get
        $b = $resp.build
        foreach ($step in $b.buildActions) {
            if ($step.status -eq "failed" -or $step.status -eq "warning") {
                Write-Output "=== STEP: $($step.name) ($($step.status)) ==="
                foreach ($sub in $step.subactions) {
                    if ($sub.logUrl) {
                        Write-Output "--- $($sub.name) ---"
                        try {
                            $logText = Invoke-RestMethod -Uri $sub.logUrl -Headers $Headers -Method Get
                            $lines = ($logText -split "`n")
                            $tail = if ($lines.Count -gt 120) { $lines[-120..-1] } else { $lines }
                            Write-Output ($tail -join "`n")
                        } catch {
                            Write-Output "(Failed to fetch log: $($_.Exception.Message))"
                        }
                    }
                }
            }
        }
    }
}
