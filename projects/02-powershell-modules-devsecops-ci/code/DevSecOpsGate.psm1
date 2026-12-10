#requires -Version 5.1
<#
    DevSecOpsGate: reference version of the CI quality and release gate for a PowerShell script collection.

    Gate idea:
      - CI-Diagnostics is always produced.
      - CI-Approved is produced only when every gate is green.
      - Scripts that write via Microsoft Graph stay blocked until their exact relative path
        is on an allowlist after an individual review. An empty allowlist blocks them all.
#>

Set-StrictMode -Version Latest

$script:SecretPatterns = @(
    @{ Name = 'PasswordAssignment'; Pattern = '(?i)\$\w*(password|passwort|pwd|secret|clientsecret)\w*\s*=\s*[''"][^''"]{4,}[''"]' }
    @{ Name = 'ConvertToSecureStringPlain'; Pattern = '(?i)ConvertTo-SecureString\s+.*-AsPlainText' }
    @{ Name = 'PrivateKeyBlock'; Pattern = '-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----' }
    @{ Name = 'BearerToken'; Pattern = '(?i)bearer\s+[A-Za-z0-9\-_]{20,}\.[A-Za-z0-9\-_]{10,}' }
    @{ Name = 'ConnectionStringKey'; Pattern = '(?i)(AccountKey|SharedAccessKey)=[A-Za-z0-9+/=]{20,}' }
    @{ Name = 'Guid'; Pattern = '\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b' }
    # the allowed test domains must match as the complete domain: user@contoso.com.example.org is a hit
    @{ Name = 'MailAddress'; Pattern = '\b[A-Za-z0-9._%+-]+@(?!(?:contoso|example)\.com(?![A-Za-z0-9.-]))[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b' }
)

# file types the secret scan reads in a folder
$script:ScanIncludes = @('*.ps1', '*.psm1', '*.psd1', '*.ps1xml', '*.json', '*.yml', '*.yaml', '*.xml', '*.config', '*.env', '*.txt', '*.csv', '*.pem')

# Microsoft Graph PowerShell commands that only read or manage the session, every other *-Mg* command
# counts as a write candidate, so a new or unknown write verb is blocked instead of slipping through
$script:GraphReadOnlyCommands = @(
    'Connect-MgGraph', 'Disconnect-MgGraph', 'Get-MgContext', 'Get-MgEnvironment', 'Get-MgProfile', 'Select-MgProfile',
    'Find-MgGraphCommand', 'Find-MgGraphPermission', 'Get-MgRequestContext', 'Set-MgRequestContext'
)
$script:GraphRequestCommands = @('Invoke-MgGraphRequest', 'Invoke-GraphRequest')
$script:HttpMethods = @('GET', 'POST', 'PATCH', 'PUT', 'DELETE', 'HEAD', 'OPTIONS', 'TRACE', 'MERGE')

function Find-SecretCandidate {
    <#
    .SYNOPSIS
        Returns lines that look like secrets or personal data. Every hit needs a human decision.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Path
    )

    $files = if (Test-Path -LiteralPath $Path -PathType Container) {
        Get-ChildItem -LiteralPath $Path -Recurse -File -Include $script:ScanIncludes
    }
    else { Get-Item -LiteralPath $Path }

    foreach ($file in $files) {
        $lineNo = 0
        foreach ($line in [IO.File]::ReadAllLines($file.FullName)) {
            $lineNo++
            foreach ($rule in $script:SecretPatterns) {
                if ($line -match $rule.Pattern) {
                    [pscustomobject]@{ File = $file.FullName; Line = $lineNo; Rule = $rule.Name }
                }
            }
        }
    }
}

function Find-GraphWriteCall {
    <#
    .SYNOPSIS
        Finds writing Microsoft Graph calls with the PowerShell AST (not with plain text search).
    .DESCRIPTION
        Conservative: every Graph PowerShell command (Verb-Mg*) except Get-Mg* and a short list of
        session commands is a write candidate (New, Update, Remove, Set, Add, Invoke, Confirm, ...).
        Invoke-MgGraphRequest counts when its method is not GET, and also when the method cannot be
        resolved statically (variable, expression or splatting), unknown is never read-only.
        Every parse error is returned as its own finding.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Path
    )

    $tokens = $null
    $parseErrors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors.Count -gt 0) {
        foreach ($parseError in $parseErrors) {
            [pscustomobject]@{ File = $Path; Line = $parseError.Extent.StartLineNumber; Command = '<ParseError>'; Method = $null }
        }
        return
    }

    $commands = $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true)
    foreach ($cmd in $commands) {
        $name = $cmd.GetCommandName()
        if (-not $name) { continue }
        if ($script:GraphRequestCommands -contains $name) {
            $method = Get-GraphRequestMethod -Command $cmd
            if ($method -ne 'GET') {
                [pscustomobject]@{ File = $Path; Line = $cmd.Extent.StartLineNumber; Command = $name; Method = $method }
            }
            continue
        }
        if ($name -match '^[A-Za-z]+-Mg\w' -and $name -notmatch '^Get-Mg' -and $script:GraphReadOnlyCommands -notcontains $name) {
            [pscustomobject]@{ File = $Path; Line = $cmd.Extent.StartLineNumber; Command = $name; Method = $null }
        }
    }
}

