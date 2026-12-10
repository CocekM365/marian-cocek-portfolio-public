#requires -Version 7.0
<#
    AppleMigration: reference version of the acceptance logic for moving Apple devices to Intune.

      Get-MigrationAcceptance  every stage is accepted separately, SSO is its own stage
      Invoke-AdeTokenSync      triggers an ADE sync via Graph and only reports what was proven
#>

Set-StrictMode -Version Latest

$script:Stages = @('AbmAssigned', 'IntuneEnrolled', 'ProfileApplied', 'AppsInstalled', 'Compliant', 'SsoVerified')

function Get-MigrationAcceptance {
    <#
    .SYNOPSIS
        Evaluates one device record. Stage values are Pass, Fail or Unknown (missing = Unknown).
    .OUTPUTS
        Device, Accepted (bool), Result (Accepted | Failed | Incomplete), FirstOpenStage, Stages
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)] [psobject]$Device
    )
    process {
        $stageResult = [ordered]@{}
        foreach ($stage in $script:Stages) {
            $value = if ($Device.PSObject.Properties[$stage]) { ([string]$Device.$stage).Trim() } else { '' }
            $stageResult[$stage] = switch -Regex ($value) {
                '^(?i)pass$' { 'Pass'; break }
                '^(?i)fail$' { 'Fail'; break }
                default { 'Unknown' }
            }
        }
        $anyFail = @($script:Stages | Where-Object { $stageResult[$_] -eq 'Fail' }).Count -gt 0
        # the first open stage is the first one in process order that is not Pass (Fail or Unknown)
        $firstOpen = $script:Stages | Where-Object { $stageResult[$_] -ne 'Pass' } | Select-Object -First 1
        $result = if ($anyFail) { 'Failed' } elseif ($firstOpen) { 'Incomplete' } else { 'Accepted' }

        [pscustomobject]@{
            Device         = if ($Device.PSObject.Properties['Device']) { $Device.Device } else { $null }
            Accepted       = ($result -eq 'Accepted')
            Result         = $result
            FirstOpenStage = $firstOpen
            Stages         = [pscustomobject]$stageResult
        }
    }
}

function Get-ResponseField {
    # Graph answers may be hashtables or objects, and optional fields may be missing.
    [CmdletBinding()]
    param([AllowNull()] [object]$InputObject, [Parameter(Mandatory)] [string]$Name)
    if ($null -eq $InputObject) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { return $InputObject[$Name] }
        return $null
    }
    if ($InputObject.PSObject.Properties[$Name]) { return $InputObject.$Name }
    $null
}

function ConvertTo-UtcTimestamp {
    # Graph timestamps are ISO 8601, anything that does not parse is treated as "no timestamp".
    [CmdletBinding()]
    [OutputType([Nullable[datetime]])]
    param([AllowNull()] [object]$Value)
    if ($null -eq $Value) { return $null }
    if ($Value -is [datetime]) { return ([datetime]$Value).ToUniversalTime() }
    if ($Value -is [datetimeoffset]) { return ([datetimeoffset]$Value).UtcDateTime }
    $parsed = [datetimeoffset]::MinValue
    if ([datetimeoffset]::TryParse([string]$Value, [Globalization.CultureInfo]::InvariantCulture,
            [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$parsed)) {
        return $parsed.UtcDateTime
    }
    $null
}

function Get-HttpStatusFromError {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [System.Management.Automation.ErrorRecord]$ErrorRecord)
    $exception = $ErrorRecord.Exception
    if ($exception.Data -and $exception.Data.Contains('HttpStatus')) { return [int]$exception.Data['HttpStatus'] }
    if ($exception.PSObject.Properties['Response'] -and $exception.Response) { return [int]$exception.Response.StatusCode }
    $null
}

