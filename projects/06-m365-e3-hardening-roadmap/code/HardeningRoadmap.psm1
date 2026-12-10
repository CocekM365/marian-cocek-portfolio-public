#requires -Version 7.0
<#
    HardeningRoadmap: reference version of a roadmap check that keeps current state, target,
    licence, pilot and rollout apart.

    Stages, in order: Idea, Planned, Pilot, Audit, Enforced, Rollout
    Rules:
      - a measure whose licence is not available may only be Idea or Planned (target picture)
      - Pilot and later need a pilot group and a check point
      - Enforced and Rollout need a recorded audit/report phase first
      - every measure needs a source (public documentation)
#>

Set-StrictMode -Version Latest

$script:StageOrder = @{ Idea = 0; Planned = 1; Pilot = 2; Audit = 3; Enforced = 4; Rollout = 5 }

function Import-HardeningRoadmap {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string]$Path)
    $data = Get-Content -LiteralPath $Path -Raw -Encoding utf8 | ConvertFrom-Json
    if ($null -eq $data -or -not $data.PSObject.Properties['measures']) {
        throw "Roadmap file '$Path' has no 'measures' array."
    }
    @($data.measures)
}

function Get-MeasureField {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [psobject]$Measure, [Parameter(Mandatory)] [string]$Name)
    if ($Measure.PSObject.Properties[$Name]) { return $Measure.$Name }
    $null
}

function Test-PublicSourceUrl {
    # a public source is an absolute https URL with a dotted host name, not just the prefix
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [string]$Value)
    $uri = $null
    if (-not [uri]::TryCreate($Value, [UriKind]::Absolute, [ref]$uri)) { return $false }
    $uri.Scheme -eq 'https' -and $uri.Host -match '^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$' -and $uri.Host -notmatch '^\d+(\.\d+){3}$'
}

function ConvertTo-ReportCell {
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object]$Value, [string]$Placeholder = '(missing)')
    $text = [string]$Value
    if ([string]::IsNullOrWhiteSpace($text)) { return $Placeholder }
    ($text -replace '\r?\n', ' ').Replace('|', '\|')
}

function Test-HardeningMeasure {
    <#
    .SYNOPSIS
        Returns one result per measure with Valid (bool) and Problems (string[]).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)] [psobject]$Measure,
        [string[]]$AvailableLicenses = @('E3')
    )
    process {
        $problems = New-Object System.Collections.Generic.List[string]
        $id = [string](Get-MeasureField $Measure 'id')
        $stage = [string](Get-MeasureField $Measure 'stage')
        $license = [string](Get-MeasureField $Measure 'license')

        if (-not $script:StageOrder.ContainsKey($stage)) {
            $problems.Add("Unknown stage '$stage'")
            $rank = -1
        }
        else { $rank = $script:StageOrder[$stage] }

        foreach ($field in 'area', 'measure', 'current', 'target', 'source') {
            if ([string]::IsNullOrWhiteSpace([string](Get-MeasureField $Measure $field))) { $problems.Add("Field '$field' is empty") }
        }
        $source = [string](Get-MeasureField $Measure 'source')
        if ($source -and -not (Test-PublicSourceUrl -Value $source)) { $problems.Add('Source must be a public URL') }

        if ($AvailableLicenses -notcontains $license -and $rank -gt $script:StageOrder.Planned) {
            $problems.Add("Licence '$license' not available, only Idea or Planned allowed (target picture)")
        }
        if ($rank -ge $script:StageOrder.Pilot) {
            if ([string]::IsNullOrWhiteSpace([string](Get-MeasureField $Measure 'pilotGroup'))) { $problems.Add('Pilot stage without pilot group') }
            if ([string]::IsNullOrWhiteSpace([string](Get-MeasureField $Measure 'checkpoint'))) { $problems.Add('Pilot stage without check point') }
        }
        if ($rank -ge $script:StageOrder.Enforced -and -not (Get-MeasureField $Measure 'auditCompleted')) {
            $problems.Add('Enforced/Rollout without a completed audit or report phase')
        }

        [pscustomobject]@{
            Id       = $id
            Stage    = $stage
            License  = $license
            Valid    = ($problems.Count -eq 0)
            Problems = [string[]]$problems
        }
    }
}

function Get-RoadmapReport {
    <#
    .SYNOPSIS
        Renders the roadmap as a Markdown table, ordered by priority and stage.
        Measures outside the available licence are labelled as target picture.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Measures,
        [string[]]$AvailableLicenses = @('E3')
    )

    $lines = @('| Prio | ID | Area | Measure | Licence | Stage | Check point |', '|---|---|---|---|---|---|---|')
    # a missing or non-numeric priority and an unknown stage sort to the end instead of throwing
    $priorityKey = {
        $p = 0
        if ([int]::TryParse([string](Get-MeasureField $_ 'priority'), [ref]$p)) { $p } else { [int]::MaxValue }
    }
    $stageKey = {
        $stage = [string](Get-MeasureField $_ 'stage')
        if ($script:StageOrder.ContainsKey($stage)) { $script:StageOrder[$stage] } else { -1 }
    }
    $sorted = $Measures | Sort-Object @{ Expression = $priorityKey }, @{ Expression = $stageKey; Descending = $true }
    foreach ($m in $sorted) {
        $license = [string](Get-MeasureField $m 'license')
        $licenseText = if ([string]::IsNullOrWhiteSpace($license)) { '(missing)' }
        elseif ($AvailableLicenses -contains $license) { $license }
        else { "$license (target picture)" }
        $cells = @(
            (ConvertTo-ReportCell (Get-MeasureField $m 'priority') -Placeholder '-')
            (ConvertTo-ReportCell (Get-MeasureField $m 'id'))
            (ConvertTo-ReportCell (Get-MeasureField $m 'area'))
            (ConvertTo-ReportCell (Get-MeasureField $m 'measure'))
            (ConvertTo-ReportCell $licenseText)
            (ConvertTo-ReportCell (Get-MeasureField $m 'stage'))
            (ConvertTo-ReportCell (Get-MeasureField $m 'checkpoint') -Placeholder '-')
        )
        $lines += '| ' + ($cells -join ' | ') + ' |'
    }
    $lines -join "`n"
}

Export-ModuleMember -Function Import-HardeningRoadmap, Test-HardeningMeasure, Get-RoadmapReport
