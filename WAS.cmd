@set iasver=1.2
@setlocal DisableDelayedExpansion
::@chcp 65001
@echo off

::============================================================================
::
::   WinRAR Activation Script (WAS) 简体中文翻译版本
::
::
::   简体中文翻译版本 By 溯 :
::   https://silver.yukaidi.com/s/3WrcB       
::
::============================================================================

::  To activate, run the script with "/act" parameter or change 0 to 1 in below line
set _activate=0

::  To Freeze the 30 days trial period, run the script with "/frz" parameter or change 0 to 1 in below line
set _freeze=0

::  To reset the activation and trial, run the script with "/res" parameter or change 0 to 1 in below line
set _reset=0

::  If value is changed in above lines or parameter is used then script will run in unattended mode

::========================================================================================================================================

::  Set Path variable, it helps if it is misconfigured in the system

set "PATH=%SystemRoot%\System32;%SystemRoot%\System32\wbem;%SystemRoot%\System32\WindowsPowerShell\v1.0\"
if exist "%SystemRoot%\Sysnative\reg.exe" (
set "PATH=%SystemRoot%\Sysnative;%SystemRoot%\Sysnative\wbem;%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\;%PATH%"
)

:: Re-launch the script with x64 process if it was initiated by x86 process on x64 bit Windows
:: or with ARM64 process if it was initiated by x86/ARM32 process on ARM64 Windows

set "_cmdf=%~f0"
for %%# in (%*) do (
if /i "%%#"=="r1" set r1=1
if /i "%%#"=="r2" set r2=1
)

if exist %SystemRoot%\Sysnative\cmd.exe if not defined r1 (
setlocal EnableDelayedExpansion
start %SystemRoot%\Sysnative\cmd.exe /c ""!_cmdf!" %* r1"
exit /b
)

:: Re-launch the script with ARM32 process if it was initiated by x64 process on ARM64 Windows

if exist %SystemRoot%\SysArm32\cmd.exe if %PROCESSOR_ARCHITECTURE%==AMD64 if not defined r2 (
setlocal EnableDelayedExpansion
start %SystemRoot%\SysArm32\cmd.exe /c ""!_cmdf!" %* r2"
exit /b
)

::========================================================================================================================================

set "blank="
set "mas=https://github.com/cjhdevact/IDM-Activation-Script-Chinses/wiki/"

::  Check if Null service is working, it's important for the batch script

sc query Null | find /i "RUNNING"
if %errorlevel% NEQ 0 (
echo:
echo Null 服务未运行，脚本可能会崩溃。。。
echo:
echo:
echo 帮助 - %mas%IAS-Help#troubleshoot
echo:
echo:
ping 127.0.0.1 -n 10
)
cls

::  Check LF line ending

pushd "%~dp0"
>nul findstr /v "$" "%~nx0" && (
echo:
echo 错误：脚本有LF行尾问题，或者脚本末尾缺少空行。
echo:
ping 127.0.0.1 -n 6 >nul
popd
exit /b
)
popd

::========================================================================================================================================

cls
color 07
title  WinRAR 激活脚本 %iasver%

set _args=
set _elev=
set _unattended=0

set _args=%*
if defined _args set _args=%_args:"=%
if defined _args (
for %%A in (%_args%) do (
if /i "%%A"=="-el"  set _elev=1
if /i "%%A"=="/res" set _reset=1
if /i "%%A"=="/frz" set _freeze=1
if /i "%%A"=="/act" set _activate=1
)
)

for %%A in (%_activate% %_freeze% %_reset%) do (if "%%A"=="1" set _unattended=1)

::========================================================================================================================================

set "nul1=1>nul"
set "nul2=2>nul"
set "nul6=2^>nul"
set "nul=>nul 2>&1"

set psc=powershell.exe
set winbuild=1
for /f "tokens=6 delims=[]. " %%G in ('ver') do set winbuild=%%G

set _NCS=1
if %winbuild% LSS 10586 set _NCS=0
if %winbuild% GEQ 10586 reg query "HKCU\Console" /v ForceV2 %nul2% | find /i "0x0" %nul1% && (set _NCS=0)

