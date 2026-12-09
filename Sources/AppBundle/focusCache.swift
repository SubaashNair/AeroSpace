import Common

@MainActor private var lastKnownNativeFocusedWindowId: OpaqueWindowId? = nil

/// The data should flow (from nativeFocused to focused) and
///                      (from nativeFocused to lastKnownNativeFocusedWindowId)
/// Alternative names: takeFocusFromMacOs, syncFocusFromMacOs
@MainActor func updateFocusCache(_ nativeFocused: Window?) {
    if nativeFocused?.parent is MacosPopupWindowsContainer {
        return
    }
    if nativeFocused?.windowId != lastKnownNativeFocusedWindowId {
        if let nativeFocused {
            if isFocusHandoffFromMinimizedWindow(to: nativeFocused) {
                globalFocus.windowOrNil?.nativeFocus() // Don't leave the native focus on a window of the other workspace
            } else {
                _ = nativeFocused.focusWindow()
            }
        }
        lastKnownNativeFocusedWindowId = nativeFocused?.windowId
    }
    (nativeFocused as? MacWindow)?.macApp.lastFocusedNativeWindowOpaqueId = nativeFocused?.windowId
}

/// When the focused window gets minimized, macOS hands the focus off to some other window, which might be on another
/// workspace. The user didn't intend to switch the workspace, so the focus shouldn't follow macOS in that case
@MainActor private func isFocusHandoffFromMinimizedWindow(to nativeFocused: Window) -> Bool {
    guard let lastKnownNativeFocusedWindowId,
          Window.get(byId: lastKnownNativeFocusedWindowId)?.parent is MacosMinimizedWindowsContainer
    else { return false }
    return nativeFocused.toLiveFocusOrNil()?.workspace != globalFocus.workspace
}
