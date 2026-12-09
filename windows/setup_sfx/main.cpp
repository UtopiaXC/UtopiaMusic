#include <windows.h>
#include <shellapi.h>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <string>
#include <vector>

namespace {

constexpr char kMagic[8] = {'U', 'T', 'O', 'P', '_', 'S', 'F', 'X'};

#pragma pack(push, 1)
struct SfxFooter {
  char magic[8];
  uint64_t payloadOffset;
  uint64_t payloadSize;
};
#pragma pack(pop)

bool FindFooter(std::ifstream& file, uint64_t fileSize, SfxFooter& outFooter) {
  const uint64_t tailSize = fileSize < 65536 ? fileSize : 65536;
  const uint64_t startOffset = fileSize - tailSize;
  std::vector<char> buffer(static_cast<size_t>(tailSize));
  file.seekg(static_cast<std::streamoff>(startOffset), std::ios::beg);
  if (!file.read(buffer.data(), static_cast<std::streamsize>(tailSize))) {
    return false;
  }
  if (tailSize < sizeof(SfxFooter)) return false;
  for (size_t i = buffer.size() - sizeof(SfxFooter) + 1; i-- > 0;) {
    if (std::memcmp(buffer.data() + i, kMagic, sizeof(kMagic)) == 0) {
      std::memcpy(&outFooter, buffer.data() + i, sizeof(SfxFooter));
      if (outFooter.payloadOffset + outFooter.payloadSize <= startOffset + i) {
        return true;
      }
    }
  }
  return false;
}

bool RunProcessSilent(const std::wstring& cmdLine) {
  STARTUPINFOW si{};
  si.cb = sizeof(si);
  PROCESS_INFORMATION pi{};
  std::vector<wchar_t> cmd(cmdLine.begin(), cmdLine.end());
  cmd.push_back(L'\0');

  if (!CreateProcessW(nullptr, cmd.data(), nullptr, nullptr, FALSE,
                      CREATE_NO_WINDOW, nullptr, nullptr, &si, &pi)) {
    return false;
  }
  WaitForSingleObject(pi.hProcess, INFINITE);
  DWORD exitCode = 1;
  GetExitCodeProcess(pi.hProcess, &exitCode);
  CloseHandle(pi.hProcess);
  CloseHandle(pi.hThread);
  return exitCode == 0;
}

void DeleteDirectoryRecursive(const std::wstring& dir) {
  std::wstring doubleNull = dir + L'\0';
  SHFILEOPSTRUCTW op{};
  op.wFunc = FO_DELETE;
  op.pFrom = doubleNull.c_str();
  op.fFlags = FOF_NOCONFIRMATION | FOF_NOERRORUI | FOF_SILENT;
  SHFileOperationW(&op);
}

}  // namespace

int APIENTRY wWinMain(HINSTANCE, HINSTANCE, LPWSTR, int) {
  wchar_t selfPathBuf[MAX_PATH];
  DWORD pathLen = GetModuleFileNameW(nullptr, selfPathBuf, MAX_PATH);
  if (pathLen == 0 || pathLen >= MAX_PATH) {
    MessageBoxW(nullptr, L"Unable to locate installer executable.",
                L"Utopia Music Setup", MB_OK | MB_ICONERROR);
    return 1;
  }

  std::ifstream selfFile(selfPathBuf, std::ios::binary | std::ios::ate);
  if (!selfFile) {
    MessageBoxW(nullptr, L"Failed to open installer package.",
                L"Utopia Music Setup", MB_OK | MB_ICONERROR);
    return 1;
  }

  const uint64_t fileSize = static_cast<uint64_t>(selfFile.tellg());
  SfxFooter footer{};
  if (!FindFooter(selfFile, fileSize, footer)) {
    MessageBoxW(nullptr, L"Installer payload footer is missing or corrupted.",
                L"Utopia Music Setup", MB_OK | MB_ICONERROR);
    return 1;
  }

  wchar_t tempRoot[MAX_PATH];
  GetTempPathW(MAX_PATH, tempRoot);
  std::wstring workDir = std::wstring(tempRoot) + L"UtopiaMusicSetup_" +
                         std::to_wstring(GetCurrentProcessId());
  std::wstring appDir = workDir + L"\\app";
  CreateDirectoryW(workDir.c_str(), nullptr);
  CreateDirectoryW(appDir.c_str(), nullptr);

  std::wstring zipPath = workDir + L"\\payload.zip";
  {
    std::ofstream zipOut(zipPath, std::ios::binary);
    if (!zipOut) {
      DeleteDirectoryRecursive(workDir);
      MessageBoxW(nullptr, L"Failed to create temporary installer workspace.",
                  L"Utopia Music Setup", MB_OK | MB_ICONERROR);
      return 1;
    }

    selfFile.seekg(static_cast<std::streamoff>(footer.payloadOffset), std::ios::beg);
    std::vector<char> chunk(1024 * 1024);
    uint64_t remaining = footer.payloadSize;
    while (remaining > 0) {
      const size_t toRead = static_cast<size_t>(
          remaining < chunk.size() ? remaining : chunk.size());
      if (!selfFile.read(chunk.data(), static_cast<std::streamsize>(toRead))) {
        zipOut.close();
        DeleteDirectoryRecursive(workDir);
        MessageBoxW(nullptr, L"Failed to extract installer payload.",
                    L"Utopia Music Setup", MB_OK | MB_ICONERROR);
        return 1;
      }
      zipOut.write(chunk.data(), static_cast<std::streamsize>(toRead));
      remaining -= toRead;
    }
  }

  std::wstring tarCmd = L"tar.exe -xf \"" + zipPath + L"\" -C \"" + appDir + L"\"";
  if (!RunProcessSilent(tarCmd)) {
    DeleteDirectoryRecursive(workDir);
    MessageBoxW(nullptr, L"Failed to unpack installer archive.",
                L"Utopia Music Setup", MB_OK | MB_ICONERROR);
    return 1;
  }
  DeleteFileW(zipPath.c_str());

  std::wstring setupExe = appDir + L"\\utopia_music.exe";
  std::wstring setupCmd = L"\"" + setupExe + L"\" --setup --payload=\"" + appDir + L"\"";

  STARTUPINFOW si{};
  si.cb = sizeof(si);
  PROCESS_INFORMATION pi{};
  std::vector<wchar_t> cmdVec(setupCmd.begin(), setupCmd.end());
  cmdVec.push_back(L'\0');

  if (!CreateProcessW(nullptr, cmdVec.data(), nullptr, nullptr, FALSE, 0,
                      nullptr, appDir.c_str(), &si, &pi)) {
    DeleteDirectoryRecursive(workDir);
    MessageBoxW(nullptr, L"Failed to launch Utopia Music Setup Wizard.",
                L"Utopia Music Setup", MB_OK | MB_ICONERROR);
    return 1;
  }

  WaitForSingleObject(pi.hProcess, INFINITE);
  DWORD exitCode = 0;
  GetExitCodeProcess(pi.hProcess, &exitCode);
  CloseHandle(pi.hProcess);
  CloseHandle(pi.hThread);

  DeleteDirectoryRecursive(workDir);
  return static_cast<int>(exitCode);
}