if %_NCS% EQU 1 (
for /F %%a in ('echo prompt $E ^| cmd') do set "esc=%%a"
set     "Red="41;97m""
set    "Gray="100;97m""
set   "Green="42;97m""
set    "Blue="44;97m""
set  "_White="40;37m""
set  "_Green="40;92m""
set "_Yellow="40;93m""
) else (
set     "Red="Red" "white""
set    "Gray="Darkgray" "white""
set   "Green="DarkGreen" "white""
set    "Blue="Blue" "white""
set  "_White="Black" "Gray""
set  "_Green="Black" "Green""
set "_Yellow="Black" "Yellow""
)

set "nceline=echo: &echo ==== ERROR ==== &echo:"
set "eline=echo: &call :_color %Red% "==== ERROR ====" &echo:"
set "line=___________________________________________________________________________________________________"
set "_buf={$W=$Host.UI.RawUI.WindowSize;$B=$Host.UI.RawUI.BufferSize;$W.Height=34;$B.Height=300;$Host.UI.RawUI.WindowSize=$W;$Host.UI.RawUI.BufferSize=$B;}"

::========================================================================================================================================

if %winbuild% LSS 7600 (
%nceline%
echo 不支持当前系统版本 [%winbuild%].
echo 本项目仅支持 Windows 7/8/8.1/10/11 以及对应的服务器版本。
goto done2
)

for %%# in (powershell.exe) do @if "%%~$PATH:#"=="" (
%nceline%
echo 无法在系统中找到 powershell.exe。
goto done2
)

::========================================================================================================================================

::  Fix for the special characters limitation in path name

set "_work=%~dp0"
if "%_work:~-1%"=="\" set "_work=%_work:~0,-1%"

set "_batf=%~f0"
set "_batp=%_batf:'=''%"

set _PSarg="""%~f0""" -el %_args%
set _PSarg=%_PSarg:'=''%

set "_appdata=%appdata%"
set "_ttemp=%userprofile%\AppData\Local\Temp"

setlocal EnableDelayedExpansion

::========================================================================================================================================

echo "!_batf!" | find /i "!_ttemp!" %nul1% && (
if /i not "!_work!"=="!_ttemp!" (
%eline%
echo 脚本从临时文件夹启动，
echo 最有可能的是，您直接从压缩文件运行脚本。
echo:
echo 提取压缩文件，并从提取的文件夹中启动脚本。
goto done2
)
)

::========================================================================================================================================

::  Check PowerShell

REM :PowerShellTest: $ExecutionContext.SessionState.LanguageMode :PowerShellTest:

%psc% "$f=[io.file]::ReadAllText('!_batp!') -split ':PowerShellTest:\s*';iex ($f[1])" | find /i "FullLanguage" %nul1% || (
%eline%
%psc% $ExecutionContext.SessionState.LanguageMode
echo:
echo PowerShell 没有正常运行。正在关闭中...
echo 如果您对 Powershell 应用了限制，请撤消这些更改。
echo:
echo 在该页面获取帮助。 %mas%IAS-Help#troubleshoot
goto done2
)

::========================================================================================================================================

::  Elevate script as admin and pass arguments and preventing loop

%nul1% fltmc || (
if not defined _elev %psc% "start cmd.exe -arg '/c \"!_PSarg!\"' -verb runas" && exit /b
%eline%
echo 该脚本需要管理员权限。
echo 要使用管理员权限运行，在该脚本右键点击"以管理员身份运行"。
goto done2
)

::========================================================================================================================================

::  Disable QuickEdit and launch from conhost.exe to avoid Terminal app

set quedit=
set terminal=

if %_unattended%==1 (
set quedit=1
set terminal=1
)

for %%# in (%_args%) do (if /i "%%#"=="-qedit" set quedit=1)

if %winbuild% LSS 10586 (
reg query HKCU\Console /v QuickEdit %nul2% | find /i "0x0" %nul1% && set quedit=1
)

if %winbuild% GEQ 17763 (
set "launchcmd=start conhost.exe %psc%"
) else (
set "launchcmd=%psc%"
)

