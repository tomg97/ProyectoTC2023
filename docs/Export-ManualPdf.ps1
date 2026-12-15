param(
	[string]$Docx,
	[string]$Pdf
)

$ErrorActionPreference = "Stop"

$docsDir = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($Docx)) {
	$Docx = Join-Path $docsDir "Manual_de_ayuda_ComercializAR_BORRADOR_v3.docx"
}
if ([string]::IsNullOrWhiteSpace($Pdf)) {
	$Pdf = Join-Path $docsDir "Manual_de_ayuda_ComercializAR.pdf"
}

if (-not (Test-Path -LiteralPath $Docx)) {
	throw "Manual DOCX not found: $Docx"
}

if (Test-Path -LiteralPath $Pdf) {
	$docxTime = (Get-Item -LiteralPath $Docx).LastWriteTimeUtc
	$pdfTime = (Get-Item -LiteralPath $Pdf).LastWriteTimeUtc
	if ($pdfTime -ge $docxTime) {
		Write-Host "Help PDF is up to date: $Pdf"
		exit 0
	}
}

$wdFormatPdf = 17
$word = $null
$document = $null

try {
	$word = New-Object -ComObject Word.Application
	$word.Visible = $false
	$document = $word.Documents.Open($Docx, $false, $true)
	$document.ExportAsFixedFormat($Pdf, $wdFormatPdf)
	Write-Host "Exported: $Pdf"
}
catch {
	if (Test-Path -LiteralPath $Pdf) {
		Write-Warning "Could not refresh PDF from Word; using existing file. $($_.Exception.Message)"
		exit 0
	}

	throw @"
Could not create Manual_de_ayuda_ComercializAR.pdf.

Install Microsoft Word, or export manually:
  Open: $Docx
  Save As PDF: $Pdf

Then rebuild the solution.
"@
}
finally {
	if ($null -ne $document) {
		$document.Close($false) | Out-Null
		[System.Runtime.InteropServices.Marshal]::ReleaseComObject($document) | Out-Null
	}
	if ($null -ne $word) {
		$word.Quit() | Out-Null
		[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
	}
	[GC]::Collect()
	[GC]::WaitForPendingFinalizers()
}
