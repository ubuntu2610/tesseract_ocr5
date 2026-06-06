#include "runner_flutter.h"

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <windows.h>

#include <string>

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int cmd_show) {
  // Attach to console when present (e.g., running via cmd.exe)
  HWND hwnd = ::GetConsoleWindow();
  if (hwnd != nullptr) {
    ::AttachConsole(ATTACH_PARENT_PROCESS);
  }

  // Set up the Tesseract DLL path
  // Ensure tesseract.dll and leptonica.dll are in the same directory as the executable
  // or in a directory listed in your PATH environment variable.

  ::MSG msg;
  ::ZeroMemory(&msg, sizeof(MSG));

  flutter::DartProject project(L"data");
  FlutterEngine engine(project);
  FlutterViewController controller(project);
  engine.Run();
  controller.EngineCreated(engine);

  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  return 0;
}
