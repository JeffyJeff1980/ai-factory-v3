# Web Forms Sample

Minimal ASP.NET Web Forms Web Application targeting .NET Framework 4.8, written in VB.NET.

## Run

1. Install Visual Studio 2022 with ASP.NET and web development workload, IIS Express, and .NET Framework 4.8 targeting pack.
2. Open WebFormsSample.sln.
3. Set WebFormsSample as startup project if necessary, then select IIS Express and press F5.
4. Open Default.aspx if the browser does not open it automatically.

## Behavior

Enter a name and click Say hello. Empty or whitespace-only names show a validation message. The greeting is HTML-encoded. No database or NuGet packages are required.

## Suggested agent task

Add a Reset button that clears the name and greeting. Preserve existing validation and greeting behavior. Update markup, designer declarations and code-behind as needed.

## Verification

Project files were generated and structurally checked, but not compiled or run on Windows/IIS Express.
