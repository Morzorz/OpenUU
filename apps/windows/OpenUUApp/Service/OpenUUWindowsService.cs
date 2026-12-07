using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.AccessControl;
using System.Security.Principal;
using System.Text;
using System.Threading;

namespace OpenUU.Service;

using OpenUU.Shared;

/// <summary>
/// Session 0 Windows Service supervisor (<c>OpenUU.exe --service</c>, running as <c>NT AUTHORITY\SYSTEM</c>).
/// Monitors the active console/interactive session via <c>WTSGetActiveConsoleSessionId</c> and
/// <c>SERVICE_CONTROL_SESSIONCHANGE</c>, launching <c>OpenUU.exe --service-host</c> inside that session
/// with a duplicated <c>SYSTEM</c> primary token on <c>winsta0\default</c> so DXGI/GDI capture and
/// <c>SendInput</c> work seamlessly across <c>Default</c> and <c>Winlogon</c> (Lock Screen / UAC).
/// Also executes <c>SendSAS(FALSE)</c> in Session 0 when requested by the Session-1 host worker.
/// </summary>
public static class OpenUUWindowsService
{
    private const uint SERVICE_WIN32_OWN_PROCESS = 0x00000010;
    private const uint SERVICE_CONTROL_STOP = 0x00000001;
    private const uint SERVICE_CONTROL_INTERROGATE = 0x00000004;
    private const uint SERVICE_CONTROL_SHUTDOWN = 0x00000005;
    private const uint SERVICE_CONTROL_SESSIONCHANGE = 0x0000000E;

    private const uint SERVICE_ACCEPT_STOP = 0x00000001;
    private const uint SERVICE_ACCEPT_SHUTDOWN = 0x00000004;
    private const uint SERVICE_ACCEPT_SESSIONCHANGE = 0x00000080;

    private const uint NO_ERROR = 0;
    private const uint ERROR_CALL_NOT_IMPLEMENTED = 120;

    private const uint TOKEN_ALL_ACCESS = 0xF01FF;
    private const uint MAXIMUM_ALLOWED = 0x02000000;
    private const int SecurityIdentification = 1;
    private const int TokenPrimary = 1;
    private const int TokenSessionId = 12;
    private const uint SE_PRIVILEGE_ENABLED = 0x00000002;

    private const uint NORMAL_PRIORITY_CLASS = 0x00000020;
    private const uint CREATE_NO_WINDOW = 0x08000000;
    private const uint CREATE_UNICODE_ENVIRONMENT = 0x00000400;
    private const int STARTF_USESHOWWINDOW = 0x00000001;
    private const short SW_HIDE = 0;

    private const uint WAIT_OBJECT_0 = 0x00000000;
    private const uint INVALID_SESSION_ID = 0xFFFFFFFF;

    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    private delegate void ServiceMainCallback(uint dwArgc, IntPtr lpszArgv);

    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    private delegate uint HandlerExCallback(uint dwControl, uint dwEventType, IntPtr lpEventData, IntPtr lpContext);

