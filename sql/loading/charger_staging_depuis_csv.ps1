<#
  Charge les sept CSV préparés dans les tables stg.* (solution de secours sans KNIME).
  Authentification Windows : aucun mot de passe n'est lu ni enregistré.
  Exemple :
    .\sql\loading\charger_staging_depuis_csv.ps1 -Serveur localhost -DossierCsv data\processed\member3\csv
#>
param(
  [string]$Serveur    = 'localhost',
  [string]$Base       = 'DW_MoroccanTalent',
  [string]$DossierCsv = 'data\processed\member3\csv'
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Data
Add-Type -AssemblyName Microsoft.VisualBasic
$inv = [Globalization.CultureInfo]::InvariantCulture
$tables = 'dim_joueur','dim_competition','dim_club','dim_date','dim_saison','fact_performance','fact_valorisation'
$DossierCsv = (Resolve-Path $DossierCsv).Path
foreach ($t in $tables) { if (-not (Test-Path "$DossierCsv\$t.csv")) { throw "Fichier absent : $t.csv" } }

$cn = New-Object Data.SqlClient.SqlConnection "Server=$Serveur;Database=$Base;Integrated Security=true;Encrypt=true;TrustServerCertificate=true"
$cn.Open()
$tx = $cn.BeginTransaction()
try {
  foreach ($t in $tables) {
    $cmd = $cn.CreateCommand(); $cmd.Transaction = $tx
    $cmd.CommandText = "TRUNCATE TABLE stg.$t"; [void]$cmd.ExecuteNonQuery()
    $cmd.CommandText = "SELECT TOP 0 * FROM stg.$t"
    $dt = New-Object Data.DataTable
    [void](New-Object Data.SqlClient.SqlDataAdapter $cmd).Fill($dt)

    $p = New-Object Microsoft.VisualBasic.FileIO.TextFieldParser("$DossierCsv\$t.csv", [Text.Encoding]::UTF8)
    $p.SetDelimiters(','); $p.HasFieldsEnclosedInQuotes = $true; $p.TrimWhiteSpace = $false
    $h = $p.ReadFields()
    $manquantes = @($dt.Columns | Where-Object { $h -notcontains $_.ColumnName })
    if ($manquantes.Count) { throw "Colonnes absentes de $t.csv : $($manquantes.ColumnName -join ', ')" }
    $types = foreach ($c in $h) { $dt.Columns[$c].DataType }
    while (-not $p.EndOfData) {
      $f = $p.ReadFields(); $r = $dt.NewRow()
      for ($i = 0; $i -lt $h.Length; $i++) {
        if ($f[$i] -eq '') { $r[$h[$i]] = [DBNull]::Value }        # chaîne vide = valeur absente, jamais zéro
        elseif ($types[$i] -eq [bool]) { $r[$h[$i]] = ($f[$i] -eq '1') }
        else { $r[$h[$i]] = [Convert]::ChangeType($f[$i], $types[$i], $inv) }
      }
      $dt.Rows.Add($r)
    }
    $p.Close()
    $b = New-Object Data.SqlClient.SqlBulkCopy($cn, [Data.SqlClient.SqlBulkCopyOptions]::CheckConstraints, $tx)
    $b.DestinationTableName = "stg.$t"
    foreach ($c in $h) { [void]$b.ColumnMappings.Add($c, $c) }
    $b.WriteToServer($dt)
    '{0,-20} {1,8} lignes' -f "stg.$t", $dt.Rows.Count
  }
  $tx.Commit(); 'Staging chargé.'
} catch { $tx.Rollback(); throw } finally { $cn.Close() }
