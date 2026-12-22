# Start the Oracle services on demand, wait for the listener, then open SQL Developer.
# Run this file as administrator (the desktop shortcut does this for you).
$ErrorActionPreference = 'SilentlyContinue'

Start-Service -Name OracleServiceXE
Start-Service -Name OracleXETNSListener

# Wait until the listener answers on port 1521 (max ~90 seconds).
for ($i = 0; $i -lt 90; $i++) {
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $client.Connect('127.0.0.1', 1521)
        $client.Close()
        break
    } catch {
        $client.Close()
        Start-Sleep -Seconds 1
    }
}

# Give the database a few more seconds to finish opening.
Start-Sleep -Seconds 5

Start-Process 'D:\University\sqldeveloper\sqldeveloper.exe'
