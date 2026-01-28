<#
Test script for AWS DevOps Demo
- Reads API endpoint from Terraform output
- Invokes the route with curl

Usage examples:
  .\test.ps1
  .\test.ps1 -Path "/hello" -CorrelationId demo-123
#>
[CmdletBinding()]
param(
  [string]$Path = "/hello",
  [string]$CorrelationId
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $scriptDir

try {
  Get-Command terraform | Out-Null

  $endpoint = terraform output -raw api_endpoint
  if (-not $endpoint) {
    throw "Terraform output 'api_endpoint' is empty. Ensure you've applied the stack."
  }

  if ($Path.StartsWith("/")) {
    $url = "$endpoint$Path"
  } else {
    $url = "$endpoint/$Path"
  }

  Write-Host "Invoking: $url" -ForegroundColor Cyan

  $headers = @()
  if ($CorrelationId) {
    $headers += @("-H", "x-correlation-id: $CorrelationId")
  }

  & curl.exe -sS @headers "$url"
}
finally {
  Pop-Location
}
