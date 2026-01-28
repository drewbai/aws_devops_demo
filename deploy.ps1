<#
Deploy script for AWS DevOps Demo
- Packages Lambda into build/lambda.zip
- Runs Terraform init/apply (or destroy)

Usage examples:
  .\deploy.ps1
  .\deploy.ps1 -Region us-west-2
  .\deploy.ps1 -Plan
  .\deploy.ps1 -Destroy -AutoApprove
#>
[CmdletBinding()]
param(
  [string]$Region = "us-east-1",
  [string]$Project = "aws-devops-demo",
  [switch]$Destroy,
  [switch]$Plan,
  [switch]$AutoApprove,
  [switch]$SkipPackage
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $scriptDir

try {
  # Ensure Terraform is available
  Get-Command terraform | Out-Null

  if (-not $SkipPackage) {
    Write-Host "Packaging Lambda -> build/lambda.zip"
    $buildDir = Join-Path $scriptDir "build"
    New-Item -ItemType Directory -Force $buildDir | Out-Null
    $zipPath = Join-Path $buildDir "lambda.zip"
    $lambdaPy = Join-Path $scriptDir "lambda_function.py"
    Compress-Archive -Path $lambdaPy -DestinationPath $zipPath -Force
  }

  # Initialize Terraform
  terraform init

  if ($Destroy) {
    Write-Host "Destroying Terraform resources in region '$Region' (project '$Project')" -ForegroundColor Yellow
    terraform destroy -var "region=$Region" -var "project=$Project" -auto-approve
    return
  }

  if ($Plan) {
    Write-Host "Running terraform plan" -ForegroundColor Cyan
    terraform plan -var "region=$Region" -var "project=$Project"
  }

  Write-Host "Applying Terraform deployment" -ForegroundColor Green
  if ($AutoApprove) {
    terraform apply -auto-approve -var "region=$Region" -var "project=$Project"
  } else {
    terraform apply -var "region=$Region" -var "project=$Project"
  }

  # Output endpoint and test hint
  $endpoint = terraform output -raw api_endpoint
  Write-Host "API endpoint: $endpoint" -ForegroundColor Green
  Write-Host "Test: curl.exe -sS \"$endpoint/hello\""
}
finally {
  Pop-Location
}
