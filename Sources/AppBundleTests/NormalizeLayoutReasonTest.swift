@testable import AppBundle
import Common
import Testing

@MainActor
@Suite(.serializedGlobally)
struct NormalizeLayoutReasonTest {
    init() {
        setUpWorkspacesForTests()
        _prevFocusedWorkspaceName = nil
        config.automaticallyUnhideMacosHiddenApps = true // Don't access NSRunningApplication. TestWindow doesn't have one
    }

    @Test func testMinimizedWindowKeepsItsWorkspaceFocused() async throws {
        let window1 = TestWindow.new(id: 1, parent: Workspace.get(byName: "1").rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: Workspace.get(byName: "T").rootTilingContainer)
        // macOS has already handed the focus off from window2 to window1, and AeroSpace followed it
        assertEquals(window1.focusWindow(), true)
        _prevFocusedWorkspaceName = "T"

        window2.isMacosMinimizedForTest = true
        try await normalizeLayoutReason()

        assertTrue(window2.parent is MacosMinimizedWindowsContainer)
        assertEquals(globalFocus.workspace.name, "T")
        assertNil(globalFocus.windowOrNil)
    }

    @Test func testMinimizedWindowKeepsItsWorkspaceFocusedWithAnotherWindow() async throws {
        let window1 = TestWindow.new(id: 1, parent: Workspace.get(byName: "1").rootTilingContainer)
        let workspace = Workspace.get(byName: "T")
        TestWindow.new(id: 3, parent: workspace.rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: workspace.rootTilingContainer)
        // macOS has already handed the focus off from window2 to window1, and AeroSpace followed it
        assertEquals(window1.focusWindow(), true)
        _prevFocusedWorkspaceName = "T"

        window2.isMacosMinimizedForTest = true
        try await normalizeLayoutReason()

        assertTrue(window2.parent is MacosMinimizedWindowsContainer)
        assertEquals(globalFocus.workspace.name, "T")
        assertEquals(globalFocus.windowOrNil?.windowId, 3)
    }

    @Test func testMinimizedWindowOnNotRecentlyFocusedWorkspace() async throws {
        let window1 = TestWindow.new(id: 1, parent: Workspace.get(byName: "1").rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: Workspace.get(byName: "T").rootTilingContainer)
        assertEquals(window1.focusWindow(), true)

        window2.isMacosMinimizedForTest = true
        try await normalizeLayoutReason()

        assertTrue(window2.parent is MacosMinimizedWindowsContainer)
        assertEquals(globalFocus.workspace.name, "1")
        assertEquals(globalFocus.windowOrNil?.windowId, 1)
    }
}