set "d1=$t=[AppDomain]::CurrentDomain.DefineDynamicAssembly(4, 1).DefineDynamicModule(2, $False).DefineType(0);"
set "d2=$t.DefinePInvokeMethod('GetStdHandle', 'kernel32.dll', 22, 1, [IntPtr], @([Int32]), 1, 3).SetImplementationFlags(128);"
set "d3=$t.DefinePInvokeMethod('SetConsoleMode', 'kernel32.dll', 22, 1, [Boolean], @([IntPtr], [Int32]), 1, 3).SetImplementationFlags(128);"
set "d4=$k=$t.CreateType(); $b=$k::SetConsoleMode($k::GetStdHandle(-10), 0x0080);"

if defined quedit goto :skipQE
%launchcmd% "%d1% %d2% %d3% %d4% & cmd.exe '/c' '!_PSarg! -qedit'" &exit /b
:skipQE

::========================================================================================================================================

cls
title  WinRAR 激活脚本 %iasver%

echo:
echo 正在初始化...

::  Check WMI

%psc% "Get-WmiObject -Class Win32_ComputerSystem | Select-Object -Property CreationClassName" %nul2% | find /i "computersystem" %nul1% || (
%eline%
%psc% "Get-WmiObject -Class Win32_ComputerSystem | Select-Object -Property CreationClassName"
echo:
echo WMI 没有正常运行。正在关闭中...
echo:
echo 在该页面获取帮助。 %mas%IAS-Help#troubleshoot
goto done2
)

::  Check user account SID

set _sid=
for /f "delims=" %%a in ('%psc% "([System.Security.Principal.NTAccount](Get-WmiObject -Class Win32_ComputerSystem).UserName).Translate([System.Security.Principal.SecurityIdentifier]).Value" %nul6%') do (set _sid=%%a)
 
reg query HKU\%_sid%\Software %nul% || (
for /f "delims=" %%a in ('%psc% "$explorerProc = Get-Process -Name explorer | Where-Object {$_.SessionId -eq (Get-Process -Id $pid).SessionId} | Select-Object -First 1; $sid = (gwmi -Query ('Select * From Win32_Process Where ProcessID=' + $explorerProc.Id)).GetOwnerSid().Sid; $sid" %nul6%') do (set _sid=%%a)
)

reg query HKU\%_sid%\Software %nul% || (
%eline%
echo:
echo [%_sid%]
echo 没有找到用户SID。正在关闭中...
echo:
echo 在该页面获取帮助。 %mas%IAS-Help#troubleshoot
goto done2
)

::========================================================================================================================================

::  Check if the current user SID is syncing with the HKCU entries

%nul% reg delete HKCU\IAS_TEST /f
%nul% reg delete HKU\%_sid%\IAS_TEST /f

set HKCUsync=$null
%nul% reg add HKCU\IAS_TEST
%nul% reg query HKU\%_sid%\IAS_TEST && (
set HKCUsync=1
)

%nul% reg delete HKCU\IAS_TEST /f
%nul% reg delete HKU\%_sid%\IAS_TEST /f

::========================================================================================================================================

if %_reset%==1 goto :_reset
if %_activate%==1 goto :_activate_winrar
if %_freeze%==1 goto :_freeze_trial

::========================================================================================================================================

:MainMenu

cls
title  WinRAR 激活脚本 %iasver%
if not defined terminal mode 75, 28

echo:
echo:
call :_color2 %_White% "             " %_Green% "由 溯 创建此脚本执行便捷化激活 "
echo:            ___________________________________________________ 
echo:
echo:               yukaidi: 
echo:               https://silver.yukaidi.com/s/3WrcB
echo:            ___________________________________________________ 
echo:                                                               
echo:               [1] 激活WinRAR
echo:               [2] 冻结评估期限
echo:               [3] 重置激活 / 评估期限状态
echo:               _____________________________________________   
echo:                                                               
echo:               [4] 下载 WinRAR
echo:               [5] 帮助
echo:               [0] 退出
echo:            ___________________________________________________
echo:         
call :_color2 %_White% "             " %_Green% "通过键盘选择一个选项 [1,2,3,4,5,0]"
choice /C:123450 /N
set _erl=%errorlevel%

