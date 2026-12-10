BeforeAll {
    Get-Module DocumentApproval | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'DocumentApproval.psm1') -Force -PassThru

    function global:New-SampleDocument {
        [pscustomobject]@{
            Id = 'DOC-001'; Title = 'Sample procedure'; DocumentType = 'Procedure'; Owner = 'owner@contoso.com'
            ReviewDate = '2027-06-30'; Author = 'author@contoso.com'; LastEditor = 'author@contoso.com'
            State = 'Draft'; MajorVersion = 0; MinorVersion = 3
        }
    }
}

AfterAll {
    Remove-Item function:global:New-SampleDocument -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'Invoke-ApprovalAction full path' {
    It 'goes Draft -> InReview -> Approved -> Published with a major version' {
        $d = New-SampleDocument
        $r1 = Invoke-ApprovalAction -Document $d -Action Submit -Actor 'author@contoso.com'
        $r1.Document.State | Should -Be 'InReview'
        $r2 = Invoke-ApprovalAction -Document $r1.Document -Action Approve -Actor 'reviewer@contoso.com' -Approvers 'reviewer@contoso.com'
        $r2.Document.State | Should -Be 'Approved'
        $r2.Document.ApprovedBy | Should -Be 'reviewer@contoso.com'
        $r3 = Invoke-ApprovalAction -Document $r2.Document -Action Publish -Actor 'owner@contoso.com'
        $r3.Document.State | Should -Be 'Published'
        $r3.Audit.Version | Should -Be '1.0'
    }
}

Describe 'Rules' {
    It 'blocks Submit when required metadata is missing' {
        $d = New-SampleDocument; $d.Owner = ''
        $r = Invoke-ApprovalAction -Document $d -Action Submit -Actor 'author@contoso.com'
        $r.Succeeded | Should -BeFalse
        $r.Reason | Should -Match 'Owner'
        $r.Document.State | Should -Be 'Draft'
    }

    It 'enforces the four-eyes principle for the author' {
        $d = New-SampleDocument; $d.State = 'InReview'
        (Invoke-ApprovalAction -Document $d -Action Approve -Actor 'AUTHOR@contoso.com').Reason | Should -Match 'Four-eyes'
    }

    It 'enforces the four-eyes principle for the last editor' {
        $d = New-SampleDocument; $d.State = 'InReview'; $d.LastEditor = 'editor@contoso.com'
        (Invoke-ApprovalAction -Document $d -Action Approve -Actor 'editor@contoso.com').Succeeded | Should -BeFalse
    }

    It 'requires a comment for a rejection' {
        $d = New-SampleDocument; $d.State = 'InReview'
        (Invoke-ApprovalAction -Document $d -Action Reject -Actor 'reviewer@contoso.com' -Approvers 'reviewer@contoso.com').Reason | Should -Match 'comment'
        (Invoke-ApprovalAction -Document $d -Action Reject -Actor 'reviewer@contoso.com' -Approvers 'reviewer@contoso.com' -Comment 'Section 3 unclear').Document.State | Should -Be 'Rejected'
    }

    It 'refuses an approval by someone outside the approver role' {
        $d = New-SampleDocument; $d.State = 'InReview'
        $r = Invoke-ApprovalAction -Document $d -Action Approve -Actor 'colleague@contoso.com' -Approvers 'reviewer@contoso.com'
        $r.Succeeded | Should -BeFalse
        $r.Reason | Should -Match 'not in the approver role'
    }

    It 'refuses an approval when no approver list is given' {
        $d = New-SampleDocument; $d.State = 'InReview'
        (Invoke-ApprovalAction -Document $d -Action Approve -Actor 'reviewer@contoso.com').Reason | Should -Match 'Approver list not given'
    }

    It 'handles a document without version fields under StrictMode' {
        $d = [pscustomobject]@{ Id = 'DOC-9'; Title = 'T'; DocumentType = 'X'; Owner = 'o@contoso.com'; ReviewDate = '2027-01-01'; Author = 'a@contoso.com'; State = 'Draft' }
        $r = Invoke-ApprovalAction -Document $d -Action Submit -Actor 'a@contoso.com'
        $r.Succeeded | Should -BeTrue
        $r.Audit.Version | Should -Be '0.0'
    }

    It 'refuses transitions that skip the review' {
        $r = Invoke-ApprovalAction -Document (New-SampleDocument) -Action Publish -Actor 'owner@contoso.com'
        $r.Succeeded | Should -BeFalse
        $r.Reason | Should -Match 'Allowed: Submit'
    }

    It 'does not modify the input object' {
        $d = New-SampleDocument
        Invoke-ApprovalAction -Document $d -Action Submit -Actor 'author@contoso.com' | Out-Null
        $d.State | Should -Be 'Draft'
    }
}

Describe 'Get-ReviewDue' {
    It 'lists published documents past their review date' {
        $a = New-SampleDocument; $a.State = 'Published'; $a.ReviewDate = '2026-01-01'
        $b = New-SampleDocument; $b.Id = 'DOC-002'; $b.State = 'Published'
        $c = New-SampleDocument; $c.Id = 'DOC-003'; $c.ReviewDate = '2026-01-01'
        (Get-ReviewDue -Documents @($a, $b, $c) -Now ([datetime]'2026-11-01')).Id | Should -Be 'DOC-001'
    }

    It 'lists a published document with an unreadable review date instead of throwing' {
        $a = New-SampleDocument; $a.State = 'Published'; $a.ReviewDate = 'next spring'
        $r = Get-ReviewDue -Documents @($a) -Now ([datetime]'2026-11-01')
        $r.Reason | Should -Be 'Invalid review date'
    }
}
