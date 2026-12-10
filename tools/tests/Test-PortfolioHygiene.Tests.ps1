BeforeAll {
    $script:scriptPath = Join-Path $PSScriptRoot '..' 'Test-PortfolioHygiene.ps1'
    $script:base = Join-Path ([IO.Path]::GetTempPath()) ('hygiene-' + [guid]::NewGuid().ToString('N'))
    $script:repo = Join-Path $script:base 'repo'
    $script:sibling = Join-Path $script:base 'repo-alt'
    New-Item -ItemType Directory -Path $script:repo, $script:sibling -Force | Out-Null
    & git -C $script:repo init -q
    Set-Content -LiteralPath (Join-Path $script:repo 'clean.md') -Value 'Sample user01@contoso.com, see https://learn.microsoft.com/en-us/powershell'
}

AfterAll {
    Remove-Item -LiteralPath $script:base -Recurse -Force -ErrorAction SilentlyContinue
}

Describe 'Test-PortfolioHygiene.ps1' {
    It 'accepts a deny list in a sibling folder whose name starts like the repository' {
        $deny = Join-Path $sibling 'deny.txt'
        Set-Content -LiteralPath $deny -Value 'SampleDenyTerm'
        { & $scriptPath -Root $repo -DenyListPath $deny -PassThru 6>$null } | Should -Not -Throw
    }

    It 'refuses a deny list inside the repository' {
        $deny = Join-Path $repo 'deny.txt'
        Set-Content -LiteralPath $deny -Value 'SampleDenyTerm'
        try { { & $scriptPath -Root $repo -DenyListPath $deny -PassThru 6>$null } | Should -Throw '*outside the repository*' }
        finally { Remove-Item -LiteralPath $deny -Force }
    }

    It 'scans files with extensions outside the former list (.env, .pem, .config, none)' {
        $dir = Join-Path $base 'repo-ext'
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        & git -C $dir init -q
        $mail = 'ops' + '@' + 'sample-leak.' + 'de'
        Set-Content -LiteralPath (Join-Path $dir '.env') -Value "MAIL=$mail"
        Set-Content -LiteralPath (Join-Path $dir 'cert.pem') -Value ('\\' + 'FILESRV01\share')
        Set-Content -LiteralPath (Join-Path $dir 'app.config') -Value "<add key='m' value='$mail' />"
        Set-Content -LiteralPath (Join-Path $dir 'NOTES') -Value "contact $mail"
        $findings = @(& $scriptPath -Root $dir -PassThru 6>$null)
        $files = @($findings.File | Sort-Object -Unique)
        $files | Should -Contain '.env'
        $files | Should -Contain 'cert.pem'
        $files | Should -Contain 'app.config'
        $files | Should -Contain 'NOTES'
    }

    It 'skips binary files by content' {
        $dir = Join-Path $base 'repo-bin'
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        & git -C $dir init -q
        $bytes = [Text.Encoding]::ASCII.GetBytes('ops' + '@' + 'sample-leak.' + 'de') + [byte[]](0, 1, 2)
        [IO.File]::WriteAllBytes((Join-Path $dir 'blob.dat'), $bytes)
        @(& $scriptPath -Root $dir -PassThru 6>$null) | Should -HaveCount 0
    }

    It 'reports nothing for fictitious sample data' {
        @(& $scriptPath -Root $repo -PassThru 6>$null) | Should -HaveCount 0
    }
}
