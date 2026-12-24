# Interroge en DAX le modèle ouvert dans Power BI Desktop. Requêtes séparées par une ligne ----
param([string]$F)
Add-Type -Path "C:\Program Files\Microsoft Power BI Desktop\bin\Microsoft.PowerBI.AdomdClient.dll"
$port=$null
$pbi=(Get-Process PBIDesktop -ErrorAction SilentlyContinue).Id
foreach($m in Get-CimInstance Win32_Process -Filter "Name='msmdsrv.exe'"){ if($m.ParentProcessId -in $pbi){ $port=(Get-NetTCPConnection -State Listen -OwningProcess $m.ProcessId | Select-Object -First 1).LocalPort } }
if(!$port){"Aucun modèle Power BI Desktop ouvert";exit 1}
[Console]::OutputEncoding=[Text.Encoding]::UTF8
$cn=New-Object Microsoft.AnalysisServices.AdomdClient.AdomdConnection "Data Source=localhost:$port";$cn.Open()
foreach($b in ([IO.File]::ReadAllText($F,[Text.Encoding]::UTF8) -split "(?m)^----\s*$")){
 $b=$b.Trim(); if(!$b){continue}
 $sw=[Diagnostics.Stopwatch]::StartNew()
 try{$c=$cn.CreateCommand();$c.CommandText=$b;$c.CommandTimeout=60;$r=$c.ExecuteReader();$n=0
 (0..($r.FieldCount-1)|%{$r.GetName($_)}) -join '|'
 while($r.Read()){$n++;(0..($r.FieldCount-1)|%{if($r.IsDBNull($_)){''}else{[Convert]::ToString($r.GetValue($_),[Globalization.CultureInfo]::InvariantCulture)}}) -join '|'}
 $r.Close();"-- $n lignes, $($sw.ElapsedMilliseconds) ms"}catch{"ERREUR "+$_.Exception.InnerException.Message+$_.Exception.Message}
}
