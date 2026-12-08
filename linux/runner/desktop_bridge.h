#ifndef RUNNER_DESKTOP_BRIDGE_H_
#define RUNNER_DESKTOP_BRIDGE_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

typedef struct _DesktopBridge DesktopBridge;

/// Creates and attaches all desktop MethodChannels (window, tray, MPRIS2 media
/// controls, and transparent desktop lyrics overlay) to [view] and [window].
DesktopBridge* desktop_bridge_new(GtkWindow* window, FlView* view);

/// Releases all native resources, DBus registrations, and overlay windows.
void desktop_bridge_free(DesktopBridge* bridge);

#endif  // RUNNER_DESKTOP_BRIDGE_H_
