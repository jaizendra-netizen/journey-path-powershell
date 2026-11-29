@{
RootModule = 'JourneyPath.psm1'
ModuleVersion = '1.0.0'
GUID = '77af350c-49e9-44f1-a835-1e84598d43f8'
Author = 'OneGTMLab'
CompanyName = 'OneGTMLab'
Copyright = '(c) 2026 OneGTMLab. MIT licensed.'
Description = 'Summarise customer journeys from a touch-level CSV: conversion rate, touches per journey, and the most common first touches, last touches and full paths of converted journeys. Offline.'
PowerShellVersion = '5.1'
FunctionsToExport = 'Get-JourneyPath'
CmdletsToExport = @()
VariablesToExport = @()
AliasesToExport = @()
PrivateData = @{
    PSData = @{
        Tags = 'multi-touch-attribution', 'attribution', 'journey', 'funnel', 'csv', 'gtm', 'onegtmlab'
        LicenseUri = 'https://github.com/jaizendra-netizen/journey-path-powershell/blob/main/LICENSE'
        ProjectUri = 'https://www.onegtmlab.dev/glossary/multi-touch-attribution'
        ReleaseNotes = 'First release.'
    }
}
}
