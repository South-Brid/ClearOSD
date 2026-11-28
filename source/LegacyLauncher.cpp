#include <windows.h>
#include <cwchar>

// Existing startup tasks and shortcuts can still point to ClearOSD.exe.
int WINAPI WinMain(HINSTANCE, HINSTANCE, LPSTR, int)
{
    wchar_t executable[32768];
    const DWORD length = GetModuleFileNameW(nullptr, executable, ARRAYSIZE(executable));
    if (!length || length >= ARRAYSIZE(executable))
        return ERROR_BAD_PATHNAME;
    wchar_t *name = std::wcsrchr(executable, L'\\');
    if (!name || wcscpy_s(name + 1, ARRAYSIZE(executable) - (name + 1 - executable), L"ScreenHelm.exe"))
        return ERROR_BAD_PATHNAME;

    STARTUPINFOW startup{};
    startup.cb = sizeof(startup);
    PROCESS_INFORMATION child{};
    if (!CreateProcessW(executable, GetCommandLineW(), nullptr, nullptr, FALSE, 0,
                        nullptr, nullptr, &startup, &child))
        return static_cast<int>(GetLastError());
    CloseHandle(child.hThread);
    CloseHandle(child.hProcess);
    return 0;
}
