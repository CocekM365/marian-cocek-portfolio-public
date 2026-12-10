BeforeAll {
    Get-Module HardeningRoadmap | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'HardeningRoadmap.psm1') -Force -PassThru
    $script:examplePath = Join-Path $PSScriptRoot '..' 'roadmap.example.json'

    function global:New-SampleMeasure {
        param([hashtable]$Override = @{})
        $base = [ordered]@{
            id = 'T-1'; priority = 1; area = 'Identity'; measure = 'Sample'; license = 'E3'; stage = 'Planned'
            current = 'a'; target = 'b'; checkpoint = 'c'; source = 'https://learn.microsoft.com/en-us/sample'
        }
        foreach ($k in $Override.Keys) { $base[$k] = $Override[$k] }
        [pscustomobject]$base
    }
}

AfterAll {
    Remove-Item function:global:New-SampleMeasure -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'Example roadmap' {
    It 'is valid against an E3 licence' {
        $results = Import-HardeningRoadmap -Path $examplePath | Test-HardeningMeasure -AvailableLicenses 'E3'
        @($results | Where-Object { -not $_.Valid }) | Should -HaveCount 0
    }
}

Describe 'Test-HardeningMeasure' {
    It 'rejects an E5 measure in pilot when only E3 is licensed' {
        $r = New-SampleMeasure @{ license = 'E5'; stage = 'Pilot'; pilotGroup = 'P' } | Test-HardeningMeasure -AvailableLicenses 'E3'
        $r.Valid | Should -BeFalse
        $r.Problems -join ' ' | Should -Match 'target picture'
    }

    It 'allows the same E5 measure as Idea' {
        (New-SampleMeasure @{ license = 'E5'; stage = 'Idea' } | Test-HardeningMeasure).Valid | Should -BeTrue
    }

    It 'requires a pilot group from stage Pilot on' {
        $r = New-SampleMeasure @{ stage = 'Pilot' } | Test-HardeningMeasure
        $r.Problems | Should -Contain 'Pilot stage without pilot group'
    }

    It 'forbids Enforced without a completed audit phase' {
        $r = New-SampleMeasure @{ stage = 'Enforced'; pilotGroup = 'P' } | Test-HardeningMeasure
        $r.Problems | Should -Contain 'Enforced/Rollout without a completed audit or report phase'
        (New-SampleMeasure @{ stage = 'Enforced'; pilotGroup = 'P'; auditCompleted = $true } | Test-HardeningMeasure).Valid | Should -BeTrue
    }

    It 'requires a public source URL' {
        (New-SampleMeasure @{ source = 'chat' } | Test-HardeningMeasure).Problems | Should -Contain 'Source must be a public URL'
    }

    It 'does not accept a bare https prefix or a local host as public source' {
        foreach ($bad in 'https://', 'https://localhost/doc', 'https://192.0.2.10/doc', 'http://learn.microsoft.com/x') {
            (New-SampleMeasure @{ source = $bad } | Test-HardeningMeasure).Problems | Should -Contain 'Source must be a public URL'
        }
    }

    It 'rejects unknown stages' {
        (New-SampleMeasure @{ stage = 'Done' } | Test-HardeningMeasure).Valid | Should -BeFalse
    }
}

Describe 'Get-RoadmapReport' {
    It 'labels unlicensed measures as target picture and sorts by priority' {
        $report = Get-RoadmapReport -Measures (Import-HardeningRoadmap -Path $examplePath)
        $report | Should -Match 'E5 \(target picture\)'
        $rows = @($report -split "`n" | Select-Object -Skip 2)
        $rows[0] | Should -Match '^\| 1 \|'
        $rows[-1] | Should -Match 'ID-09'
    }

    It 'renders measures with missing fields with placeholders instead of throwing' {
        $m = [pscustomobject]@{ id = 'T-9'; priority = 2 }
        $report = Get-RoadmapReport -Measures @($m)
        $report | Should -Match '\| 2 \| T-9 \| \(missing\) \|'
    }

    It 'sorts a non-numeric priority and an unknown stage to the end' {
        $ms = @(
            (New-SampleMeasure @{ id = 'T-A'; priority = 'high' })
            (New-SampleMeasure @{ id = 'T-B'; priority = 3; stage = 'Done' })
            (New-SampleMeasure @{ id = 'T-C'; priority = 3; stage = 'Idea' })
        )
        $rows = @((Get-RoadmapReport -Measures $ms) -split "`n" | Select-Object -Skip 2)
        $rows[0] | Should -Match 'T-C'
        $rows[1] | Should -Match 'T-B'
        $rows[2] | Should -Match 'T-A'
    }

    It 'escapes a pipe inside a cell so the table stays intact' {
        $report = Get-RoadmapReport -Measures @(New-SampleMeasure @{ measure = 'Audit | Block' })
        $report | Should -Match 'Audit \\\| Block'
    }
}

Describe 'Import-HardeningRoadmap' {
    It 'names the missing measures array clearly' {
        $file = Join-Path ([IO.Path]::GetTempPath()) ('roadmap-' + [guid]::NewGuid().ToString('N') + '.json')
        Set-Content -LiteralPath $file -Value '{ "items": [] }'
        try { { Import-HardeningRoadmap -Path $file } | Should -Throw "*no 'measures' array*" }
        finally { Remove-Item -LiteralPath $file -Force }
    }
}