if %_erl%==0 exit /b
if %_erl%==5 start https://github.com/cjhdevact/IDM-Activation-Script-Chinese & goto MainMenu
if %_erl%==4 start https://www.rarlab.com/download.htm & goto MainMenu
if %_erl%==3 goto _reset
if %_erl%==2 goto :_freeze_trial
if %_erl%==1 goto :_activate_winrar
goto :MainMenu

::========================================================================================================================================

:_activate_winrar

cls
title   激活 WinRAR
if not defined terminal mode 113, 35
if not defined terminal %psc% "&%_buf%" %nul%

echo:
echo 正在激活 WinRAR...
echo:

:: 终止WinRAR进程
taskkill /f /im winrar.exe 2>nul
if errorlevel 1 (
    echo 未找到运行的WinRAR进程。
) else (
    echo 已终止WinRAR进程。
)

echo:
echo 正在启动Windows搜索服务以查找WinRAR安装目录...
echo:

:: 启动Windows搜索服务
echo 正在启动windows搜索服务...
net start "WSearch" >nul 2>&1
if errorlevel 1 (
    echo 警告: 无法启动Windows搜索服务，将使用备用查找方法。
)

:: 使用多种方法查找WinRAR安装路径
set "WinRARPath="
set "found=0"

echo 正在搜索WinRAR安装目录，请稍候...
echo:

:: 方法1: 使用Windows索引搜索WinRAR.exe

