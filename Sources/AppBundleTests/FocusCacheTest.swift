@testable import AppBundle
import Common
import Testing

@MainActor
@Suite(.serializedGlobally)
struct FocusCacheTest {
    init() {
        setUpWorkspacesForTests()
        updateFocusCache(nil) // Reset lastKnownNativeFocusedWindowId
    }

    @Test func testMinimizedWindowHandsFocusOffToAnotherWorkspace() {
        let window1 = TestWindow.new(id: 1, parent: Workspace.get(byName: "1").rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: Workspace.get(byName: "T").rootTilingContainer)
        assertEquals(window2.focusWindow(), true)
        updateFocusCache(window2)

        window2.bind(to: macosMinimizedWindowsContainer, adaptiveWeight: 1, index: INDEX_BIND_LAST) // macos-native-minimize
        updateFocusCache(window1) // macOS hands the focus off to window1

        assertEquals(globalFocus.workspace.name, "T")
        assertNil(globalFocus.windowOrNil)
    }

    @Test func testMinimizedWindowHandsFocusOffToAnotherWorkspaceWithAnotherWindow() {
        let window1 = TestWindow.new(id: 1, parent: Workspace.get(byName: "1").rootTilingContainer)
        let workspace = Workspace.get(byName: "T")
        let window3 = TestWindow.new(id: 3, parent: workspace.rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: workspace.rootTilingContainer)
        assertEquals(window2.focusWindow(), true)
        updateFocusCache(window2)

        window2.bind(to: macosMinimizedWindowsContainer, adaptiveWeight: 1, index: INDEX_BIND_LAST) // macos-native-minimize
        updateFocusCache(window1) // macOS hands the focus off to window1

        assertEquals(globalFocus.workspace.name, "T")
        assertEquals(globalFocus.windowOrNil?.windowId, 3)
        assertEquals(TestApp.shared.focusedWindow?.windowId, window3.windowId)
    }

    @Test func testNativeFocusChangeToAnotherWorkspace() {
        let window1 = TestWindow.new(id: 1, parent: Workspace.get(byName: "1").rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: Workspace.get(byName: "T").rootTilingContainer)
        assertEquals(window2.focusWindow(), true)
        updateFocusCache(window2)

        updateFocusCache(window1)

        assertEquals(globalFocus.workspace.name, "1")
        assertEquals(globalFocus.windowOrNil?.windowId, 1)
    }

    @Test func testMinimizedWindowHandsFocusOffToTheSameWorkspace() {
        let workspace = Workspace.get(byName: "T")
        let window1 = TestWindow.new(id: 1, parent: workspace.rootTilingContainer)
        TestWindow.new(id: 3, parent: workspace.rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: workspace.rootTilingContainer)
        assertEquals(window2.focusWindow(), true)
        updateFocusCache(window2)

        window2.bind(to: macosMinimizedWindowsContainer, adaptiveWeight: 1, index: INDEX_BIND_LAST) // macos-native-minimize
        updateFocusCache(window1) // macOS hands the focus off to window1

        assertEquals(globalFocus.workspace.name, "T")
        assertEquals(globalFocus.windowOrNil?.windowId, 1)
    }
}
