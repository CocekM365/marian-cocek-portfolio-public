#requires -Version 7.0
<#
    DocumentApproval: reference version of an approval workflow for documents in a library.

    States:      Draft, InReview, Approved, Published
                 InReview can end in Rejected, which returns to Draft
                 Published can return to Draft (new revision) or move to Archived
    Rules:
      - required metadata must be filled before Submit
      - four-eyes principle: the approver is never the author or the last editor
      - Approve and Reject need an approver list (members of the approver group), the actor must be on it
      - Publish creates a major version, every transition returns an audit entry. The reference code does
        not store it: persisting the entry (e.g. in an audit list) is the caller's job.
#>

Set-StrictMode -Version Latest

function Get-DocumentField {
    [CmdletBinding()]
    param([AllowNull()] [object]$Document, [Parameter(Mandatory)] [string]$Name)
    if ($null -eq $Document) { return $null }
    if ($Document.PSObject.Properties[$Name]) { return $Document.$Name }
    $null
}

function ConvertTo-ReviewDate {
    [CmdletBinding()]
    [OutputType([Nullable[datetime]])]
    param([AllowNull()] [object]$Value)
    if ($Value -is [datetime]) { return $Value }
    $parsed = [datetime]::MinValue
    if ($Value -and [datetime]::TryParse([string]$Value, [Globalization.CultureInfo]::InvariantCulture,
            [Globalization.DateTimeStyles]::None, [ref]$parsed)) { return $parsed }
    $null
}

$script:Transitions = @{
    'Draft|Submit'      = 'InReview'
    'InReview|Approve'  = 'Approved'
    'InReview|Reject'   = 'Rejected'
    'Rejected|Rework'   = 'Draft'
    'Approved|Publish'  = 'Published'
    'Published|Revise'  = 'Draft'
    'Published|Archive' = 'Archived'
}

function Get-AllowedAction {
    [CmdletBinding()]
    [OutputType([string[]])]
    param([Parameter(Mandatory)] [string]$State)
    [string[]]@($script:Transitions.Keys | Where-Object { $_ -like "$State|*" } | ForEach-Object { ($_ -split '\|')[1] } | Sort-Object)
}

function Test-DocumentMetadata {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [psobject]$Document,
        [string[]]$RequiredFields = @('Title', 'DocumentType', 'Owner', 'ReviewDate')
    )
    $missing = @($RequiredFields | Where-Object {
            -not $Document.PSObject.Properties[$_] -or [string]::IsNullOrWhiteSpace([string]$Document.$_)
        })
    [pscustomobject]@{ Complete = ($missing.Count -eq 0); Missing = [string[]]$missing }
}

function Invoke-ApprovalAction {
    <#
    .SYNOPSIS
        Applies one action to a document object and returns the new document plus an audit entry.
        Nothing is changed when a rule is violated, the result explains why.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [psobject]$Document,
        [Parameter(Mandatory)] [ValidateSet('Submit', 'Approve', 'Reject', 'Rework', 'Publish', 'Revise', 'Archive')] [string]$Action,
        [Parameter(Mandatory)] [string]$Actor,
        [string[]]$Approvers,
        [string]$Comment = '',
        [datetime]$Now = (Get-Date)
    )

    $state = [string](Get-DocumentField $Document 'State')
    $key = "$state|$Action"
    $fail = {
        param($reason)
        [pscustomobject]@{ Succeeded = $false; Reason = $reason; Document = $Document; Audit = $null }
    }

    if (-not $script:Transitions.ContainsKey($key)) {
        return & $fail ("Action '$Action' is not allowed in state '$state'. Allowed: " + ((Get-AllowedAction -State $state) -join ', '))
    }
    if ($Action -eq 'Submit') {
        $meta = Test-DocumentMetadata -Document $Document
        if (-not $meta.Complete) { return & $fail ('Missing metadata: ' + ($meta.Missing -join ', ')) }
    }
    if ($Action -in 'Approve', 'Reject') {
        if ($Actor -ieq [string](Get-DocumentField $Document 'Author') -or $Actor -ieq [string](Get-DocumentField $Document 'LastEditor')) {
            return & $fail 'Four-eyes principle: author or last editor cannot approve or reject'
        }
        # the approver role is checked, not assumed: without a list nobody can approve
        $approverList = @($Approvers | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        if ($approverList.Count -eq 0) {
            return & $fail 'Approver list not given, the approver role cannot be checked'
        }
        if (@($approverList | Where-Object { $_ -ieq $Actor }).Count -eq 0) {
            return & $fail "Actor '$Actor' is not in the approver role"
        }
        if ($Action -eq 'Reject' -and [string]::IsNullOrWhiteSpace($Comment)) {
            return & $fail 'A rejection needs a comment'
        }
    }

    $next = $Document.PSObject.Copy()
    $next | Add-Member -NotePropertyName State -NotePropertyValue $script:Transitions[$key] -Force
    $major = [int](Get-DocumentField $Document 'MajorVersion')
    $minor = [int](Get-DocumentField $Document 'MinorVersion')
    switch ($Action) {
        'Publish' { $major++; $minor = 0 }
        'Revise' { $minor = 1 }
        'Rework' { $minor++ }
    }
    $next | Add-Member -NotePropertyName MajorVersion -NotePropertyValue $major -Force
    $next | Add-Member -NotePropertyName MinorVersion -NotePropertyValue $minor -Force
    if ($Action -eq 'Approve') { $next | Add-Member -NotePropertyName ApprovedBy -NotePropertyValue $Actor -Force }

    $audit = [pscustomobject]@{
        TimestampUtc = $Now.ToUniversalTime().ToString('s') + 'Z'
        DocumentId   = Get-DocumentField $Document 'Id'
        Action       = $Action
        From         = $state
        To           = $next.State
        Actor        = $Actor
        Version      = "$major.$minor"
        Comment      = $Comment
    }
    [pscustomobject]@{ Succeeded = $true; Reason = ''; Document = $next; Audit = $audit }
}

function Get-ReviewDue {
    <#
    .SYNOPSIS
        Lists published documents whose review date has passed. A review date that cannot be read
        is listed as well (Reason 'Invalid review date'), because nobody would ever review it.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Documents,
        [datetime]$Now = (Get-Date)
    )
    foreach ($doc in $Documents) {
        if ([string](Get-DocumentField $doc 'State') -ne 'Published') { continue }
        $raw = Get-DocumentField $doc 'ReviewDate'
        $date = ConvertTo-ReviewDate -Value $raw
        $reason = if ($null -eq $date) { 'Invalid review date' } elseif ($date -lt $Now) { 'Overdue' } else { $null }
        if (-not $reason) { continue }
        [pscustomobject]@{
            Id = Get-DocumentField $doc 'Id'; Title = Get-DocumentField $doc 'Title'; Owner = Get-DocumentField $doc 'Owner'
            ReviewDate = $raw; Reason = $reason
        }
    }
}

Export-ModuleMember -Function Get-AllowedAction, Test-DocumentMetadata, Invoke-ApprovalAction, Get-ReviewDue
