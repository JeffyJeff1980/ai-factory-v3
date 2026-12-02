---
description: Build and verification commands for the Web Forms solution
applyTo: '**/*.{aspx,ascx,master,vb,vbproj,sln,config}'
---

# Build and verification

Run from the repository root in PowerShell. Classic .NET Framework 4.8 project: use MSBuild, not `dotnet build` or `dotnet test`.

1. Build (locates MSBuild with vswhere, so the Visual Studio version and edition do not matter):
   `$ms = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe'; & $ms .\WebFormsSample.sln /nologo /v:m /restore`
2. Markup check for `.aspx`/`.ascx`/`.master` changes (MSBuild does not compile markup); run after a successful build and delete the output folder afterwards:
   `& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\aspnet_compiler.exe" -v / -p .\WebFormsSample -f "$env:TEMP\aspnet_check_out"`
3. Tests: there is no automated test project yet. Do not create one unless the assignment authorizes it, and report test execution as skipped, never as passed.

Record each command, its exit code and any skipped check. If MSBuild or `aspnet_compiler` is unavailable, report that instead of claiming a pass. Build output (`bin/`, `obj/`, `.vs/`) is git-ignored; do not commit it. Rendering in IIS Express or a browser is a separate manual check.