function Get-GraphRequestMethod {
    <#
    .SYNOPSIS
        Resolves the HTTP method of one Invoke-MgGraphRequest call, or '<unresolved>'.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.CommandAst]$Command
    )

    $elements = $Command.CommandElements
    $valueAst = $null
    $hasMethod = $false
    $splatted = $false
    for ($i = 1; $i -lt $elements.Count; $i++) {
        $el = $elements[$i]
        if ($el -is [System.Management.Automation.Language.VariableExpressionAst] -and $el.Splatted) { $splatted = $true }
        if ($el -is [System.Management.Automation.Language.CommandParameterAst] -and
            'Method'.StartsWith($el.ParameterName, [StringComparison]::OrdinalIgnoreCase) -and $el.ParameterName.Length -ge 2) {
            $hasMethod = $true
            $valueAst = if ($el.Argument) { $el.Argument } elseif ($i + 1 -lt $elements.Count) { $elements[$i + 1] } else { $null }
        }
    }
    if (-not $hasMethod) {
        # -Method is the first positional parameter, a splat may carry it as well
        if ($splatted) { return '<unresolved>' }
        $first = if ($elements.Count -gt 1) { $elements[1] } else { $null }
        if ($first -is [System.Management.Automation.Language.StringConstantExpressionAst] -and
            $script:HttpMethods -contains $first.Value.ToUpperInvariant()) {
            return $first.Value.ToUpperInvariant()
        }
        if ($null -ne $first -and $first -isnot [System.Management.Automation.Language.CommandParameterAst] -and
            $first -isnot [System.Management.Automation.Language.StringConstantExpressionAst]) {
            return '<unresolved>'
        }
        return 'GET'
    }
    if ($valueAst -is [System.Management.Automation.Language.StringConstantExpressionAst] -and
        $script:HttpMethods -contains $valueAst.Value.ToUpperInvariant()) {
        return $valueAst.Value.ToUpperInvariant()
    }
    return '<unresolved>'
}

function Test-ReleaseGate {
    <#
    .SYNOPSIS
        Decides whether a CI run may publish the CI-Approved artifact.
    .OUTPUTS
        PSCustomObject with Approved (bool), Reasons (string[]) and BlockedWriteScripts (string[]).
    #>
    [CmdletBinding()]
    param(
        [int]$PesterFailed = 0,
        [int]$PesterTotal = 0,
        [int]$AnalyzerErrors = 0,
        [bool]$AnalyzerAvailable = $true,
        [int]$SecretFindings = 0,
        [string[]]$SyntaxBlocklistHits = @(),
        [string[]]$GraphWriteScripts = @(),
        [string[]]$WriteAllowlist = @()
    )

    $reasons = New-Object System.Collections.Generic.List[string]
    if ($PesterTotal -eq 0) { $reasons.Add('No tests were run, an empty run is not green') }
    if ($PesterFailed -gt 0) { $reasons.Add("Pester: $PesterFailed failed") }
    if (-not $AnalyzerAvailable) { $reasons.Add('PSScriptAnalyzer not available, the analyzer gate cannot be green') }
    if ($AnalyzerErrors -gt 0) { $reasons.Add("PSScriptAnalyzer: $AnalyzerErrors errors") }
    if ($SecretFindings -gt 0) { $reasons.Add("Secret scan: $SecretFindings open findings") }
    foreach ($hit in $SyntaxBlocklistHits) { $reasons.Add("Known syntax error: $hit") }

    $blocked = @($GraphWriteScripts | Where-Object { $WriteAllowlist -notcontains $_ } | Sort-Object -Unique)
    foreach ($script in $blocked) { $reasons.Add("Graph write script not individually approved: $script") }

    [pscustomobject]@{
        Approved            = ($reasons.Count -eq 0)
        Reasons             = [string[]]$reasons
        BlockedWriteScripts = [string[]]$blocked
    }
}

Export-ModuleMember -Function Find-SecretCandidate, Find-GraphWriteCall, Test-ReleaseGate