for /f "delims=" %%a in ('%psc% "try { $search = New-Object -ComObject Microsoft.Search.Interop.CSMSearch; $conn = $search.Connect(); $catalog = $search.GetCatalog('SystemIndex'); $query = 'SELECT System.ItemPathDisplay FROM SYSTEMINDEX WHERE System.FileName = ''WinRAR.exe'' AND System.ItemType = ''.exe'''; $result = $catalog.Query($query, 1, 0, '', '', 0); if ($result.Count -gt 0) { $result[0].GetValue('System.ItemPathDisplay') } } catch { '' }" 2^>nul') do (
    if not "%%a"=="" (
        set "WinRARPath=%%a"
        set found=1
        echo [成功] 通过Windows索引找到: %%a
    )
)

:: 方法2: 如果索引搜索失败，使用PowerShell的文件搜索
if "!found!"=="0" (
    echo [失败] Windows索引搜索未找到，正在尝试使用文件系统搜索...
    for /f "delims=" %%a in ('%psc% "Get-ChildItem -Path 'C:\' -Filter 'WinRAR.exe' -Recurse -ErrorAction SilentlyContinue ^| Select-Object -First 1 -ExpandProperty FullName" 2^>nul') do (
        if not "%%a"=="" (
            set "WinRARPath=%%a"
            set found=1
            echo [成功] 通过文件系统搜索找到: %%a
        )
    )
)

:: 方法3: 检查注册表
if "!found!"=="0" (
    echo [失败] 文件搜索未找到，正在检查注册表项目文件...
    for /f "skip=2 tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\WinRAR" /v "exe64" 2^>nul') do set "WinRARPath=%%b" && set found=1
    if "!found!"=="0" (
        for /f "skip=2 tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\WOW6432Node\WinRAR" /v "exe32" 2^>nul') do set "WinRARPath=%%b" && set found=1
    )
    if "!found!"=="1" echo [成功] 通过注册表找到: !WinRARPath!
)

:: 方法4: 检查常见安装路径
if "!found!"=="0" (
    echo [失败 ]注册表未找到，正在检查常见安装路径...
    if exist "%ProgramFiles%\WinRAR\WinRAR.exe" (
        set "WinRARPath=%ProgramFiles%\WinRAR\WinRAR.exe"
        set found=1
        echo [成功] 通过常见路径找到: !WinRARPath!
    ) else if exist "%ProgramFiles(x86)%\WinRAR\WinRAR.exe" (
        set "WinRARPath=%ProgramFiles(x86)%\WinRAR\WinRAR.exe"
        set found=1
        echo [成功] 通过常见路径找到: !WinRARPath!
    )
)

if "!found!"=="0" (
    call :_color %Red% "[失败] 无法找到WinRAR安装路径，请确保已安装WinRAR。"
    goto done
)

:: 提取目录（如果获取的是可执行文件路径，则取目录）
for %%i in ("!WinRARPath!") do set "WinRARDir=%%~dpi"
if "!WinRARDir:~-1!"=="\" set "WinRARDir=!WinRARDir:~0,-1!"

echo:
echo WinRAR安装目录: !WinRARDir!

:: 备份WinRAR注册表
set _time=
for /f %%a in ('%psc% "(Get-Date).ToString('yyyyMMdd-HHmmssfff')"') do set _time=%%a

echo:
echo 创建WinRAR注册表备份于 %SystemRoot%\Temp
reg export "HKLM\SOFTWARE\WinRAR" "%SystemRoot%\Temp\_Backup_WinRAR_HKLM_%_time%.reg" 2>nul
reg export "HKCU\Software\WinRAR" "%SystemRoot%\Temp\_Backup_WinRAR_HKCU_%_time%.reg" 2>nul

:: 创建rarreg.key文件
set "keyFile=!WinRARDir!\rarreg.key"
echo 创建注册文件: !keyFile!

(
echo RAR registration data
echo.
echo Team EAT
echo.
echo Single PC usage license
echo.
echo UID=c97811c0f0ceeb28c500
echo.
echo 6412212250c50047bf9963514c7f193eb62337f99488c06cee841a
echo 6ccc09124aeb25972ad56035c6ab9048e2c5c62f0238f183d28519
echo aa87488bf38f5b634cf28190bdf438ac593b1857cdb55a7fcb0eb0
echo c3e4c2736090b3dfa45384e08e9de05c5860d61b3fad98ab846f2c
echo 62a962e2dbbce87706fecf1abea5e40bc5f7d840f55cfb5a4f5a39
echo f9141fe9b383ce10abb9ed6d61be1f4b52e0777efdbaa0c9608eb9
echo 9f075b0c716d7203d0b5e1e5ced22523726d8ec919c13662850743
) > "!keyFile!"

if exist "!keyFile!" (
    call :_color %Yellow% "WinRAR 激活成功完成！"
    call :_color %Green% "WinRAR 激活成功完成！"
    echo:
    echo 注册文件已创建在: !keyFile!
    echo:
    echo ————————————————————————————————————
    echo 激活信息:
    echo 注册名称: Team EAT
    echo 注册类型: Single PC usage license
    echo UID: c97811c0f0ceeb28c500
    echo ————————————————————————————————————
    echo [疑难解答]  为何激活之后依然具备广告
    echo 在中国大陆境内为代理商版本，不是原版。在代理商版本中，无论是否付费，是否注册，都会被插入广告。也就是说，收费不收费没有任何区别
    echo 当切换为必应（国际版）时，会看到许多WinRAR的“官网”。其中，只有：https://www.rarlab.com/为真正官方正版，其他均为代理商版本。在所有代理商中，中国大陆那个（网址：http://www.winrar.com.cn/）最流氓。
    echo 进入真正官网，点击“Downloads”,即可以下载全世界各种语言的版本。注意：千万不要下载“简体中文版”，这里的简体中文版，和国内代理商流氓版本是完全一样的。大家可以下载“繁体中文版”或“英文版”
    echo 请勿相信其他代理商网站。请勿从“XXX软件管家”和“XXX下载站”中下载。不知道请从本脚本下载完成之后，重新运行该脚本，重新注册WinRAR与文件。
) else (
    call :_color %Red% "创建注册文件失败！"
)

:: 停止Windows搜索服务（如果之前启动的话）
echo 正在停止与回滚Windows搜索服务至原状态
net stop "WSearch" >nul 2>&1
echo 完成

goto done

::========================================================================================================================================

:_freeze_trial

cls
title   冻结 WinRAR 评估期限
if not defined terminal mode 113, 35
if not defined terminal %psc% "&%_buf%" %nul%

echo:
echo 正在尝试冻结 WinRAR 评估期限...
echo:

:: 终止WinRAR进程
echo 正在终止进程...
echo 使用taskkill命令
taskkill /f /im winrar.exe 2>nul

:: 创建注册表项来冻结试用期
echo 创建冻结试用期的注册表项...
echo 正在修改注册表HKEY_CURRENT_USER\Software\WinRAR
echo 设置二进制值"ead"为0000
reg add "HKCU\Software\WinRAR" /v "ead" /t REG_BINARY /d "0000" /f >nul 2>&1
echo 正在修改注册表 - HKEY_LOCAL_MACHINE\SOFTWARE\WinRAR
echo 设置DWORD值"evaluation"为0 
reg add "HKLM\SOFTWARE\WinRAR" /v "evaluation" /t REG_DWORD /d "0" /f >nul 2>&1
echo 正在调整注册表...
echo 完成

call :_color %Green% "WinRAR 评估期限已成功冻结！"
echo:
echo 试用期已被冻结，将不会减少。

goto done

::========================================================================================================================================

:_reset

cls
title   重置 WinRAR 激活状态
if not defined terminal mode 113, 35
if not defined terminal %psc% "&%_buf%" %nul%

echo:
echo 正在重置 WinRAR 激活状态...
echo:

:: 终止WinRAR进程
taskkill /f /im winrar.exe 2>nul

:: 使用Windows索引搜索WinRAR安装路径
set "WinRARPath="
for /f "delims=" %%a in ('%psc% "try { $search = New-Object -ComObject Microsoft.Search.Interop.CSMSearch; $conn = $search.Connect(); $catalog = $search.GetCatalog('SystemIndex'); $query = 'SELECT System.ItemPathDisplay FROM SYSTEMINDEX WHERE System.FileName = ''WinRAR.exe'' AND System.ItemType = ''.exe'''; $result = $catalog.Query($query, 1, 0, '', '', 0); if ($result.Count -gt 0) { $result[0].GetValue('System.ItemPathDisplay') } } catch { '' }" 2^>nul') do (
    if not "%%a"=="" set "WinRARPath=%%a"
)