    [StructLayout(LayoutKind.Sequential)]
    private struct SERVICE_TABLE_ENTRYW
    {
        public IntPtr lpServiceName;
        public ServiceMainCallback? lpServiceProc;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct STARTUPINFOW
    {
        public int cb;
        public string? lpReserved;
        public string? lpDesktop;
        public string? lpTitle;
        public int dwX;
        public int dwY;
        public int dwXSize;
        public int dwYSize;
        public int dwXCountChars;
        public int dwYCountChars;
        public int dwFillAttribute;
        public int dwFlags;
        public short wShowWindow;
        public short cbReserved2;
        public IntPtr lpReserved2;
        public IntPtr hStdInput;
        public IntPtr hStdOutput;
        public IntPtr hStdError;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct PROCESS_INFORMATION
    {
        public IntPtr hProcess;
        public IntPtr hThread;
        public uint dwProcessId;
        public uint dwThreadId;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct LUID
    {
        public uint LowPart;
        public int HighPart;
    }

    [StructLayout(LayoutKind.Sequential, Pack = 4)]
    private struct TOKEN_PRIVILEGES
    {
        public uint PrivilegeCount;
        public LUID Luid;
        public uint Attributes;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct WTS_SESSION_INFOW
    {
        public uint SessionId;
        public IntPtr pWinStationName;
        public int State; // 0 = WTSActive
    }

    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool StartServiceCtrlDispatcherW([In] SERVICE_TABLE_ENTRYW[] lpServiceStartTable);

    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern IntPtr RegisterServiceCtrlHandlerExW(string lpServiceName, HandlerExCallback lpHandlerProc, IntPtr lpContext);

    [DllImport("advapi32.dll", SetLastError = true)]
    private static extern bool SetServiceStatus(IntPtr hServiceStatus, ref WindowsServiceManager.SERVICE_STATUS lpServiceStatus);

    [DllImport("kernel32.dll")]
    private static extern IntPtr GetCurrentProcess();

    [DllImport("kernel32.dll")]
    private static extern uint WTSGetActiveConsoleSessionId();

    [DllImport("wtsapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool WTSEnumerateSessionsW(
        IntPtr hServer,
        uint reserved,
        uint version,
        out IntPtr ppSessionInfo,
        out uint pCount
    );

    [DllImport("wtsapi32.dll")]
    private static extern void WTSFreeMemory(IntPtr pMemory);

    [DllImport("advapi32.dll", SetLastError = true)]
    private static extern bool OpenProcessToken(IntPtr ProcessHandle, uint DesiredAccess, out IntPtr TokenHandle);

    [DllImport("advapi32.dll", SetLastError = true)]
    private static extern bool DuplicateTokenEx(
        IntPtr hExistingToken,
        uint dwDesiredAccess,
        IntPtr lpTokenAttributes,
        int ImpersonationLevel,
        int TokenType,
        out IntPtr phNewToken
    );

    [DllImport("advapi32.dll", SetLastError = true)]
    private static extern bool SetTokenInformation(
        IntPtr TokenHandle,
        int TokenInformationClass,
        ref uint TokenInformation,
        uint TokenInformationLength
    );

    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool LookupPrivilegeValueW(string? lpSystemName, string lpName, out LUID lpLuid);

    [DllImport("advapi32.dll", SetLastError = true)]
    private static extern bool AdjustTokenPrivileges(
        IntPtr TokenHandle,
        [MarshalAs(UnmanagedType.Bool)] bool DisableAllPrivileges,
        ref TOKEN_PRIVILEGES NewState,
        uint BufferLength,
        IntPtr PreviousState,
        IntPtr ReturnLength
    );

    [DllImport("userenv.dll", SetLastError = true)]
    private static extern bool CreateEnvironmentBlock(
        out IntPtr lpEnvironment,
        IntPtr hToken,
        [MarshalAs(UnmanagedType.Bool)] bool bInherit
    );

    [DllImport("userenv.dll", SetLastError = true)]
    private static extern bool DestroyEnvironmentBlock(IntPtr lpEnvironment);

    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool CreateProcessAsUserW(
        IntPtr hToken,
        string? lpApplicationName,
        StringBuilder lpCommandLine,
        IntPtr lpProcessAttributes,
        IntPtr lpThreadAttributes,
        [MarshalAs(UnmanagedType.Bool)] bool bInheritHandles,
        uint dwCreationFlags,
        IntPtr lpEnvironment,
        string? lpCurrentDirectory,
        ref STARTUPINFOW lpStartupInfo,
        out PROCESS_INFORMATION lpProcessInformation
    );

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern uint WaitForSingleObject(IntPtr hHandle, uint dwMilliseconds);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool TerminateProcess(IntPtr hProcess, uint uExitCode);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool CloseHandle(IntPtr hObject);

    // Pin delegates for the lifetime of the service so GC never collects native callbacks.
    private static readonly ServiceMainCallback ServiceMainDelegate = ServiceMain;
    private static readonly HandlerExCallback ServiceControlHandlerDelegate = ServiceControlHandler;

    private static IntPtr _statusHandle;
    private static WindowsServiceManager.SERVICE_STATUS _serviceStatus;
    private static ManualResetEventSlim? _stopSignal;
    private static AutoResetEvent? _sessionWakeSignal;
    private static EventWaitHandle? _sasTriggerEvent;
    private static readonly object ChildLock = new();
    private static IntPtr _childProcessHandle = IntPtr.Zero;
    private static uint _childProcessId;
    private static uint _childSessionId = INVALID_SESSION_ID;

    public static int RunServiceDispatcher()
    {
        OpenUUServiceConstants.EnsureProgramDataDirectories();
        OpenUUServiceConstants.AppendSupervisorLog("Starting OpenUUService SCM dispatcher (Session 0)...");

        IntPtr namePtr = Marshal.StringToHGlobalUni(OpenUUServiceConstants.ServiceName);
        try
        {
            var table = new[]
            {
                new SERVICE_TABLE_ENTRYW { lpServiceName = namePtr, lpServiceProc = ServiceMainDelegate },
                new SERVICE_TABLE_ENTRYW { lpServiceName = IntPtr.Zero, lpServiceProc = null }
            };
            if (!StartServiceCtrlDispatcherW(table))
            {
                int err = Marshal.GetLastWin32Error();
                OpenUUServiceConstants.AppendSupervisorLog($"StartServiceCtrlDispatcherW failed (Win32={err}).");
                return err != 0 ? err : 1;
            }
            return 0;
        }
        finally
        {
            Marshal.FreeHGlobal(namePtr);
        }
    }

    private static void ServiceMain(uint dwArgc, IntPtr lpszArgv)
    {
        _statusHandle = RegisterServiceCtrlHandlerExW(
            OpenUUServiceConstants.ServiceName,
            ServiceControlHandlerDelegate,
            IntPtr.Zero
        );
        if (_statusHandle == IntPtr.Zero)
        {
            OpenUUServiceConstants.AppendSupervisorLog($"RegisterServiceCtrlHandlerExW failed (Win32={Marshal.GetLastWin32Error()}).");
            return;
        }

        _serviceStatus = new WindowsServiceManager.SERVICE_STATUS
        {
            dwServiceType = SERVICE_WIN32_OWN_PROCESS,
            dwCurrentState = WindowsServiceManager.SERVICE_START_PENDING,
            dwControlsAccepted = 0,
            dwWin32ExitCode = 0,
            dwServiceSpecificExitCode = 0,
            dwCheckPoint = 1,
            dwWaitHint = 4000
        };
        SetServiceStatus(_statusHandle, ref _serviceStatus);

        _stopSignal = new ManualResetEventSlim(false);
        _sessionWakeSignal = new AutoResetEvent(false);

        WindowsServiceManager.EnsureSoftwareSasPolicyEnabled();
        TryEnablePrivilege("SeTcbPrivilege");
        TryEnablePrivilege("SeAssignPrimaryTokenPrivilege");
        TryEnablePrivilege("SeIncreaseQuotaPrivilege");

        Thread? sasThread = StartSasListenerThread();

        ReportState(WindowsServiceManager.SERVICE_RUNNING, SERVICE_ACCEPT_STOP | SERVICE_ACCEPT_SHUTDOWN | SERVICE_ACCEPT_SESSIONCHANGE);
        OpenUUServiceConstants.AppendSupervisorLog("OpenUUService entered RUNNING state.");

        try
        {
            SuperviseActiveSessionLoop();
        }
        catch (Exception ex)
        {
            OpenUUServiceConstants.AppendSupervisorLog($"Supervisor loop exception: {ex}");
        }
        finally
        {
            ReportState(WindowsServiceManager.SERVICE_STOP_PENDING, 0, waitHint: 4000);
            StopCurrentChildHost();

            try { _sasTriggerEvent?.Set(); } catch { }
            try { sasThread?.Join(1000); } catch { }
            try { _sasTriggerEvent?.Dispose(); } catch { }
            _sasTriggerEvent = null;

            try { _sessionWakeSignal?.Dispose(); } catch { }
            try { _stopSignal?.Dispose(); } catch { }
            _sessionWakeSignal = null;
            _stopSignal = null;

            OpenUUServiceConstants.AppendSupervisorLog("OpenUUService stopped cleanly.");
            ReportState(WindowsServiceManager.SERVICE_STOPPED, 0);
        }
    }

    private static uint ServiceControlHandler(uint dwControl, uint dwEventType, IntPtr lpEventData, IntPtr lpContext)
    {
        switch (dwControl)
        {
            case SERVICE_CONTROL_STOP:
            case SERVICE_CONTROL_SHUTDOWN:
                OpenUUServiceConstants.AppendSupervisorLog($"Received SCM control={dwControl}; shutting down.");
                ReportState(WindowsServiceManager.SERVICE_STOP_PENDING, 0, waitHint: 5000);
                _stopSignal?.Set();
                _sessionWakeSignal?.Set();
                return NO_ERROR;

            case SERVICE_CONTROL_SESSIONCHANGE:
                OpenUUServiceConstants.AppendSupervisorLog($"Received WTS session change event={dwEventType}.");
                _sessionWakeSignal?.Set();
                return NO_ERROR;

            case SERVICE_CONTROL_INTERROGATE:
                SetServiceStatus(_statusHandle, ref _serviceStatus);
                return NO_ERROR;

            default:
                return ERROR_CALL_NOT_IMPLEMENTED;
        }
    }

    private static void ReportState(uint state, uint accepted, uint waitHint = 0)
    {
        _serviceStatus.dwCurrentState = state;
        _serviceStatus.dwControlsAccepted = accepted;
        _serviceStatus.dwWaitHint = waitHint;
        _serviceStatus.dwCheckPoint = (state == WindowsServiceManager.SERVICE_RUNNING || state == WindowsServiceManager.SERVICE_STOPPED)
            ? 0u
            : _serviceStatus.dwCheckPoint + 1u;
        SetServiceStatus(_statusHandle, ref _serviceStatus);
    }

    private static Thread? StartSasListenerThread()
    {
        _sasTriggerEvent = CreateSystemAdminAutoResetEvent(OpenUUServiceConstants.TriggerSasEventName);
        if (_sasTriggerEvent == null) return null;

        var thread = new Thread(() =>
        {
            var ev = _sasTriggerEvent;
            var stop = _stopSignal;
            if (ev == null || stop == null) return;
            var handles = new WaitHandle[] { ev, stop.WaitHandle };
            while (!stop.IsSet)
            {
                int idx = WaitHandle.WaitAny(handles);
                if (idx == 0 && !stop.IsSet)
                {
                    bool ok = Win32Interop.TrySendSoftwareSas();
                    OpenUUServiceConstants.AppendSupervisorLog($"Session 0 SendSAS(FALSE) invoked (ok={ok}).");
                }
                else
                {
                    break;
                }
            }
        })
        {
            IsBackground = true,
            Name = "OpenUU-Session0-SAS"
        };
        thread.Start();
        return thread;
    }

    private static void SuperviseActiveSessionLoop()
    {
        int consecutiveSpawnFailures = 0;
        var waitHandles = new WaitHandle[] { _stopSignal!.WaitHandle, _sessionWakeSignal! };

        while (!_stopSignal.IsSet)
        {
            uint targetSession = ResolveActiveInteractiveSessionId();
            bool childAlive = IsCurrentChildAlive();

            if (targetSession == INVALID_SESSION_ID || targetSession == 0)
            {
                if (childAlive)
                {
                    OpenUUServiceConstants.AppendSupervisorLog("No interactive session active; stopping session host.");
                    StopCurrentChildHost();
                }
                WaitHandle.WaitAny(waitHandles, 1500);
                continue;
            }

            bool needRespawn = !childAlive || _childSessionId != targetSession;
            if (needRespawn)
            {
                if (childAlive)
                {
                    OpenUUServiceConstants.AppendSupervisorLog($"Active session changed ({_childSessionId} -> {targetSession}); restarting session host.");
                    StopCurrentChildHost();
                }

                if (LaunchHostWorkerInSession(targetSession))
                {
                    consecutiveSpawnFailures = 0;
                }
                else
                {
                    consecutiveSpawnFailures = Math.Min(6, consecutiveSpawnFailures + 1);
                    int backoffMs = Math.Min(5000, 1000 * consecutiveSpawnFailures);
                    WaitHandle.WaitAny(waitHandles, backoffMs);
                    continue;
                }
            }

            WaitHandle.WaitAny(waitHandles, 2000);
        }
    }

    private static uint ResolveActiveInteractiveSessionId()
    {
        uint consoleId = WTSGetActiveConsoleSessionId();
        if (consoleId != INVALID_SESSION_ID && consoleId != 0)
            return consoleId;

        // Headless/RDP fallback: pick the first WTSActive non-zero session if console is detached.
        if (WTSEnumerateSessionsW(IntPtr.Zero, 0, 1, out IntPtr pInfo, out uint count) && pInfo != IntPtr.Zero)
        {
            try
            {
                int structSize = Marshal.SizeOf<WTS_SESSION_INFOW>();
                for (uint i = 0; i < count; i++)
                {
                    var info = Marshal.PtrToStructure<WTS_SESSION_INFOW>(IntPtr.Add(pInfo, (int)(i * structSize)));
                    if (info.SessionId != 0 && info.State == 0 /* WTSActive */)
                        return info.SessionId;
                }
            }
            finally
            {
                WTSFreeMemory(pInfo);
            }
        }
        return consoleId;
    }

    private static bool IsCurrentChildAlive()
    {
        lock (ChildLock)
        {
            if (_childProcessHandle == IntPtr.Zero)
                return false;
            uint wait = WaitForSingleObject(_childProcessHandle, 0);
            if (wait == WAIT_OBJECT_0)
            {
                OpenUUServiceConstants.AppendSupervisorLog($"Session host pid={_childProcessId} (session={_childSessionId}) exited.");
                CloseHandle(_childProcessHandle);
                _childProcessHandle = IntPtr.Zero;
                _childProcessId = 0;
                _childSessionId = INVALID_SESSION_ID;
                return false;
            }
            return true;
        }
    }

    private static void StopCurrentChildHost()
    {
        IntPtr handleToWait;
        uint pidToStop;
        lock (ChildLock)
        {
            handleToWait = _childProcessHandle;
            pidToStop = _childProcessId;
        }

        if (handleToWait == IntPtr.Zero)
            return;

        try
        {
            using var stopEv = EventWaitHandle.OpenExisting(OpenUUServiceConstants.HostStopEventName);
            stopEv.Set();
        }
        catch
        {
        }

        if (WaitForSingleObject(handleToWait, 3000) != WAIT_OBJECT_0)
        {
            OpenUUServiceConstants.AppendSupervisorLog($"Session host pid={pidToStop} did not exit in 3s; terminating.");
            TerminateProcess(handleToWait, 0);
            WaitForSingleObject(handleToWait, 1500);
        }

        lock (ChildLock)
        {
            if (_childProcessHandle == handleToWait && _childProcessHandle != IntPtr.Zero)
            {
                CloseHandle(_childProcessHandle);
                _childProcessHandle = IntPtr.Zero;
                _childProcessId = 0;
                _childSessionId = INVALID_SESSION_ID;
            }
        }
    }

    private static bool LaunchHostWorkerInSession(uint sessionId)
    {
        string exePath = Environment.ProcessPath ?? Path.Combine(AppContext.BaseDirectory, "OpenUU.exe");
        string workDir = Path.GetDirectoryName(exePath) ?? AppContext.BaseDirectory;
        string cfgDir = OpenUUServiceConstants.ProgramDataConfigDir;
        string logDir = OpenUUServiceConstants.ProgramDataLogDir;

        if (!OpenProcessToken(GetCurrentProcess(), TOKEN_ALL_ACCESS, out IntPtr hSelfToken))
        {
            OpenUUServiceConstants.AppendSupervisorLog($"OpenProcessToken failed (Win32={Marshal.GetLastWin32Error()}).");
            return false;
        }

        IntPtr hDupToken = IntPtr.Zero;
        IntPtr lpEnv = IntPtr.Zero;
        try
        {
            if (!DuplicateTokenEx(
                    hSelfToken,
                    MAXIMUM_ALLOWED,
                    IntPtr.Zero,
                    SecurityIdentification,
                    TokenPrimary,
                    out hDupToken))
            {
                OpenUUServiceConstants.AppendSupervisorLog($"DuplicateTokenEx failed (Win32={Marshal.GetLastWin32Error()}).");
                return false;
            }

            uint targetSid = sessionId;
            if (!SetTokenInformation(hDupToken, TokenSessionId, ref targetSid, sizeof(uint)))
            {
                OpenUUServiceConstants.AppendSupervisorLog($"SetTokenInformation(TokenSessionId={sessionId}) failed (Win32={Marshal.GetLastWin32Error()}).");
                return false;
            }

            uint creationFlags = NORMAL_PRIORITY_CLASS | CREATE_NO_WINDOW;
            if (CreateEnvironmentBlock(out lpEnv, hDupToken, false) && lpEnv != IntPtr.Zero)
            {
                creationFlags |= CREATE_UNICODE_ENVIRONMENT;
            }

            var si = new STARTUPINFOW
            {
                cb = Marshal.SizeOf<STARTUPINFOW>(),
                lpDesktop = @"winsta0\default",
                dwFlags = STARTF_USESHOWWINDOW,
                wShowWindow = SW_HIDE
            };

            // Pass a writable StringBuilder to CreateProcessAsUserW as required by Win32.
            var cmdLine = new StringBuilder(
                $"\"{exePath}\" --service-host --session {sessionId} --config-dir \"{cfgDir}\" --log-dir \"{logDir}\"");

            if (!CreateProcessAsUserW(
                    hDupToken,
                    exePath,
                    cmdLine,
                    IntPtr.Zero,
                    IntPtr.Zero,
                    false,
                    creationFlags,
                    lpEnv,
                    workDir,
                    ref si,
                    out var pi))
            {
                OpenUUServiceConstants.AppendSupervisorLog(
                    $"CreateProcessAsUserW(session={sessionId}) failed (Win32={Marshal.GetLastWin32Error()}).");
                return false;
            }

            if (pi.hThread != IntPtr.Zero)
                CloseHandle(pi.hThread);

            lock (ChildLock)
            {
                _childProcessHandle = pi.hProcess;
                _childProcessId = pi.dwProcessId;
                _childSessionId = sessionId;
            }

            OpenUUServiceConstants.AppendSupervisorLog(
                $"Launched SYSTEM session host pid={pi.dwProcessId} into session={sessionId}.");
            return true;
        }
        finally
        {
            if (lpEnv != IntPtr.Zero) DestroyEnvironmentBlock(lpEnv);
            if (hDupToken != IntPtr.Zero) CloseHandle(hDupToken);
            CloseHandle(hSelfToken);
        }
    }

    private static void TryEnablePrivilege(string privilegeName)
    {
        try
        {
            if (!OpenProcessToken(GetCurrentProcess(), TOKEN_ALL_ACCESS, out IntPtr hToken))
                return;
            try
            {
                if (!LookupPrivilegeValueW(null, privilegeName, out var luid))
                    return;
                var tp = new TOKEN_PRIVILEGES
                {
                    PrivilegeCount = 1,
                    Luid = luid,
                    Attributes = SE_PRIVILEGE_ENABLED
                };
                AdjustTokenPrivileges(hToken, false, ref tp, 0, IntPtr.Zero, IntPtr.Zero);
            }
            finally
            {
                CloseHandle(hToken);
            }
        }
        catch
        {
        }
    }

    internal static EventWaitHandle? CreateSystemAdminAutoResetEvent(string name)
    {
        try
        {
            var sec = new EventWaitHandleSecurity();
            sec.AddAccessRule(new EventWaitHandleAccessRule(
                new SecurityIdentifier(WellKnownSidType.LocalSystemSid, null),
                EventWaitHandleRights.FullControl,
                AccessControlType.Allow
            ));
            sec.AddAccessRule(new EventWaitHandleAccessRule(
                new SecurityIdentifier(WellKnownSidType.BuiltinAdministratorsSid, null),
                EventWaitHandleRights.Modify | EventWaitHandleRights.Synchronize,
                AccessControlType.Allow
            ));
            return EventWaitHandleAcl.Create(false, EventResetMode.AutoReset, name, out _, sec);
        }
        catch
        {
            try { return new EventWaitHandle(false, EventResetMode.AutoReset, name); }
            catch { return null; }
        }
    }
}
