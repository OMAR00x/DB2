# Set Oracle services to Manual so they do NOT start at Windows boot.
Set-Service -Name OracleServiceXE -StartupType Manual
Set-Service -Name OracleXETNSListener -StartupType Manual
Get-Service OracleServiceXE, OracleXETNSListener | Format-Table Name, Status, StartType -AutoSize
