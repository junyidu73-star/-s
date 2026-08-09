Dim objShell, objFSO, strPath, strBackendCmd, strFrontendCmd

Set objShell = CreateObject("WScript.Shell")
Set objFSO = CreateObject("Scripting.FileSystemObject")

' 获取脚本所在目录
strPath = objFSO.GetParentFolderName(WScript.ScriptFullName)

' 清理进程
objShell.Run "taskkill /F /IM python.exe", 0, True
objShell.Run "taskkill /F /IM node.exe", 0, True
WScript.Sleep 2000

' 后端命令
strBackendCmd = "cd /d """ & strPath & """ && call venv\Scripts\activate.bat && python -m uvicorn backend.main:app --port 8000"

' 前端命令
strFrontendCmd = "cd /d """ & strPath & "\frontend"" && call npm run dev"

' 启动后端窗口
objShell.Run "cmd /k " & strBackendCmd, 1, False

' 等待后端启动
WScript.Sleep 3000

' 启动前端窗口
objShell.Run "cmd /k " & strFrontendCmd, 1, False

' 显示提示
MsgBox "应用已启动！" & vbCrLf & vbCrLf & _
  "后端: http://localhost:8000" & vbCrLf & _
  "前端: http://localhost:3000" & vbCrLf & vbCrLf & _
  "请在浏览器中打开前端地址", vbInformation, "PRISMA 应用"
