#requires -Version 7.0
<#
    ScriptInventory - reference version of the first step when moving a script share to Git:
    an inventory that says, per script, what has to happen before it can be migrated.

    Per file: relative path, size, SHA256, last write, parse errors (AST), deprecated modules,
    hard-coded secrets (hint), test file present. Identical copies are grouped by hash.
#>

Set-StrictMode -Version Latest

$script:DeprecatedModules = @('AzureAD', 'AzureADPreview', 'MSOnline')
$script:DeprecatedCommandPattern = '^(Connect-AzureAD|Get-AzureAD\w*|Set-AzureAD\w*|New-AzureAD\w*|Connect-MsolService|Get-Msol\w*|Set-Msol\w*|New-Msol\w*)$'

function Get-ScriptInventory {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Path
    )

    $root = [IO.Path]::GetFullPath($Path)
    $files = @(Get-ChildItem -LiteralPath $root -Recurse -File -Include '*.ps1', '*.psm1' | Where-Object Name -NotLike '*.Tests.ps1')
    # a test belongs to a script only by location, not by base name alone: next to the script, in a
    # tests folder below the script's folder, or mirrored below <root>/tests
    $testPaths = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.Tests.ps1' | ForEach-Object { [void]$testPaths.Add($_.FullName) }

    foreach ($file in $files) {
        $tokens = $null
        $errors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)

        $commands = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() } | Where-Object { $_ })
        $imports = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.GetCommandName() -eq 'Import-Module' }, $true) |
            ForEach-Object { $_.CommandElements | Select-Object -Skip 1 | Where-Object { $_ -isnot [System.Management.Automation.Language.CommandParameterAst] } | ForEach-Object { $_.Extent.Text.Trim('"', "'") } })
        $requires = @()
        if ($ast.ScriptRequirements) { $requires = @($ast.ScriptRequirements.RequiredModules | ForEach-Object Name) }

        $deprecated = @(@($imports) + @($requires) | Where-Object { $script:DeprecatedModules -contains $_ }) +
            @($commands | Where-Object { $_ -match $script:DeprecatedCommandPattern })
        $text = [IO.File]::ReadAllText($file.FullName)
        $secretHint = $text -match '(?i)\$\w*(password|passwort|secret)\w*\s*=\s*[''"][^''"]{4,}[''"]' -or $text -match '(?i)ConvertTo-SecureString\s+.*-AsPlainText'

        $baseName = [IO.Path]::GetFileNameWithoutExtension($file.Name)
        $testFile = "$baseName.Tests.ps1"
        $relativeDir = [IO.Path]::GetRelativePath($root, $file.DirectoryName)
        $candidates = @(
            (Join-Path $file.DirectoryName $testFile)
            (Join-Path (Join-Path $file.DirectoryName 'tests') $testFile)
            ([IO.Path]::GetFullPath((Join-Path (Join-Path (Join-Path $root 'tests') $relativeDir) $testFile)))
        )
        $hasTests = @($candidates | Where-Object { $testPaths.Contains($_) }).Count -gt 0
        $status = if ($errors.Count -gt 0) { 'Blocked: parse error' }
        elseif ($secretHint) { 'Blocked: possible secret' }
        elseif ($deprecated.Count -gt 0) { 'Modernise: deprecated module' }
        elseif (-not $hasTests) { 'Ready: add tests' }
        else { 'Ready' }

        [pscustomobject]@{
            RelativePath = [IO.Path]::GetRelativePath($root, $file.FullName).Replace('\', '/')
            SizeBytes    = $file.Length
            Sha256       = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
            LastWriteUtc = $file.LastWriteTimeUtc.ToString('s') + 'Z'
            ParseErrors  = $errors.Count
            Deprecated   = [string[]]@($deprecated | Sort-Object -Unique)
            SecretHint   = [bool]$secretHint
            HasTests     = $hasTests
            Status       = $status
        }
    }
}

function Get-InventorySummary {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Inventory)
    $list = @($Inventory)
    $duplicates = @($list | Group-Object Sha256 | Where-Object Count -GT 1 | ForEach-Object { , [string[]]@($_.Group.RelativePath) })
    [pscustomobject]@{
        Scripts         = $list.Count
        Ready           = @($list | Where-Object Status -Like 'Ready*').Count
        Blocked         = @($list | Where-Object Status -Like 'Blocked*').Count
        Modernise       = @($list | Where-Object Status -Like 'Modernise*').Count
        WithoutTests    = @($list | Where-Object { -not $_.HasTests }).Count
        DuplicateGroups = $duplicates
    }
}

Export-ModuleMember -Function Get-ScriptInventory, Get-InventorySummary
