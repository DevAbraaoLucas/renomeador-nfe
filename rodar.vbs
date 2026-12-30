' roda o scan.py que esta na mesma pasta deste arquivo (funciona com espacos no caminho)
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
pasta = fso.GetParentFolderName(WScript.ScriptFullName)
shell.Run "python """ & fso.BuildPath(pasta, "scan.py") & """"
