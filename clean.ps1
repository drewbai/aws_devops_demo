<#
Cleanup script for AWS DevOps Demo
- Destroys Terraform-managed resources
- Optionally removes local build artifacts

Usage examples:
  .\clean.ps1
  .\clean.ps1 -Region us-west-2 -AutoApprove
  .\clean.ps1 -RemoveBuild
#>
[CmdletBinding()]
param(
  [string]$Region = "us-east-1",
  [string]$Project = "aws-devops-demo",
  [switch]$AutoApprove,
  [switch]$RemoveBuild
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $scriptDir

try {
  Get-Command terraform | Out-Null

  # Initialize to ensure backend/plugins present
  terraform init

  Write-Host "Destroying resources in region '$Region' (project '$Project')" -ForegroundColor Yellow
  if ($AutoApprove) {
    terraform destroy -auto-approve -var "region=$Region" -var "project=$Project"
  } else {
    terraform destroy -var "region=$Region" -var "project=$Project"
  }

  if ($RemoveBuild) {
    $buildDir = Join-Path $scriptDir "build"
    if (Test-Path $buildDir) {
      Write-Host "Removing build artifacts at '$buildDir'" -ForegroundColor Yellow
      Remove-Item -Recurse -Force $buildDir
    }
  }

  Write-Host "Cleanup complete." -ForegroundColor Green
}
finally {
  Pop-Location
}
