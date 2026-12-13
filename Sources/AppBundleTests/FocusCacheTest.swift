@testable import AppBundle
import Common
import Testing

@MainActor
@Suite(.serializedGlobally)
struct FocusCacheTest {
    init() {
        setUpWorkspacesForTests()
        followNativeFocus(nil) // Reset lastKnownNativeFocusedWindowId
    }

    @Test func testFollowNativeFocus() {
        let workspace = Workspace.get(byName: name)
        let window1 = TestWindow.new(id: 1, parent: workspace.rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: workspace.rootTilingContainer)
        assertTrue(window1.focusWindow())
        followNativeFocus(window1)
        assertEquals(globalFocus.windowOrNil?.windowId, 1)

        followNativeFocus(window2)
        assertEquals(globalFocus.windowOrNil?.windowId, 2)
    }

    @Test func testFollowNativeFocusOnceWindowIsBackInWorkspace() {
        let workspace = Workspace.get(byName: name)
        let window1 = TestWindow.new(id: 1, parent: workspace.rootTilingContainer)
        assertTrue(window1.focusWindow())
        followNativeFocus(window1)

        // The window is restored from the Dock and macOS focuses it, but it's still minimized from AeroSpace perspective
        let window2 = TestWindow.new(id: 2, parent: macosMinimizedWindowsContainer)
        followNativeFocus(window2)
        assertEquals(globalFocus.windowOrNil?.windowId, 1)

        // normalizeLayoutReason moves the window back to the workspace
        window2.bind(to: workspace.rootTilingContainer, adaptiveWeight: 1, index: INDEX_BIND_LAST)
        followNativeFocus(window2)
        assertEquals(globalFocus.windowOrNil?.windowId, 2)
    }

    @Test func testFollowNativeFocusOfLastKnownWindowOnceItIsBackInWorkspace() {
        let workspace = Workspace.get(byName: name)
        let window1 = TestWindow.new(id: 1, parent: workspace.rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: workspace.rootTilingContainer)
        assertTrue(window2.focusWindow())
        followNativeFocus(window2)

        // The window is minimized and AeroSpace focuses the remaining window
        window2.bind(to: macosMinimizedWindowsContainer, adaptiveWeight: 1, index: INDEX_BIND_LAST)
        assertTrue(window1.focusWindow())

        // The window is restored from the Dock and macOS focuses it, but it's still minimized from AeroSpace perspective
        followNativeFocus(window2)
        assertEquals(globalFocus.windowOrNil?.windowId, 1)

        // normalizeLayoutReason moves the window back to the workspace
        window2.bind(to: workspace.rootTilingContainer, adaptiveWeight: 1, index: INDEX_BIND_LAST)
        assertEquals(globalFocus.windowOrNil?.windowId, 1)
        followNativeFocus(window2)
        assertEquals(globalFocus.windowOrNil?.windowId, 2)
    }
}
