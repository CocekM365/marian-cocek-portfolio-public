BeforeAll {
    Get-Module OpsToolkit | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'OpsToolkit.psm1') -Force -PassThru
    $script:work = Join-Path ([IO.Path]::GetTempPath()) ('ops-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $script:work | Out-Null

    function global:New-SampleHttpError {
        param([int]$Status)
        $ex = [System.InvalidOperationException]::new("HTTP $Status")
        $ex.Data['HttpStatus'] = $Status
        $ex
    }
}

AfterAll {
    Remove-Item function:global:New-SampleHttpError -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $script:work -Recurse -Force -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'Invoke-WithRetry' {
    It 'retries a transient 429 and returns the later result' {
        $script:n = 0
        $r = Invoke-WithRetry -InitialDelaySeconds 0 -ScriptBlock {
            $script:n++
            if ($script:n -lt 3) { throw (New-SampleHttpError 429) }
            'ok'
        } -WarningAction SilentlyContinue
        $r | Should -Be 'ok'
        $script:n | Should -Be 3
    }

    It 'does not retry a permanent 403' {
        $script:n = 0
        { Invoke-WithRetry -InitialDelaySeconds 0 -ScriptBlock { $script:n++; throw (New-SampleHttpError 403) } } | Should -Throw '*403*'
        $script:n | Should -Be 1
    }

    It 'gives up after MaxAttempts and records the attempts' {
        $script:n = 0
        try {
            Invoke-WithRetry -MaxAttempts 3 -InitialDelaySeconds 0 -ScriptBlock { $script:n++; throw (New-SampleHttpError 503) } -WarningAction SilentlyContinue
        }
        catch { $script:caught = $_ }
        $script:n | Should -Be 3
        $script:caught.Exception.Data['Attempts'] | Should -Be 3
    }

    It 'calls the heartbeat before every attempt' {
        $script:beats = @()
        $script:n = 0
        Invoke-WithRetry -InitialDelaySeconds 0 -Heartbeat { param($Attempt) $script:beats += $Attempt } -ScriptBlock {
            $script:n++; if ($script:n -lt 2) { throw (New-SampleHttpError 500) }; 'done'
        } -WarningAction SilentlyContinue | Out-Null
        $script:beats | Should -Be @(1, 2)
    }
}

Describe 'Write-FileSafely' {
    It 'keeps the existing file when verification fails' {
        $p = Join-Path $work 'keep.txt'
        Set-Content -LiteralPath $p -Value 'old content'
        { Write-FileSafely -Path $p -Content 'new' -Verify { $false } } | Should -Throw '*kept*'
        Get-Content -LiteralPath $p | Should -Be 'old content'
        @(Get-ChildItem -LiteralPath $work -Filter '*.tmp' -Force) | Should -HaveCount 0
    }

    It 'replaces the file after a passing check' {
        $p = Join-Path $work 'replace.txt'
        Set-Content -LiteralPath $p -Value 'old'
        Write-FileSafely -Path $p -Content 'new' | Out-Null
        Get-Content -LiteralPath $p | Should -Be 'new'
    }

    It 'writes nothing with -WhatIf' {
        $p = Join-Path $work 'whatif.txt'
        Write-FileSafely -Path $p -Content 'x' -WhatIf
        Test-Path $p | Should -BeFalse
    }
}

Describe 'Export-ReportCsv' {
    It 'writes UTF-8 with BOM and semicolons, umlauts intact' {
        $rows = @([pscustomobject]@{ Name = 'Sample Ümlaut-Größe'; City = 'Köln' }, [pscustomobject]@{ Name = 'Sample'; City = 'Straße' })
        $file = Export-ReportCsv -InputObject $rows -Path 'report.csv' -BaseDirectory $work
        $file.FullName | Should -Be (Join-Path $work 'report.csv')
        [IO.File]::ReadAllBytes($file.FullName)[0..2] | Should -Be @(239, 187, 191)
        $back = Import-Csv -LiteralPath $file.FullName -Delimiter ';' -Encoding UTF8
        $back[0].Name | Should -Be 'Sample Ümlaut-Größe'
        $back[1].City | Should -Be 'Straße'
    }

    It 'neutralises formula cells but keeps plain numbers' {
        $rows = @([pscustomobject]@{ Name = '=HYPERLINK("https://example.com","x")'; Cmd = '@SUM(A1)'; Plus = '+cmd'; Delta = '-5'; Ratio = '+3,5'; Count = 7 })
        $file = Export-ReportCsv -InputObject $rows -Path 'formula.csv' -BaseDirectory $work
        $back = Import-Csv -LiteralPath $file.FullName -Delimiter ';' -Encoding UTF8
        $back.Name | Should -Be "'=HYPERLINK(""https://example.com"",""x"")"
        $back.Cmd | Should -Be "'@SUM(A1)"
        $back.Plus | Should -Be "'+cmd"
        $back.Delta | Should -Be '-5'
        $back.Ratio | Should -Be '+3,5'
        $back.Count | Should -Be '7'
    }

    It 'verifies records, not text lines, so multi-line cells are accepted' {
        $rows = @([pscustomobject]@{ Name = 'Sample'; Note = "line one`r`nline two" }, [pscustomobject]@{ Name = 'Sample2'; Note = 'single' })
        $file = Export-ReportCsv -InputObject $rows -Path 'multiline.csv' -BaseDirectory $work
        $back = @(Import-Csv -LiteralPath $file.FullName -Delimiter ';' -Encoding UTF8)
        $back | Should -HaveCount 2
        $back[0].Note | Should -Match 'line two'
    }
}

Describe 'Test-TransientError' {
    It 'treats a non-numeric HttpStatus as not transient instead of throwing' {
        $ex = [System.Exception]::new('odd')
        $ex.Data['HttpStatus'] = 'n/a'
        $record = [System.Management.Automation.ErrorRecord]::new($ex, 'Sample', 'NotSpecified', $null)
        Test-TransientError -ErrorRecord $record | Should -BeFalse
    }
}
