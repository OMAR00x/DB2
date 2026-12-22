# Create a desktop shortcut that starts Oracle and opens SQL Developer.
$desktop = [Environment]::GetFolderPath('Desktop')
$link = Join-Path $desktop 'Start Oracle + SQL Developer.lnk'
$shell = New-Object -ComObject WScript.Shell
$sc = $shell.CreateShortcut($link)
$sc.TargetPath = 'D:\DB2\scripts\open_sql_developer.bat'
$sc.WorkingDirectory = 'D:\DB2\scripts'
$sc.IconLocation = 'D:\University\sqldeveloper\sqldeveloper.exe,0'
$sc.Description = 'Start Oracle services and open SQL Developer'
$sc.Save()
Write-Output "Shortcut created: $link"
