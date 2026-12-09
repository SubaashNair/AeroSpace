@testable import AppBundle
import Common
import Testing

@MainActor
@Suite(.serializedGlobally)
struct UnhideFromCornerTest {
    init() { setUpWorkspacesForTests() }

    @Test func testHiddenAppWindowIsRestoredOnceReboundAsFloating() {
        let workspace = Workspace.get(byName: name)
        let window = TestWindow.new(id: 1, parent: workspace.macOsNativeHiddenAppsWindowsContainer)
        window.prevUnhiddenProportionalPositionInsideWorkspaceRect = Point(x: 0.25, y: 0.5)

        window.unhideFromCorner()
        assertEquals(window.setAxFrameTopLeftsForTest, [])
        assertTrue(window.isHiddenInCorner)

        window.bindAsFloatingWindow(to: workspace)
        window.unhideFromCorner()
        let rect = workspace.workspaceMonitorInfo.rect
        assertEquals(window.setAxFrameTopLeftsForTest, [Point(x: rect.topLeftX + rect.width * 0.25, y: rect.topLeftY + rect.height * 0.5)])
        assertFalse(window.isHiddenInCorner)
    }

    @Test func testFloatingWindow() {
        let workspace = Workspace.get(byName: name)
        let window = TestWindow.new(id: 1, parent: workspace.floatingWindowsContainer)
        window.prevUnhiddenProportionalPositionInsideWorkspaceRect = Point(x: 0.25, y: 0.5)

        window.unhideFromCorner()
        let rect = workspace.workspaceMonitorInfo.rect
        assertEquals(window.setAxFrameTopLeftsForTest, [Point(x: rect.topLeftX + rect.width * 0.25, y: rect.topLeftY + rect.height * 0.5)])
        assertFalse(window.isHiddenInCorner)
    }

    @Test func testTilingWindow() {
        let workspace = Workspace.get(byName: name)
        let window = TestWindow.new(id: 1, parent: workspace.rootTilingContainer)
        window.prevUnhiddenProportionalPositionInsideWorkspaceRect = Point(x: 0.25, y: 0.5)

        window.unhideFromCorner()
        assertEquals(window.setAxFrameTopLeftsForTest, []) // Tiling windows are unhidden by layoutRecursive
        assertFalse(window.isHiddenInCorner)
    }
}
