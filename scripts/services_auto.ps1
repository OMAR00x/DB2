# Make Oracle services start automatically at Windows boot, then start them now.
Set-Service -Name OracleServiceXE -StartupType Automatic
Set-Service -Name OracleXETNSListener -StartupType Automatic
Start-Service -Name OracleServiceXE
Start-Service -Name OracleXETNSListener
Get-Service OracleServiceXE, OracleXETNSListener | Format-Table Name, Status, StartType -AutoSize
