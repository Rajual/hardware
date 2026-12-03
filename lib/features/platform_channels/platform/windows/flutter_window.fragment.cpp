// [FEATURE: platform_channels] windows/runner/flutter_window.cpp
#include "../../lib/features/platform_channels/platform/windows/platform_channels_windows.h"
// Dentro de FlutterWindow::OnCreate():
RegisterWindowsPlatformChannels(flutter_controller_->engine());
