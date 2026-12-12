@ECHO OFF
PUSHD "%~dp0"
set _arch=x86
IF "%PROCESSOR_ARCHITECTURE%"=="AMD64" (set _arch=x86_64)
IF DEFINED PROCESSOR_ARCHITEW6432 (set _arch=x86_64)
sc stop "AnonymousService"
sc delete "AnonymousService"
sc create "AnonymousService" binPath= "\"%CD%\%_arch%\anonymous.exe\" -5 --dns-addr 77.88.8.8 --dns-port 1253 --dnsv6-addr 2a02:6b8::feed:0ff --dnsv6-port 1253 --blacklist \"%CD%\b.txt\"" start= "auto"
sc description "AnonymousService" "Passive Deep Packet Inspection blocker and Active DPI circumvention utility by AnonymousService"
sc start "AnonymousService"
POPD

