@testable import AppBundle
import Common
import Testing

@MainActor
@Suite(.serializedGlobally)
struct ClosedWindowsCacheTest {
    init() { setUpWorkspacesForTests() }

    @Test func testReusedIdOfSingleClosedWindowIsTreatedAsNewWindow() async throws {
        let workspace1 = Workspace.get(byName: "1")
        let workspace2 = Workspace.get(byName: "2")
        TestWindow.new(id: 1, parent: workspace1.rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: workspace2.rootTilingContainer)
        assertEquals(workspace1.focusWorkspace(), true)
        assertEquals(workspace2.focusWorkspace(), true)

        simulateWindowDeath(window2)
        assertEquals(workspace1.focusWorkspace(), true)

        // macOS reuses the id for a new window
        let newWindow = TestWindow.new(id: 2, parent: workspace1.rootTilingContainer)
        assertEquals(try await restoreClosedWindowsCacheIfNeeded(newlyDetectedWindow: newWindow), false)
        assertEquals(newWindow.nodeWorkspace, workspace1)
        assertEquals(mainMonitorInfo.visibleWorkspace, workspace1)
    }

    @Test func testLockScreenRestoresClosedWindows() async throws {
        let workspace1 = Workspace.get(byName: "1")
        let workspace2 = Workspace.get(byName: "2")
        let window1 = TestWindow.new(id: 1, parent: workspace1.rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: workspace2.rootTilingContainer)
        assertEquals(workspace1.focusWorkspace(), true)
        assertEquals(workspace2.focusWorkspace(), true)

        // Lock screen
        simulateWindowDeath(window1)
        simulateWindowDeath(window2)
        assertEquals(workspace1.focusWorkspace(), true)

        // Unlock screen
        let restoredWindow2 = TestWindow.new(id: 2, parent: workspace1.rootTilingContainer)
        assertEquals(try await restoreClosedWindowsCacheIfNeeded(newlyDetectedWindow: restoredWindow2), true)
        assertEquals(restoredWindow2.nodeWorkspace, workspace2)
        assertEquals(mainMonitorInfo.visibleWorkspace, workspace2)
    }

    @Test func testLockScreenAfterIdReuseDoesNotRestoreStaleCache() async throws {
        let workspace1 = Workspace.get(byName: "1")
        let workspace2 = Workspace.get(byName: "2")
        let window1 = TestWindow.new(id: 1, parent: workspace1.rootTilingContainer)
        let window2 = TestWindow.new(id: 2, parent: workspace2.rootTilingContainer)
        assertEquals(workspace1.focusWorkspace(), true)
        assertEquals(workspace2.focusWorkspace(), true)

        simulateWindowDeath(window2)
        assertEquals(workspace1.focusWorkspace(), true)

        // macOS reuses the id for a new window
        let newWindow = TestWindow.new(id: 2, parent: workspace1.rootTilingContainer)
        assertEquals(try await restoreClosedWindowsCacheIfNeeded(newlyDetectedWindow: newWindow), false)

        // Lock screen
        simulateWindowDeath(window1)
        simulateWindowDeath(newWindow)
        assertEquals(workspace2.focusWorkspace(), true)

        // Unlock screen
        let restoredWindow1 = TestWindow.new(id: 1, parent: workspace2.rootTilingContainer)
        let restoredWindow = TestWindow.new(id: 2, parent: workspace2.rootTilingContainer)
        assertEquals(try await restoreClosedWindowsCacheIfNeeded(newlyDetectedWindow: restoredWindow1), true)
        assertEquals(try await restoreClosedWindowsCacheIfNeeded(newlyDetectedWindow: restoredWindow), true)
        assertEquals(restoredWindow1.nodeWorkspace, workspace1)
        assertEquals(restoredWindow.nodeWorkspace, workspace1)
        assertEquals(mainMonitorInfo.visibleWorkspace, workspace1)
    }
}

// Mimics MacWindow.garbageCollect
@MainActor
private func simulateWindowDeath(_ window: Window) {
    cacheClosedWindowIfNeeded(window.windowId)
    window.unbindFromParent()
}