function Invoke-AdeTokenSync {
    <#
    .SYNOPSIS
        Requests a sync of an ADE token and reads back whether a NEW sync was observed.
    .DESCRIPTION
        Result values:
          SyncObserved   : lastSyncTriggeredDateTime is newer than the baseline taken before
          Requested      : request accepted, but no new sync visible yet (status not confirmed)
          Failed         : token list or request failed, HttpStatus carries the structured status code
          NotFound       : no token with exactly this name
          Ambiguous      : several tokens with this name
        A successful request is never reported as "devices visible in Intune".
    .PARAMETER Request
        Script block (Method, Uri) that performs the Graph call. Defaults to Invoke-MgGraphRequest.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [string]$TokenName,
        [scriptblock]$Request = { param($Method, $Uri) Invoke-MgGraphRequest -Method $Method -Uri $Uri -ErrorAction Stop },
        [int]$ReadBackAttempts = 3,
        [int]$ReadBackDelaySeconds = 10
    )

    $base = 'https://graph.microsoft.com/beta/deviceManagement/depOnboardingSettings'
    try {
        $list = & $Request 'GET' $base
    }
    catch {
        return [pscustomobject]@{ Token = $TokenName; Result = 'Failed'; HttpStatus = (Get-HttpStatusFromError -ErrorRecord $_); Message = 'Token list could not be read: ' + $_.Exception.Message }
    }
    $tokens = @(@(Get-ResponseField -InputObject $list -Name 'value') | Where-Object { $null -ne $_ -and [string]::Equals([string](Get-ResponseField -InputObject $_ -Name 'tokenName'), $TokenName, [StringComparison]::OrdinalIgnoreCase) })
    if ($tokens.Count -eq 0) { return [pscustomobject]@{ Token = $TokenName; Result = 'NotFound'; HttpStatus = $null; Message = 'No token with this name' } }
    if ($tokens.Count -gt 1) { return [pscustomobject]@{ Token = $TokenName; Result = 'Ambiguous'; HttpStatus = $null; Message = "$($tokens.Count) tokens with this name" } }

    $token = $tokens[0]
    $tokenId = Get-ResponseField -InputObject $token -Name 'id'
    $lastSync = Get-ResponseField -InputObject $token -Name 'lastSyncTriggeredDateTime'
    $baselineValue = ConvertTo-UtcTimestamp -Value $lastSync
    $baseline = if ($null -ne $baselineValue) { $baselineValue } else { [datetime]::MinValue }

    if (-not $PSCmdlet.ShouldProcess($TokenName, 'Request ADE sync')) {
        return [pscustomobject]@{ Token = $TokenName; Result = 'Cancelled'; HttpStatus = $null; Message = 'WhatIf' }
    }

    try {
        & $Request 'POST' "$base/$tokenId/syncWithAppleDeviceEnrollmentProgram" | Out-Null
    }
    catch {
        return [pscustomobject]@{ Token = $TokenName; Result = 'Failed'; HttpStatus = (Get-HttpStatusFromError -ErrorRecord $_); Message = $_.Exception.Message }
    }

    $readBackError = $null
    for ($i = 1; $i -le $ReadBackAttempts; $i++) {
        try {
            $fresh = & $Request 'GET' "$base/$tokenId"
            $freshSync = ConvertTo-UtcTimestamp -Value (Get-ResponseField -InputObject $fresh -Name 'lastSyncTriggeredDateTime')
            if ($null -ne $freshSync -and $freshSync -gt $baseline) {
                return [pscustomobject]@{ Token = $TokenName; Result = 'SyncObserved'; HttpStatus = $null; Message = 'New sync visible, device visibility still to be checked separately' }
            }
        }
        catch {
            # a failed read-back proves nothing either way, the request itself was accepted
            $readBackError = $_.Exception.Message
        }
        if ($i -lt $ReadBackAttempts -and $ReadBackDelaySeconds -gt 0) { Start-Sleep -Seconds $ReadBackDelaySeconds }
    }
    $message = if ($readBackError) { 'Request accepted, read-back failed (' + $readBackError + '), status not confirmed' }
    else { 'Request accepted, no new sync visible yet, status not confirmed' }
    [pscustomobject]@{ Token = $TokenName; Result = 'Requested'; HttpStatus = $null; Message = $message }
}

Export-ModuleMember -Function Get-MigrationAcceptance, Invoke-AdeTokenSync
