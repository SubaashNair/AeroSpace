import Common

@MainActor private var lastKnownNativeFocusedWindowId: OpaqueWindowId? = nil

/// The data should flow (from nativeFocused to focused) and
///                      (from nativeFocused to lastKnownNativeFocusedWindowId)
/// Alternative names: takeFocusFromMacOs, syncFocusFromMacOs
@MainActor func updateFocusCache(_ nativeFocused: Window?) {
    if nativeFocused?.parent is MacosPopupWindowsContainer {
        return
    }
    followNativeFocus(nativeFocused)
    nativeFocused?.macAppUnsafe.lastFocusedNativeWindowOpaqueId = nativeFocused?.windowId
}

/// Move AeroSpace focus to the window that macOS reports as focused, if it changed since the last time.
/// A window that can't be focused yet isn't remembered, so that the next refresh session retries.
/// Separate from updateFocusCache because TestWindow isn't backed by MacApp
@MainActor func followNativeFocus(_ nativeFocused: Window?) {
    let liveFocus = nativeFocused?.toLiveFocusOrNil()
    // The window isn't in any workspace yet. E.g. the window is restored from the Dock, but it's still in
    // macosMinimizedWindowsContainer until normalizeLayoutReason. Forget the last known window even if it's this
    // very window, otherwise the focus won't follow it once it's back in the workspace
    if nativeFocused != nil && liveFocus == nil {
        lastKnownNativeFocusedWindowId = nil
        return
    }
    if nativeFocused?.windowId == lastKnownNativeFocusedWindowId { return }
    if let liveFocus {
        _ = setFocus(to: liveFocus)
    }
    lastKnownNativeFocusedWindowId = nativeFocused?.windowId
}
