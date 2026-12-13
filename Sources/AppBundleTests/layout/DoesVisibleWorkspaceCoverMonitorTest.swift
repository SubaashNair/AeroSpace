@testable import AppBundle
import Common
import Testing

@MainActor
@Suite(.serializedGlobally)
struct DoesVisibleWorkspaceCoverMonitorTest {
    init() { setUpWorkspacesForTests() }

    @Test func testEmptyWorkspace_doesNotCoverMonitor() {
        assertEquals(mainMonitorInfo.doesVisibleWorkspaceCoverMonitor, false)
    }

    @Test func testSingleTilingWindow_coversMonitor() {
        TestWindow.new(id: 1, parent: globalFocus.workspace.rootTilingContainer)
        assertEquals(mainMonitorInfo.doesVisibleWorkspaceCoverMonitor, true)
    }

    @Test func testTwoTilingWindows_dontCoverMonitor() {
        globalFocus.workspace.rootTilingContainer.apply {
            TestWindow.new(id: 1, parent: $0)
            TestWindow.new(id: 2, parent: $0)
        }
        assertEquals(mainMonitorInfo.doesVisibleWorkspaceCoverMonitor, false)
    }

    // Floating windows don't matter: the single tiling window still spans the whole monitor
    @Test func testSingleTilingWindowWithFloatingWindow_coversMonitor() {
        TestWindow.new(id: 1, parent: globalFocus.workspace.rootTilingContainer)
        TestWindow.new(id: 2, parent: globalFocus.workspace.floatingWindowsContainer)
        assertEquals(mainMonitorInfo.doesVisibleWorkspaceCoverMonitor, true)
    }

    // Outer gaps inset the single tiling window, windows of invisible workspaces would show through the gaps
    @Test func testSingleTilingWindowWithOuterGaps_doesNotCoverMonitor() {
        let prevGaps = config.gaps
        defer { config.gaps = prevGaps }
        config.gaps = Gaps(inner: .zero, outer: .init(left: 0, bottom: 8, top: 0, right: 0))
        TestWindow.new(id: 1, parent: globalFocus.workspace.rootTilingContainer)
        assertEquals(mainMonitorInfo.doesVisibleWorkspaceCoverMonitor, false)
    }

    @Test func testWindowAlreadyHiddenInCorner_canBeSkippedOnlyIfMonitorIsCovered() {
        let window = TestWindow.new(id: 1, parent: Workspace.get(byName: "invisible").rootTilingContainer)
        window.isHiddenInCornerForTest = true
        assertEquals(canSkipHidingInCorner(window, isMonitorCovered: true), true)
        assertEquals(canSkipHidingInCorner(window, isMonitorCovered: false), false)
    }

    // E.g. the window was just moved here from another workspace. It must be hidden even if the monitor is covered
    @Test func testWindowNotHiddenInCorner_isNeverSkipped() {
        TestWindow.new(id: 1, parent: globalFocus.workspace.rootTilingContainer)
        let window = TestWindow.new(id: 2, parent: Workspace.get(byName: "invisible").rootTilingContainer)
        let isMonitorCovered = window.nodeWorkspace.orDie().workspaceMonitorInfo.doesVisibleWorkspaceCoverMonitor
        assertEquals(isMonitorCovered, true)
        assertEquals(canSkipHidingInCorner(window, isMonitorCovered: isMonitorCovered), false)
    }
}
