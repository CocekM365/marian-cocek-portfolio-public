#requires -Version 5.1
<#
    SupportToolkit: reference version of the core patterns of a PowerShell/WPF support desktop app.

    Generalised for the portfolio: no tenant, no connection code, no UI. The functions show the
    patterns the real tool is built on:
      - Resolve-ExactDirectoryObject : exact matching, never by similar names
      - Get-OperationOutcome         : unclear is never success
      - Invoke-VerifiedChange        : fresh read directly before a write, verify afterwards
      - Start-/Receive-SupportWork   : background runspace with a clean lifecycle
#>

Set-StrictMode -Version Latest

function Resolve-ExactDirectoryObject {
    <#
    .SYNOPSIS
        Picks exactly one object by stable ID, exact name or serial number.
    .DESCRIPTION
        The order is Id, then exact Name, then exact SerialNumber. A step only wins when it yields
        exactly one candidate. Several candidates return Ambiguous, never the first one.
    .OUTPUTS
        PSCustomObject with Status (Found | Ambiguous | NotFound), MatchedBy and Object.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Candidates,
        [Parameter(Mandatory)] [string]$Key
    )

    $needle = $Key.Trim()
    if ($needle.Length -lt 3) {
        return [pscustomobject]@{ Status = 'NotFound'; MatchedBy = 'TooShort'; Object = $null; Count = 0 }
    }

    foreach ($property in 'Id', 'Name', 'SerialNumber') {
        $hits = @($Candidates | Where-Object {
                $_.PSObject.Properties[$property] -and
                [string]::Equals([string]$_.$property, $needle, [StringComparison]::OrdinalIgnoreCase)
            })
        if ($hits.Count -eq 1) {
            return [pscustomobject]@{ Status = 'Found'; MatchedBy = $property; Object = $hits[0]; Count = 1 }
        }
        if ($hits.Count -gt 1) {
            return [pscustomobject]@{ Status = 'Ambiguous'; MatchedBy = $property; Object = $null; Count = $hits.Count }
        }
    }
    [pscustomobject]@{ Status = 'NotFound'; MatchedBy = $null; Object = $null; Count = 0 }
}

function Get-OperationOutcome {
    <#
    .SYNOPSIS
        Maps the facts of one operation to SUCCESS, PARTIAL, UNKNOWN, FAILURE or CANCELLED.
    .DESCRIPTION
        SUCCESS needs an executed call AND a positive read-back. A missing read-back, a timeout
        or an unconfirmed state is UNKNOWN, never SUCCESS.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [bool]$Executed,
        [Nullable[bool]]$Confirmed,
        [int]$SucceededItems = 0,
        [int]$FailedItems = 0,
        [switch]$TimedOut,
        [switch]$Cancelled,
        [switch]$Faulted
    )

    if ($Cancelled -and -not $Executed) { return 'CANCELLED' }
    if ($Faulted -and $SucceededItems -eq 0) { return 'FAILURE' }
    # a fault after some items succeeded is never SUCCESS
    if ($Faulted) { return 'PARTIAL' }
    if ($FailedItems -gt 0 -and $SucceededItems -gt 0) { return 'PARTIAL' }
    if ($FailedItems -gt 0) { return 'FAILURE' }
    if ($TimedOut -or $Cancelled) { return 'UNKNOWN' }
    if (-not $Executed) { return 'UNKNOWN' }
    if ($null -eq $Confirmed -or -not $Confirmed) { return 'UNKNOWN' }
    return 'SUCCESS'
}

