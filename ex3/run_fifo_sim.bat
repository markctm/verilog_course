@echo off
cd /d "%~dp0"
C:\iverilog\bin\iverilog.exe -o fifo_sim.vvp fifo8.v fifo8_tb.v
if errorlevel 1 goto :error
C:\iverilog\bin\vvp.exe fifo_sim.vvp  > task3_console.txt
::C:\iverilog\bin\vvp.exe fifo_sim.vvp 
exit /b %errorlevel%

:error
exit /b 1
