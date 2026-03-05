@echo off
echo Creando copia de seguridad...

set FECHA=%date:~-4,4%%date:~-7,2%%date:~-10,2%
set HORA=%time:~0,2%%time:~3,2%%time:~6,2%
set CARPETA=C:\Backups\NominaApp_%FECHA%_%HORA%

mkdir %CARPETA%

echo Copiando archivos fuente...
copy *.pas %CARPETA%
copy *.dfm %CARPETA%
copy *.dpr %CARPETA%
copy *.res %CARPETA%
copy *.txt %CARPETA%
copy *.sqlite %CARPETA%

echo Backup completado en: %CARPETA%
pause