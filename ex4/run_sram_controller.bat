@echo off
cd /d "%~dp0"
C:\iverilog\bin\iverilog.exe -o sram_controller_sim.vvp sram_controller.v GS74117AX.v sram_controller_tb.v
if errorlevel 1 goto :error
::C:\iverilog\bin\vvp.exe sram_controller_sim.vvp  > task4_console.txt
C:\iverilog\bin\vvp.exe sram_controller_sim.vvp 
exit /b %errorlevel%

:error
exit /b 1
