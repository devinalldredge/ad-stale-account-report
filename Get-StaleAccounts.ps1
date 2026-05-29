# Get-StaleAccounts.ps1
# finds AD user accounts that haven't logged in for 90+ days
# also catches accounts that have never logged in at all
# outputs to screen and saves a csv
#
# run as domain admin or account with read access to AD

param(
    [int]$DaysInactive = 90,
    [string]$SearchBase = "",  # leave blank to search entire domain
    [string]$OutputPath = ".\stale-accounts-$(Get-Date -Format 'yyyy-MM-dd').csv"
)

#Requires -Modules ActiveDirectory

$cutoff = (Get-Date).AddDays(-$DaysInactive)

$params = @{
    Filter     = { Enabled -eq $true }
    Properties = 'LastLogonDate','PasswordLastSet','Created','Department','Title','Manager','Description'
}

if ($SearchBase) { $params.SearchBase = $SearchBase }

Write-Host "Searching for accounts inactive since $($cutoff.ToString('yyyy-MM-dd'))..."

$allUsers = Get-ADUser @params

$stale = $allUsers | Where-Object {
    # flag if never logged in, or last logon is older than cutoff
    ($_.LastLogonDate -eq $null) -or ($_.LastLogonDate -lt $cutoff)
}

# build output
$results = foreach ($u in $stale) {
    $daysSince = if ($u.LastLogonDate) {
        [int]((Get-Date) - $u.LastLogonDate).TotalDays
    } else {
        $null
    }

    # try to resolve manager display name
    $mgrName = ""
    if ($u.Manager) {
        try { $mgrName = (Get-ADUser $u.Manager).Name } catch {}
    }

    [PSCustomObject]@{
        Name            = $u.Name
        SAM             = $u.SamAccountName
        UPN             = $u.UserPrincipalName
        LastLogon       = $u.LastLogonDate
        DaysSinceLogon  = $daysSince
        PasswordLastSet = $u.PasswordLastSet
        Created         = $u.Created
        Department      = $u.Department
        Title           = $u.Title
        Manager         = $mgrName
        Description     = $u.Description
    }
}

Write-Host ""
Write-Host "Total enabled accounts : $($allUsers.Count)"
Write-Host "Stale ($DaysInactive+ days)     : $($results.Count)"
Write-Host ""

$results | Sort-Object DaysSinceLogon -Descending | Format-Table Name, SAM, Department, LastLogon, DaysSinceLogon -AutoSize

$results | Export-Csv -Path $OutputPath -NoTypeInformation
Write-Host "CSV saved to $OutputPath"
Write-Host ""
Write-Host "Review before disabling anything - some service accounts show as inactive but are still in use."
