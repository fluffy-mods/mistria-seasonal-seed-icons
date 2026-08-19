$env:EXIT_ON_COMPLETE = 'true'

../../ModsOfMistriaInstaller-cli.exe
../../FieldsOfMistria.exe --auto-start continue --debug-tools=true | Write-Host
