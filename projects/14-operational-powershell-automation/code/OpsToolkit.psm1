#requires -Version 5.1
<#
    OpsToolkit: three small, reusable building blocks for automation scripts.

      Invoke-WithRetry     bounded retry for transient errors, with a heartbeat for long runs
      Write-FileSafely     write to a temp file, verify, then replace, the old file survives a failure
      Export-ReportCsv     absolute path, UTF-8 with BOM for German Excel, formula-safe cells, safe replace
#>

Set-StrictMode -Version Latest

function Test-TransientError {
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)] [System.Management.Automation.ErrorRecord]$ErrorRecord)
    $ex = $ErrorRecord.Exception
    if ($ex.Data -and $ex.Data.Contains('HttpStatus')) {
        $status = 0
        if (-not [int]::TryParse([string]$ex.Data['HttpStatus'], [ref]$status)) { return $false }
        return ($status -in 408, 429, 500, 502, 503, 504)
    }
    $ex -is [System.TimeoutException] -or $ex -is [System.Net.Http.HttpRequestException] -or $ex -is [System.IO.IOException]
}

function Invoke-WithRetry {
    <#
    .SYNOPSIS
        Runs a script block and retries only transient errors, with exponential back-off.
    .PARAMETER Heartbeat
        Optional script block (Attempt, Elapsed) called before every attempt, e.g. for a log line.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [scriptblock]$ScriptBlock,
        [ValidateRange(1, 10)] [int]$MaxAttempts = 4,
        [ValidateRange(0, 300)] [int]$InitialDelaySeconds = 2,
        [scriptblock]$Heartbeat,
        [scriptblock]$IsTransient = { param($ErrorRecord) Test-TransientError -ErrorRecord $ErrorRecord }
    )

    $watch = [Diagnostics.Stopwatch]::StartNew()
    $delay = $InitialDelaySeconds
    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        if ($Heartbeat) { & $Heartbeat $attempt $watch.Elapsed }
        try {
            return & $ScriptBlock
        }
        catch {
            $record = $_
            $transient = [bool](& $IsTransient $record)
            if (-not $transient -or $attempt -eq $MaxAttempts) {
                $record.Exception.Data['Attempts'] = $attempt
                throw $record
            }
            Write-Warning ("Attempt {0}/{1} failed ({2}); retry in {3}s" -f $attempt, $MaxAttempts, $record.Exception.Message, $delay)
            if ($delay -gt 0) { Start-Sleep -Seconds $delay }
            $delay = [math]::Min($delay * 2, 300)
        }
    }
}

function Write-FileSafely {
    <#
    .SYNOPSIS
        Writes content via a temp file, replaces the target only after the check script block passes.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [string]$Path,
        [Parameter(Mandatory)] [AllowEmptyString()] [string]$Content,
        [switch]$Bom,
        [scriptblock]$Verify = { param($TempPath) Test-Path -LiteralPath $TempPath -PathType Leaf }
    )

    $target = [IO.Path]::GetFullPath($Path)
    if (-not $PSCmdlet.ShouldProcess($target, 'Write file')) { return }
    $dir = Split-Path -Parent $target
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $tmp = Join-Path $dir ('.' + [IO.Path]::GetFileName($target) + '.' + [guid]::NewGuid().ToString('N') + '.tmp')
    try {
        [IO.File]::WriteAllText($tmp, $Content, (New-Object System.Text.UTF8Encoding($Bom.IsPresent)))
        if (-not (& $Verify $tmp)) { throw "Verification failed for $target, existing file kept." }
        Move-Item -LiteralPath $tmp -Destination $target -Force
        Get-Item -LiteralPath $target
    }
    finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force }
    }
}

function ConvertTo-SafeCsvValue {
    <#
    .SYNOPSIS
        Neutralises spreadsheet formulas (CSV injection): a text cell that starts with = +, @, a tab
        or a carriage return gets a leading apostrophe. Plain numbers such as -5 or +3,5 stay as they are.
    #>
    [CmdletBinding()]
    param([AllowNull()] [object]$Value)
    if ($Value -isnot [string]) { return $Value }
    if ($Value -match '^[=+\-@\t\r]' -and $Value -notmatch '^[+-]?\d+([.,]\d+)?$') { return "'" + $Value }
    $Value
}

function Export-ReportCsv {
    <#
    .SYNOPSIS
        Writes a report CSV safely. Text cells are formula-safe unless -AllowFormula is given, the
        written file is verified by re-importing it and counting records, not text lines.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$InputObject,
        [Parameter(Mandatory)] [string]$Path,
        [string]$BaseDirectory = $PWD.Path,
        [string]$Delimiter = ';',
        [switch]$AllowFormula
    )

    $full = if ([IO.Path]::IsPathRooted($Path)) { $Path } else { Join-Path $BaseDirectory $Path }
    $rows = if ($AllowFormula) { $InputObject } else {
        foreach ($item in $InputObject) {
            $copy = [ordered]@{}
            foreach ($property in $item.PSObject.Properties) { $copy[$property.Name] = ConvertTo-SafeCsvValue -Value $property.Value }
            [pscustomobject]$copy
        }
    }
    $csv = @($rows | ConvertTo-Csv -NoTypeInformation -Delimiter $Delimiter)
    $content = if ($csv.Count -gt 0) { ($csv -join "`r`n") + "`r`n" } else { '' }
    $expectedRecords = @($InputObject).Count
    $delimiterChar = $Delimiter
    Write-FileSafely -Path $full -Content $content -Bom -Verify {
        param($TempPath)
        # multi-line cells span several text lines, so count records
        @(Import-Csv -LiteralPath $TempPath -Delimiter $delimiterChar -Encoding UTF8).Count -eq $expectedRecords
    }.GetNewClosure()
}

Export-ModuleMember -Function Test-TransientError, Invoke-WithRetry, Write-FileSafely, Export-ReportCsv
