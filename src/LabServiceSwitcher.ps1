<#
.SYNOPSIS
    Simple service mode switcher for lab servers hosting both Exchange and SharePoint.

.DESCRIPTION
    Allows you to toggle a single Windows Server between:

    1. "SharePoint mode"  - SharePoint + SQL ON, Exchange OFF
    2. "Exchange mode"    - Exchange ON, SharePoint + SQL OFF
    3. "Stop all"         - All heavy workloads OFF

    Intended for personal labs where DC + SQL + SharePoint + Exchange all run
    on the same VM with limited RAM. NOT for production use.

.NOTES
    Author: Ena Chowdhury
    Use at your own risk – for training labs only.
#>

[CmdletBinding()]
param()

function Stop-ExchangeServices {
    Write-Host "`n[+] Stopping EXCHANGE services..." -ForegroundColor Yellow

    $exchangeServices = Get-Service *Exchange* -ErrorAction SilentlyContinue

    if (-not $exchangeServices) {
        Write-Host "[-] No Exchange services found on this server." -ForegroundColor DarkYellow
        return
    }

    $exchangeServices | Stop-Service -Force -ErrorAction SilentlyContinue
    $exchangeServices | Set-Service -StartupType Disabled

    Write-Host "[✓] Exchange services STOPPED & DISABLED.`n" -ForegroundColor Green
}

function Start-ExchangeServices {
    Write-Host "`n[+] Starting EXCHANGE services..." -ForegroundColor Yellow

    $exchangeServices = Get-Service *Exchange* -ErrorAction SilentlyContinue

    if (-not $exchangeServices) {
        Write-Host "[-] No Exchange services found on this server." -ForegroundColor DarkYellow
        return
    }

    $exchangeServices | Set-Service -StartupType Automatic

    foreach ($svc in $exchangeServices) {
        if ($svc.Status -ne 'Running') {
            Write-Host "  -> Starting $($svc.DisplayName) ($($svc.Name))..." -ForegroundColor Gray
            try {
                Start-Service -Name $svc.Name -ErrorAction Stop
            }
            catch {
                Write-Warning "     WARNING: Waiting for service '$($svc.DisplayName)' to start..."
            }
        }
    }

    Write-Host "`n[✓] Exchange services ENABLED & STARTED.`n" -ForegroundColor Green
}

function Stop-SharePointServices {
    Write-Host "`n[+] Stopping SHAREPOINT & SQL services..." -ForegroundColor Yellow

    try {
        iisreset /stop | Out-Null
    }
    catch {
        Write-Warning "IIS reset (stop) error: $_"
    }

    $spServices = @(
        'SPTimerV4',
        'SPAdminV4',
        'SPSearchHostController'
    )

    foreach ($name in $spServices) {
        $svc = Get-Service -Name $name -ErrorAction SilentlyContinue
        if ($svc) {
            Write-Host "  -> Stopping $($svc.DisplayName)" -ForegroundColor Gray
            Stop-Service -Name $svc.Name -Force -ErrorAction SilentlyContinue
        }
    }

    Get-Service -Name 'WSS*' -ErrorAction SilentlyContinue |
        Stop-Service -Force -ErrorAction SilentlyContinue

    @('MSSQLSERVER','SQLSERVERAGENT') |
        ForEach-Object {
            $svc = Get-Service -Name $_ -ErrorAction SilentlyContinue
            if ($svc) {
                Write-Host "  -> Stopping $($svc.DisplayName)" -ForegroundColor Gray
                Stop-Service -Name $svc.Name -Force -ErrorAction SilentlyContinue
            }
        }

    Write-Host "[✓] SharePoint & SQL services STOPPED.`n" -ForegroundColor Green
}

function Start-SharePointServices {
    Write-Host "`n[+] Starting SQL Server..." -ForegroundColor Yellow

    @('MSSQLSERVER','SQLSERVERAGENT') |
        ForEach-Object {
            $svc = Get-Service -Name $_ -ErrorAction SilentlyContinue
            if ($svc) {
                Write-Host "  -> Starting $($svc.DisplayName)" -ForegroundColor Gray
                Start-Service -Name $svc.Name -ErrorAction SilentlyContinue
            }
        }

    Write-Host "`n[+] Starting SHAREPOINT core services..." -ForegroundColor Yellow

    @('SPTimerV4','SPAdminV4') |
        ForEach-Object {
            $svc = Get-Service -Name $_ -ErrorAction SilentlyContinue
            if ($svc) {
                Write-Host "  -> Starting $($svc.DisplayName)" -ForegroundColor Gray
                Start-Service -Name $svc.Name -ErrorAction SilentlyContinue
            }
        }

    try {
        iisreset /start | Out-Null
    }
    catch {
        Write-Warning "IIS reset (start) error: $_"
    }

    Write-Host "[✓] SharePoint services STARTED.`n" -ForegroundColor Green
}

function Show-Menu {
    Clear-Host
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "       LAB SERVICE SWITCHER           " -ForegroundColor Cyan
    Write-Host "======================================`n"

    Write-Host "1. Start SHAREPOINT Mode (Exchange OFF)"
    Write-Host "2. Start EXCHANGE Mode (SharePoint OFF)"
    Write-Host "3. STOP ALL heavy services"
    Write-Host "4. EXIT`n"

    $choice = Read-Host "Enter your choice [1-4]"
    return $choice
}

do {
    $selection = Show-Menu

    switch ($selection) {
        '1' {
            Stop-ExchangeServices
            Start-SharePointServices
            Pause
        }
        '2' {
            Stop-SharePointServices
            Start-ExchangeServices
            Pause
        }
        '3' {
            Stop-SharePointServices
            Stop-ExchangeServices
            Write-Host "`n[✓] All heavy services STOPPED." -ForegroundColor Green
            Pause
        }
        '4' { break }
        default {
            Write-Host "`n[!] Invalid choice, try again.`n" -ForegroundColor Red
            Pause
        }
    }
} while ($selection -ne '4')

Write-Host "`nExiting Lab Service Switcher..." -ForegroundColor Cyan
