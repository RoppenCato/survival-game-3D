@echo off
rem Writes out the voice of one report, on this computer and at the lowest priority (game/src/report.gd):  words.cmd <engine\whisper> <the report's folder> <names it should know>
start "" /low /b /wait "%~1\bin\Release\whisper-cli.exe" -m "%~1\model\ggml-large-v3-turbo-q5_0.bin" -f "%~2\voice.wav" -l auto -t 4 -np -nt -sns --prompt "%~3" -ojf -of "%~2\words" > "%~2\words.log" 2>&1
