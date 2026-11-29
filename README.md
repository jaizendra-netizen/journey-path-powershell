# JourneyPath

PowerShell module. Give it a touch-level CSV (one row per touch) and it summarises the journeys: conversion rate, touches per journey, and the most common first touches, last touches and full paths of the journeys that converted. It counts paths; it is not an attribution model and it assigns no credit to any channel. It reads one file you give it and never sends anything.

Part of the [OneGTMLab](https://www.onegtmlab.dev) free GTM tools. Background on the idea: [multi-touch attribution](https://www.onegtmlab.dev/glossary/multi-touch-attribution).

## Install

```
Install-Module JourneyPath
```

## Use

The CSV has four columns: journey_id, step (a whole number giving the order of the touch inside the journey), channel and converted (yes or no, the same on every row of a journey). Touches are sorted by step, so the rows may be in any order. Channel names are compared exactly as written. Percentages and averages are shown to 1 decimal; ties in the top lists are listed alphabetically. Errors (missing file, missing column, bad step, bad converted value, a repeated step inside a journey, a journey with mixed converted values, no rows) throw a clear message that names the data row or the journey. The function also returns an object with Journeys, Converted, FirstTouches, LastTouches, Paths and Report.

```
$ pwsh -NoProfile -Command "Import-Module ./JourneyPath; (Get-JourneyPath -Path sample.csv).Report"
Journeys: 8
Converted journeys: 5 (62.5%)
Average touches, converted: 2.4
Average touches, not converted: 2.0
Single-touch share of converted journeys: 20.0%
Top first touches (converted)
  2  Alpha
  2  Beta
  1  Delta
Top last touches (converted)
  4  Gamma
  1  Delta
Top paths (converted)
  2  Alpha > Beta > Gamma
  1  Beta > Delta > Gamma
  1  Beta > Gamma
```

## Test

```
pwsh -NoProfile -File tests/Test-JourneyPath.ps1
```

Offline, no network calls, no dependencies beyond the language runtime. MIT licensed.
