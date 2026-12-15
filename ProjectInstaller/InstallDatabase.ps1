param(
	[string]$SqlServer = "AUTO",
	[string]$Database = "ComercializAR",
	[string]$SqlScript,
	[string]$ExeConfig
)

$ErrorActionPreference = "Stop"

function Escape-SqlIdentifier([string]$Value) {
	return $Value.Replace("]", "]]")
}

function Test-SqlMasterConnection([string]$DataSource) {
	try {
		$builder = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
		$builder["Data Source"] = $DataSource
		$builder["Initial Catalog"] = "master"
		$builder["Integrated Security"] = $true
		$builder["Connect Timeout"] = 5

		$connection = New-Object System.Data.SqlClient.SqlConnection($builder.ConnectionString)
		$connection.Open()
		$connection.Close()
		return $true
	}
	catch {
		return $false
	}
}

function Get-DiscoveredSqlInstances {
	$instances = New-Object System.Collections.Generic.List[string]

	try {
		$enumerator = [System.Data.Sql.SqlDataSourceEnumerator]::Instance
		$table = $enumerator.GetDataSources()
		foreach ($row in $table.Rows) {
			$serverName = [string]$row["ServerName"]
			$instanceName = [string]$row["InstanceName"]
			if ([string]::IsNullOrWhiteSpace($serverName)) {
				continue
			}

			if ([string]::IsNullOrWhiteSpace($instanceName)) {
				$instances.Add($serverName) | Out-Null
			}
			else {
				$instances.Add("$serverName\$instanceName") | Out-Null
				if ($serverName -eq $env:COMPUTERNAME -or $serverName -eq "." -or $serverName -eq "(local)") {
					$instances.Add(".\$instanceName") | Out-Null
				}
			}
		}
	}
	catch {
		# Ignore discovery failures; fall back to common names.
	}

	$common = @(
		".\SQLEXPRESS",
		"(localdb)\MSSQLLocalDB",
		".",
		"(local)",
		"$env:COMPUTERNAME",
		"$env:COMPUTERNAME\SQLEXPRESS"
	)
	foreach ($candidate in $common) {
		if (-not $instances.Contains($candidate)) {
			$instances.Add($candidate) | Out-Null
		}
	}

	return $instances
}

