@echo off

set argc=1
for %%a in (%*) do set /A argc+=1
if %argc% neq 2 (
	call:ptem_usage
	exit /b 0
)
if %1 equ init (
	call:ptem_init
) else if %1 equ rm (
	call:ptem_rm
) else if %1 equ dep (
	call:ptem_dep
) else if %1 equ venv (
	call:ptem_venv
) else if %1 equ devenv (
	call:ptem_devenv
) else if %1 equ help (
	call:ptem_usage
) else (
	call:ptem_usage
)
exit /b 0
:ptem_usage
echo usage:
echo command: ptem init
echo effect: init python virtual environment
echo:
echo command: ptem rm
echo effect: delete virtual environment
echo:
echo command: ptem dep
echo effect: install dependencies in requirements.txt
echo:
echo command: ptem venv
echo effect: enter python virtual environment
echo:
echo command: ptem devenv
echo effect: exit python virtual environment
echo:
echo command: ptem help
echo effect: check usage
goto:eof

:ptem_init
if exist .\.venv (
	echo virtual environment may exists
) else (
	echo init python virtual environment
	python -m venv .venv
)
goto:eof

:ptem_rm
if exist .\.venv\Scripts\deactivate.bat (
	echo exit python virtual environment [if in]
	deactivate
	echo deleting python virtual environment
	rmdir /s /q .venv
) else (
	echo there is no virtural environment
)
goto:eof

:ptem_dep
if exist .\.venv\Scripts\activate.bat (
	echo enter python virutal environment [if not in]
	call .\.venv\Scripts\activate.bat
	echo installing dependencies in requirements.txt
	pip install -r requirements.txt
) else (
	setlocal enabledelayedexpansion
	call:ask_init ask_init_ret
	if !ask_init_ret! equ 1 (
		echo do you want to install dependency now? [Y/N]
		set /p inp=input:
		if !inp! equ Y (
			call:ptem_dep
		)
	)
)
goto:eof

:ptem_venv
if exist .\.venv\Scripts\activate.bat (
	echo enter python virtual environment
	call .\.venv\Scripts\activate.bat
) else (
	call:ask_init ask_init_ret
)
goto:eof

:ptem_devenv
if exist .\.venv\Scripts\deactivate.bat (
	echo exit python virtual environment [if in]
	deactivate
) else (
	echo there is no virtual environment
	echo you can try to execute [ptem init]
)
goto:eof

:ask_init
setlocal enabledelayedexpansion
echo there is no virutal environment
echo do you want to create virutal environment? [Y/N]
set /p inp=input:
if !inp! equ Y (
	endlocal enabledelayedexpansion
	set %~1=1
	call:ptem_init
) else (
	endlocal enabledelayedexpansion
	set %~1=0
)
goto:eof
