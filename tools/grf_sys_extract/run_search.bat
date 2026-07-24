@echo off
cd /d "c:\Users\tobyroman\Desktop\RO_Offline\tools\GRFEditor\GrfCL\GrfCL"
echo. | GrfCL.exe -breakOnExceptions false -cpuPerf true -encoding 949 -open "c:\Users\tobyroman\Desktop\RO_Offline\client\data.grf" -search "PrivateAirplane" -break