function Resolve-SqlServerInstance([string]$Requested) {
	$normalized = $Requested.Trim()
	if ($normalized.StartsWith('"') -and $normalized.EndsWith('"')) {
		$normalized = $normalized.Substring(1, $normalized.Length - 2).Trim()
	}

	if ([string]::IsNullOrWhiteSpace($normalized) -or
		$normalized -eq "AUTO" -or
		$normalized -eq "[SQLSERVERINSTANCE]") {
		$normalized = "AUTO"
	}

	if ($normalized -ne "AUTO" -and $normalized -ne "PROMPT") {
		if (-not (Test-SqlMasterConnection $normalized)) {
			throw "Cannot connect to SQL Server instance '$normalized'. Check the instance name and that SQL Server accepts Windows authentication."
		}
		return $normalized
	}

	$discovered = Get-DiscoveredSqlInstances
	$preferred = New-Object System.Collections.Generic.List[string]
	foreach ($instance in $discovered) {
		if ($instance -match '(?i)SQLEXPRESS') { $preferred.Add($instance) | Out-Null }
	}
	foreach ($instance in $discovered) {
		if ($instance -match '(?i)MSSQLLocalDB') { $preferred.Add($instance) | Out-Null }
	}
	foreach ($instance in $discovered) {
		if (-not $preferred.Contains($instance)) { $preferred.Add($instance) | Out-Null }
	}

	$reachable = New-Object System.Collections.Generic.List[string]
	foreach ($instance in $preferred) {
		if (Test-SqlMasterConnection $instance) {
			$reachable.Add($instance) | Out-Null
		}
	}

	if ($reachable.Count -eq 0) {
		throw "No reachable SQL Server instance was found. Install SQL Server or set SQLSERVERINSTANCE (for example .\SQLEXPRESS or (localdb)\MSSQLLocalDB)."
	}

	if ($normalized -eq "PROMPT") {
		try {
			Add-Type -AssemblyName System.Windows.Forms
			Add-Type -AssemblyName System.Drawing

			$form = New-Object System.Windows.Forms.Form
			$form.Text = "ComercializAR - SQL Server"
			$form.Width = 460
			$form.Height = 220
			$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
			$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
			$form.MaximizeBox = $false
			$form.MinimizeBox = $false

			$label = New-Object System.Windows.Forms.Label
			$label.Left = 12
			$label.Top = 12
			$label.Width = 420
			$label.Height = 40
			$label.Text = "Select the SQL Server instance to create or update the ComercializAR database:"
			$form.Controls.Add($label)

			$combo = New-Object System.Windows.Forms.ComboBox
			$combo.Left = 12
			$combo.Top = 58
			$combo.Width = 420
			$combo.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDown
			foreach ($instance in $reachable) {
				[void]$combo.Items.Add($instance)
			}
			$combo.SelectedIndex = 0
			$form.Controls.Add($combo)

			$ok = New-Object System.Windows.Forms.Button
			$ok.Left = 256
			$ok.Top = 110
			$ok.Width = 80
			$ok.Text = "OK"
			$ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
			$form.AcceptButton = $ok
			$form.Controls.Add($ok)

			$cancel = New-Object System.Windows.Forms.Button
			$cancel.Left = 352
			$cancel.Top = 110
			$cancel.Width = 80
			$cancel.Text = "Cancel"
			$cancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
			$form.CancelButton = $cancel
			$form.Controls.Add($cancel)

			$result = $form.ShowDialog()
			if ($result -ne [System.Windows.Forms.DialogResult]::OK) {
				throw "SQL Server instance selection was cancelled."
			}

			$selected = $combo.Text.Trim()
			if ([string]::IsNullOrWhiteSpace($selected)) {
				throw "SQL Server instance selection was empty."
			}
			if (-not (Test-SqlMasterConnection $selected)) {
				throw "Cannot connect to SQL Server instance '$selected'."
			}
			return $selected
		}
		catch [System.Management.Automation.RuntimeException] {
			throw
		}
		catch {
			# No interactive session (typical for silent MSI): pick the first reachable instance.
		}
	}

	return $reachable[0]
}

function New-ComercializConnectionString([string]$DataSource, [string]$Catalog) {
	$builder = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
	$builder["Data Source"] = $DataSource
	$builder["Initial Catalog"] = $Catalog
	$builder["Integrated Security"] = $true
	return $builder.ConnectionString
}

