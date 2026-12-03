# HTTP trigger: validate the request, put it on the queue, answer 202. No provisioning happens here,
# a separate queue-triggered worker executes the plan step by step.
param($Request, $TriggerMetadata)
$null = $TriggerMetadata

$body = $Request.Body
if ($body -is [string]) {
    try { $body = $body | ConvertFrom-Json -ErrorAction Stop } catch { $body = $null }
}

if ($null -eq $body) {
    Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{ StatusCode = 400; Body = @{ errors = @('Body is not valid JSON') } })
    return
}

$check = Test-ProvisioningRequest -Request $body
if (-not $check.Valid) {
    Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{ StatusCode = 400; Body = @{ errors = $check.Errors } })
    return
}

$plan = New-ProvisioningPlan -Request $body
$message = @{ requestId = [guid]::NewGuid().ToString(); request = $body; plan = $plan } | ConvertTo-Json -Depth 6 -Compress
Push-OutputBinding -Name ProvisioningQueue -Value $message
Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{ StatusCode = 202; Body = @{ status = 'Queued'; url = $plan.Url } })
