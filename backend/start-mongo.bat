@echo off
echo Starting MongoDB Localhost (D:\mongodb\data)...
if not exist "D:\mongodb\data" mkdir "D:\mongodb\data"
if not exist "D:\mongodb\log" mkdir "D:\mongodb\log"
"D:\mongodb\bin\mongod.exe" --dbpath "D:\mongodb\data" --logpath "D:\mongodb\log\mongod.log" --port 27017 --bind_ip 127.0.0.1