function Save-InstallConnectionSettings(
	[string]$DataSource,
	[string]$Catalog,
	[string]$ConnectionString,
	[string]$InstallConfigPath) {

	$payload = @{
		SqlServer = $DataSource
		Database = $Catalog
		ConnectionString = $ConnectionString
	} | ConvertTo-Json -Compress

	$saved = $false

	foreach ($regPath in @(
			'HKLM:\SOFTWARE\GrañaCorp\ComercializAR',
			'HKCU:\Software\GrañaCorp\ComercializAR')) {
		try {
			New-Item -Path $regPath -Force -ErrorAction Stop | Out-Null
			Set-ItemProperty -Path $regPath -Name 'SqlServer' -Value $DataSource -ErrorAction Stop
			Set-ItemProperty -Path $regPath -Name 'Database' -Value $Catalog -ErrorAction Stop
			Set-ItemProperty -Path $regPath -Name 'ConnectionString' -Value $ConnectionString -ErrorAction Stop
			$saved = $true
		}
		catch {
			Write-Warning "Could not write $regPath : $($_.Exception.Message)"
		}
	}

	$fileTargets = New-Object System.Collections.Generic.List[string]
	$programDataRoot = [Environment]::GetFolderPath([Environment+SpecialFolder]::CommonApplicationData)
	$fileTargets.Add((Join-Path $programDataRoot 'GrañaCorp\ComercializAR\connection.json')) | Out-Null

	$localAppData = [Environment]::GetFolderPath([Environment+SpecialFolder]::LocalApplicationData)
	$fileTargets.Add((Join-Path $localAppData 'GrañaCorp\ComercializAR\connection.json')) | Out-Null

	if (-not [string]::IsNullOrWhiteSpace($InstallConfigPath)) {
		$installDir = Split-Path -Parent $InstallConfigPath
		if (-not [string]::IsNullOrWhiteSpace($installDir)) {
			$fileTargets.Add((Join-Path $installDir 'ComercializAR.connection.json')) | Out-Null
		}
	}

	foreach ($settingsFile in $fileTargets) {
		try {
			$settingsDir = Split-Path -Parent $settingsFile
			if (-not (Test-Path -LiteralPath $settingsDir)) {
				New-Item -Path $settingsDir -ItemType Directory -Force -ErrorAction Stop | Out-Null
			}
			Set-Content -LiteralPath $settingsFile -Value $payload -Encoding UTF8 -Force -ErrorAction Stop
			$saved = $true
		}
		catch {
			Write-Warning "Could not write $settingsFile : $($_.Exception.Message)"
		}
	}

	if (-not $saved) {
		Write-Warning 'SQL connection settings could not be persisted locally. The database was still created; set COMERCIALIZAR_CONNECTION_STRING or reinstall.'
	}
}

function Update-ApplicationConfig([string]$ConfigPath, [string]$DataSource, [string]$Catalog) {
	if ([string]::IsNullOrWhiteSpace($ConfigPath) -or -not (Test-Path -LiteralPath $ConfigPath)) {
		return
	}

	try {
		$configItem = Get-Item -LiteralPath $ConfigPath -Force
		if ($configItem.IsReadOnly) {
			$configItem.IsReadOnly = $false
		}
	}
	catch {
		# Best-effort only; registry settings remain the source of truth after install.
	}

	try {
		[xml]$config = Get-Content -LiteralPath $ConfigPath
		$nodes = @($config.configuration.connectionStrings.add)
		if ($nodes.Count -eq 0) {
			return
		}

		foreach ($node in $nodes) {
			$raw = $node.GetAttribute("connectionString")
			if ([string]::IsNullOrWhiteSpace($raw)) {
				continue
			}

			$provider = $node.GetAttribute("providerName")
			if (-not [string]::IsNullOrWhiteSpace($provider) -and
				$provider -ne "System.Data.SqlClient") {
				continue
			}

			$builder = New-Object System.Data.SqlClient.SqlConnectionStringBuilder -ArgumentList $raw
			$builder["Data Source"] = $DataSource
			$builder["Initial Catalog"] = $Catalog
			if (-not $builder.ContainsKey("Integrated Security")) {
				$builder["Integrated Security"] = $true
			}
			$node.SetAttribute("connectionString", $builder.ConnectionString)
		}

		$config.Save($ConfigPath)
	}
	catch {
		Write-Warning "Could not update $ConfigPath ($($_.Exception.Message)). Connection settings were stored in the registry."
	}
}

if ([string]::IsNullOrWhiteSpace($SqlScript) -or -not (Test-Path -LiteralPath $SqlScript)) {
	throw "SQL script not found: $SqlScript"
}

$SqlServer = Resolve-SqlServerInstance $SqlServer

$masterBuilder = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
$masterBuilder["Data Source"] = $SqlServer
$masterBuilder["Initial Catalog"] = "master"
$masterBuilder["Integrated Security"] = $true

$master = New-Object System.Data.SqlClient.SqlConnection($masterBuilder.ConnectionString)
$master.Open()