if defined WinRARPath (
    :: 提取目录
    for %%i in ("%WinRARPath%") do set "WinRARDir=%%~dpi"
    if "%WinRARDir:~-1%"=="\" set "WinRARDir=%WinRARDir:~0,-1%"
    
    :: 删除注册文件
    set "keyFile=%WinRARDir%\rarreg.key"
    if exist "%keyFile%" (
        del "%keyFile%" >nul 2>&1
        echo 已删除注册文件: %keyFile%
    )
)

:: 删除注册表项
echo 删除WinRAR注册表项...

reg delete "HKCU\Software\WinRAR" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\WinRAR" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\WOW6432Node\WinRAR" /f >nul 2>&1

:: 删除冻结相关的注册表项
reg delete "HKCU\Software\WinRAR" /v "ead" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\WinRAR" /v "evaluation" /f >nul 2>&1

call :_color %Green% "WinRAR 激活状态已成功重置！"
echo:
echo 所有激活信息和试用期数据已被清除。

goto done

::========================================================================================================================================

:done

echo %line%
echo:
echo:
if %_unattended%==1 timeout /t 2 & exit /b

if defined terminal (
call :_color %_Yellow% "按 0 返回..."
choice /c 0 /n
) else (
call :_color %_Yellow% "按任意键返回..."
pause %nul1%
)
goto MainMenu

:done2

if %_unattended%==1 timeout /t 2 & exit /b

if defined terminal (
echo 按 0 退出...
choice /c 0 /n
) else (
echo 按任意键退出...
pause %nul1%
)
exit /b

::========================================================================================================================================

:_color

if %_NCS% EQU 1 (
echo %esc%[%~1%~2%esc%[0m
) else (
%psc% write-host -back '%1' -fore '%2' '%3'
)
exit /b

:_color2

if %_NCS% EQU 1 (
echo %esc%[%~1%~2%esc%[%~3%~4%esc%[0m
) else (
%psc% write-host -back '%1' -fore '%2' '%3' -NoNewline; write-host -back '%4' -fore '%5' '%6'
)
exit /b

::========================================================================================================================================
:: Leave empty line below
