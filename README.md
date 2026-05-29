# ad-stale-account-report

Finds enabled AD accounts that haven't logged in for 90+ days. Also catches accounts that have never logged in at all.

```powershell
# default - 90 day threshold
.\Get-StaleAccounts.ps1

# custom threshold, specific OU
.\Get-StaleAccounts.ps1 -DaysInactive 60 -SearchBase "OU=Users,DC=contoso,DC=com"
```

Outputs to screen and saves a CSV. Includes last logon, password last set, department, title, and manager so you can make a judgment call before disabling anything.

Note: don't just bulk-disable everything it finds. Service accounts and shared accounts often show as inactive but are still being used.