$databaseCreated = $false
try {
	$check = New-Object System.Data.SqlClient.SqlCommand(
		"SELECT COUNT(*) FROM sys.databases WHERE name = @name",
		$master)
	$check.Parameters.AddWithValue("@name", $Database) | Out-Null

	if ([int]$check.ExecuteScalar() -eq 0) {
		$databaseName = Escape-SqlIdentifier $Database
		$create = New-Object System.Data.SqlClient.SqlCommand(
			"CREATE DATABASE [$databaseName]",
			$master)
		$create.CommandTimeout = 300
		$create.ExecuteNonQuery() | Out-Null
		$databaseCreated = $true
	}

	$loginCheck = New-Object System.Data.SqlClient.SqlCommand(
		"SELECT COUNT(*) FROM sys.server_principals WHERE name = @name",
		$master)
	$loginCheck.Parameters.AddWithValue("@name", "BUILTIN\Users") | Out-Null
	if ([int]$loginCheck.ExecuteScalar() -eq 0) {
		$createLogin = New-Object System.Data.SqlClient.SqlCommand(
			"CREATE LOGIN [BUILTIN\Users] FROM WINDOWS",
			$master)
		$createLogin.ExecuteNonQuery() | Out-Null
	}

	$databaseName = Escape-SqlIdentifier $Database
	$grantBatch = @"
USE [$databaseName]
DECLARE @principalSid varbinary(85) = SUSER_SID(N'BUILTIN\Users')

IF @principalSid IS NOT NULL
BEGIN
	IF NOT EXISTS (
		SELECT 1
		FROM sys.database_principals
		WHERE sid = @principalSid
	)
	BEGIN
		CREATE USER [BUILTIN\Users] FOR LOGIN [BUILTIN\Users]
	END

	DECLARE @principalName sysname
	SELECT @principalName = name
	FROM sys.database_principals
	WHERE sid = @principalSid

	IF @principalName IS NOT NULL AND IS_ROLEMEMBER(N'db_owner', @principalName) = 0
	BEGIN
		DECLARE @grantSql nvarchar(max) = N'ALTER ROLE [db_owner] ADD MEMBER [' +
			REPLACE(@principalName, N']', N']]') + N']'
		EXEC(@grantSql)
	END
END
"@
	$grant = New-Object System.Data.SqlClient.SqlCommand($grantBatch, $master)
	$grant.CommandTimeout = 300
	$grant.ExecuteNonQuery() | Out-Null
}
finally {
	$master.Close()
}

$databaseBuilder = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
$databaseBuilder["Data Source"] = $SqlServer
$databaseBuilder["Initial Catalog"] = $Database
$databaseBuilder["Integrated Security"] = $true

$connection = New-Object System.Data.SqlClient.SqlConnection($databaseBuilder.ConnectionString)
$connection.Open()

try {
	$objectCheck = New-Object System.Data.SqlClient.SqlCommand(
		"SELECT COUNT(*) FROM sys.objects WHERE type IN ('U','P')",
		$connection)
	$objectCount = [int]$objectCheck.ExecuteScalar()

	if ($objectCount -eq 0) {
		$script = [System.IO.File]::ReadAllText($SqlScript)
		$useDatabase = $script.IndexOf("USE [ComercializAR]", [System.StringComparison]::OrdinalIgnoreCase)
		if ($useDatabase -ge 0) {
			$script = $script.Substring($useDatabase)
		}

		$batches = [regex]::Split($script, "(?im)^\s*GO\s*$")
		foreach ($batch in $batches) {
			if (-not [string]::IsNullOrWhiteSpace($batch)) {
				$command = New-Object System.Data.SqlClient.SqlCommand($batch, $connection)
				$command.CommandTimeout = 300
				$command.ExecuteNonQuery() | Out-Null
				$command.Dispose()
			}
		}
	}
}
finally {
	$connection.Close()
}

$connectionString = New-ComercializConnectionString -DataSource $SqlServer -Catalog $Database
Save-InstallConnectionSettings -DataSource $SqlServer -Catalog $Database -ConnectionString $connectionString -InstallConfigPath $ExeConfig
Update-ApplicationConfig -ConfigPath $ExeConfig -DataSource $SqlServer -Catalog $Database