function Invoke-VerifiedChange {
    <#
    .SYNOPSIS
        Runs a change only if the object still looks like the confirmed preview, then verifies it.
    .PARAMETER Preview
        The state the operator confirmed (hashtable of property = value).
    .PARAMETER ReadCurrent
        Script block that reads the current state fresh from the source.
    .PARAMETER Apply
        Script block that performs the write.
    .PARAMETER Verify
        Script block that returns $true when the change is visible, $false when not and throws on error.
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory)] [string]$Target,
        [Parameter(Mandatory)] [hashtable]$Preview,
        [Parameter(Mandatory)] [scriptblock]$ReadCurrent,
        [Parameter(Mandatory)] [scriptblock]$Apply,
        [Parameter(Mandatory)] [scriptblock]$Verify
    )

    $current = & $ReadCurrent
    foreach ($name in $Preview.Keys) {
        $now = if ($null -ne $current -and $current.PSObject.Properties[$name]) { $current.$name } else { $null }
        if ([string]$now -ne [string]$Preview[$name]) {
            return [pscustomobject]@{
                Target = $Target; Result = 'CANCELLED'
                Reason = "State changed since preview: $name"
            }
        }
    }

    if (-not $PSCmdlet.ShouldProcess($Target, 'Apply change')) {
        return [pscustomobject]@{ Target = $Target; Result = 'CANCELLED'; Reason = 'Not confirmed (WhatIf or declined)' }
    }

    try {
        # non-terminating errors inside the write count as failure as well
        $applyErrors = @(& $Apply 2>&1 | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] })
        if ($applyErrors.Count -gt 0) {
            return [pscustomobject]@{ Target = $Target; Result = 'FAILURE'; Reason = $applyErrors[0].ToString() }
        }
    }
    catch {
        return [pscustomobject]@{ Target = $Target; Result = 'FAILURE'; Reason = $_.Exception.Message }
    }

    $confirmed = $null
    $reason = 'Change visible after read-back'
    try {
        $confirmed = [bool](& $Verify)
        if (-not $confirmed) { $reason = 'Change not yet visible, status not confirmed' }
    }
    catch {
        $reason = 'Read-back failed: ' + $_.Exception.Message
    }
    $result = Get-OperationOutcome -Executed $true -Confirmed $confirmed
    [pscustomobject]@{ Target = $Target; Result = $result; Reason = $reason }
}

function Start-SupportWork {
    <#
    .SYNOPSIS
        Starts a script block in its own runspace so the UI thread never waits on the network.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [scriptblock]$ScriptBlock,
        [hashtable]$Arguments = @{}
    )

    if (-not $PSCmdlet.ShouldProcess('background runspace', 'Start work')) { return }
    $runspace = $null
    $shell = $null
    try {
        $runspace = [runspacefactory]::CreateRunspace()
        $runspace.Open()
        $shell = [powershell]::Create()
        $shell.Runspace = $runspace
        [void]$shell.AddScript($ScriptBlock.ToString())
        if ($Arguments.Count -gt 0) { [void]$shell.AddParameters($Arguments) }
        $handle = $shell.BeginInvoke()
    }
    catch {
        # release everything that was already created before the error surfaces
        if ($null -ne $shell) { $shell.Dispose() }
        if ($null -ne $runspace) { $runspace.Dispose() }
        throw
    }

    [pscustomobject]@{
        PSTypeName  = 'SupportWork'
        Shell       = $shell
        Runspace    = $runspace
        Handle      = $handle
        State       = 'Running'
        EndInvokes  = 0
        StartedUtc  = [datetime]::UtcNow
    }
}

function Receive-SupportWork {
    <#
    .SYNOPSIS
        Collects a background job exactly once and releases every resource.
    .OUTPUTS
        PSCustomObject with Kind (Ok | Failed | Stopped | Empty | Pending), Data and Error.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [psobject]$Work,
        [switch]$Stop,
        [int]$TimeoutSeconds = 30
    )

    if ($Work.State -eq 'Closed') {
        return [pscustomobject]@{ Kind = 'Empty'; Data = @(); Error = 'Already collected' }
    }
    if (-not $Stop -and -not $Work.Handle.AsyncWaitHandle.WaitOne([timespan]::FromSeconds($TimeoutSeconds))) {
        return [pscustomobject]@{ Kind = 'Pending'; Data = @(); Error = $null }
    }

    $kind = 'Ok'
    $data = @()
    $message = $null
    try {
        if ($Stop) { $Work.Shell.Stop() }
        $Work.EndInvokes++
        $data = @($Work.Shell.EndInvoke($Work.Handle))
        if ($Stop) { $kind = 'Stopped' }
        elseif ($Work.Shell.HadErrors -and $Work.Shell.Streams.Error.Count -gt 0) {
            $kind = 'Failed'
            $message = $Work.Shell.Streams.Error[0].ToString()
        }
        elseif ($data.Count -eq 0) { $kind = 'Empty' }
    }
    catch [System.Management.Automation.PipelineStoppedException] {
        $kind = 'Stopped'
    }
    catch {
        $kind = if ($Stop) { 'Stopped' } else { 'Failed' }
        $message = $_.Exception.Message
    }
    finally {
        $Work.Shell.Dispose()
        $Work.Runspace.Dispose()
        $Work.State = 'Closed'
    }
    [pscustomobject]@{ Kind = $kind; Data = $data; Error = $message }
}

Export-ModuleMember -Function Resolve-ExactDirectoryObject, Get-OperationOutcome, Invoke-VerifiedChange,
    Start-SupportWork, Receive-SupportWork
