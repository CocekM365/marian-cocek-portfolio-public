# Lab profile: load the shared module once per worker (no secrets here, the worker uses a managed identity).
$modulePath = Join-Path $PSScriptRoot '..' 'Provisioning.psm1'
if (-not (Get-Module -Name Provisioning)) { Import-Module $modulePath -Force }
