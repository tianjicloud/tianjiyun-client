#include "flutter_window.h"

#include <optional>

#include <window/window_plugin_runner.h>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {

  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    if ((message == WM_SIZE && wparam == SIZE_MINIMIZED) ||
        (message == WM_SHOWWINDOW && wparam == FALSE)) {
      needs_redraw_on_restore_ = true;
    }
    WindowPluginForwardVisibility(*flutter_controller_, message, wparam,
                                  lparam);
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    // Unchanged view bounds across minimize -> restore skip child WM_SIZE, so
    // force a fresh frame once the window is visible again.
    const bool restored =
        (message == WM_SIZE && wparam != SIZE_MINIMIZED &&
         LOWORD(lparam) > 0 && HIWORD(lparam) > 0) ||
        (message == WM_SHOWWINDOW && wparam == TRUE && !::IsIconic(hwnd)) ||
        (message == WM_ACTIVATE && LOWORD(wparam) != WA_INACTIVE &&
         !::IsIconic(hwnd) && ::IsWindowVisible(hwnd));
    if (needs_redraw_on_restore_ && restored) {
      needs_redraw_on_restore_ = false;
      flutter_controller_->ForceRedraw();
      if (flutter_controller_->view() != nullptr) {
        if (HWND view = flutter_controller_->view()->GetNativeWindow()) {
          ::InvalidateRect(view, nullptr, FALSE);
        }
      }
    }
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
