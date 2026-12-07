import AppKit
import ApplicationServices
import CoreGraphics
import Foundation

/// Computes `2× HiDPI` virtual display mode ladders and window sizes matching a mobile client's live canvas aspect ratio.
struct MobileScreenFit: Equatable, Sendable {
    static let minLongSide = 800
    static let minShortSide = 525
    static let minPhonePortraitWidth = 540
    static let step = 20
    static let tabletScale = 1.24
    static let portraitPixelLimit = CGSize(width: 2160, height: 4600)
    static let landscapePixelLimit = CGSize(width: 6144, height: 3840)

    let isPortrait: Bool
    /// Height / Width ratio of the mobile client's usable video canvas.
    let ratio: Double
    let baseWidth: Int
    let ladderWidths: [Int]

    init(
        canvasWidthPt: CGFloat,
        canvasHeightPt: CGFloat,
        deviceKind: String,
        preferredBaseWidth: Int = 0
    ) {
        let rawW = max(Double(canvasWidthPt), 160.0)
        let rawH = max(Double(canvasHeightPt), 160.0)
        let portrait = rawH >= rawW
        self.isPortrait = portrait

        let clampedRatio: Double
        if portrait {
            clampedRatio = min(max(rawH / rawW, 1.0), 2.10)
        } else {
            clampedRatio = min(max(rawH / rawW, 0.36), 1.0)
        }
        self.ratio = clampedRatio

        let pixelCap = portrait ? Self.portraitPixelLimit : Self.landscapePixelLimit
        let menuAllowance = Double(VirtualDisplayManager.mobileMenuBarAllowance)
        let maxWByPixels = Int(
            min(
                pixelCap.width / 2.0,
                ((pixelCap.height / 2.0) - menuAllowance) / clampedRatio
            ).rounded(.down)
        )

        let minWThreshold: Int
        if portrait {
            let minByLong = Int(ceil(Double(Self.minLongSide) / clampedRatio))
            let floorW = (deviceKind == "tablet") ? Self.minShortSide : Self.minPhonePortraitWidth
            minWThreshold = max(floorW, minByLong)
        } else {
            let minByShort = Int(ceil(Double(Self.minShortSide) / clampedRatio))
            minWThreshold = max(Self.minLongSide, minByShort)
        }

        let naturalWanted: Int
        if deviceKind == "tablet" {
            naturalWanted = max(minWThreshold, Int((rawW / Self.tabletScale).rounded()))
        } else {
            naturalWanted = minWThreshold
        }

        let safeLimit = max(minWThreshold, maxWByPixels)
        let defaultBase = min(max(naturalWanted, minWThreshold), safeLimit)
        let maxSelectable = min(defaultBase * 2, safeLimit)

        let chosenBase: Int
        if preferredBaseWidth > 0 {
            chosenBase = min(max(preferredBaseWidth, defaultBase), maxSelectable)
        } else {
            chosenBase = defaultBase
        }
        self.baseWidth = chosenBase

        let topLadder = min(max(chosenBase * 2, maxSelectable), safeLimit)
        self.ladderWidths = Self.buildLadder(from: chosenBase, through: topLadder)
    }

    /// Excludes any width `w` where `w == 2 * earlier - 1` (macOS marks `2x` mode unusable on `CGError 1001`).
    private static func buildLadder(from start: Int, through end: Int) -> [Int] {
        guard end >= start else { return [start] }
        var raw = Array(stride(from: start, through: end, by: step))
        if raw.last != end {
            raw.append(end)
        }
        let set = Set(raw)
        let filtered = raw.filter { $0.isMultiple(of: 2) || !set.contains(($0 + 1) / 2) }
        return filtered.isEmpty ? [start] : filtered
    }

    func windowSize(forWidth width: Int) -> CGSize {
        CGSize(width: CGFloat(width), height: CGFloat((Double(width) * ratio).rounded()))
    }

    /// Picks the narrowest width step in `ladderWidths` capable of fitting an app that enforced a minimum window size.
    func promotedWidth(forActualWindow actual: CGSize, attemptedTarget target: CGSize, currentWidth: Int) -> Int {
        let tol: CGFloat = 3.0
        guard actual.width > target.width + tol || actual.height > target.height + tol else {
            return currentWidth
        }
        let needed = max(
            CGFloat(currentWidth) * actual.width / max(target.width, 1),
            CGFloat(currentWidth) * actual.height / max(target.height, 1)
        ).rounded(.up)
        return ladderWidths.first(where: { CGFloat($0) >= needed }) ?? ladderWidths.last ?? currentWidth
    }
}

/// Persisted per-app font zoom memory (`⌘+` / `⌘-`) for supported macOS terminals and code editors.
struct MobileZoomBook: Codable, Sendable {
    static let supportedBundleIDs: Set<String> = [
        "com.mitchellh.ghostty",
        "com.apple.Terminal",
        "com.googlecode.iterm2",
        "com.microsoft.VSCode",
        "com.todesktop.230313mzl4w4u92", // Cursor
        "dev.zed.Zed"
    ]
    static let stepRange = -4...8

    var phoneSteps: [String: Int] = [:]
    var tabletSteps: [String: Int] = [:]
    var defaultPhoneSteps: Int = 2
    var defaultTabletSteps: Int = 0

    static func isZoomable(_ bundleID: String) -> Bool {
        supportedBundleIDs.contains(bundleID)
    }

    func targetSteps(for bundleID: String, deviceKind: String) -> Int {
        guard Self.isZoomable(bundleID) else { return 0 }
        let raw: Int
        if deviceKind == "tablet" {
            raw = tabletSteps[bundleID] ?? defaultTabletSteps
        } else {
            raw = phoneSteps[bundleID] ?? defaultPhoneSteps
        }
        return min(max(raw, Self.stepRange.lowerBound), Self.stepRange.upperBound)
    }

    mutating func recordSteps(_ steps: Int, for bundleID: String, deviceKind: String) {
        guard Self.isZoomable(bundleID) else { return }
        let clamped = min(max(steps, Self.stepRange.lowerBound), Self.stepRange.upperBound)
        if deviceKind == "tablet" {
            tabletSteps[bundleID] = clamped
        } else {
            phoneSteps[bundleID] = clamped
        }
    }
}

struct PlacedMobileWindowRecord: Codable, Sendable {
    var windowID: UInt32
    var pid: Int32
    var bundleID: String
    var title: String
    var originalX: Double
    var originalY: Double
    var originalWidth: Double
    var originalHeight: Double
    var wasFullScreen: Bool
    var wasMinimized: Bool
    var appliedZoomSteps: Int
    var placedWidth: Double
    var placedHeight: Double
    var updatedAtEpochSec: Int64

    var originalFrame: CGRect {
        CGRect(x: originalX, y: originalY, width: originalWidth, height: originalHeight)
    }
}

/// Crash-safe coordinator for Snug-style Mobile Touch Mode window placement, min-width scaling,
/// terminal/editor font auto-zoom, and 100% non-destructive restoration.
@MainActor
final class MobileViewportCoordinator {
    struct ActiveSpec: Equatable {
        var enabled: Bool
        var canvasWidthPt: CGFloat
        var canvasHeightPt: CGFloat
        var devicePixelRatio: CGFloat
        var preferredBaseWidth: Int
        var deviceKind: String
        var targetWindowID: UInt32
    }

    private let virtualDisplayManager: VirtualDisplayManager
    private let ledgerURL: URL
    private let zoomBookURL: URL
    private(set) var zoomBook: MobileZoomBook
    private var placedRecords: [UInt32: PlacedMobileWindowRecord] = [:]
    private var leftBehindByBundle: [String: PlacedMobileWindowRecord] = [:]
    private(set) var activeSpec: ActiveSpec?
    private var disconnectGraceTask: Task<Void, Never>?
    var onWindowFitted: ((UInt32) -> Void)?

    var activePlacedWindowID: UInt32 {
        activeSpec?.enabled == true ? (activeSpec?.targetWindowID ?? 0) : 0
    }

    init(virtualDisplayManager: VirtualDisplayManager) {
        self.virtualDisplayManager = virtualDisplayManager
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        let dir = appSupport.appendingPathComponent("OpenUU", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.ledgerURL = dir.appendingPathComponent("placed-mobile-windows.json")
        self.zoomBookURL = dir.appendingPathComponent("mobile-zoom.json")

        if let data = try? Data(contentsOf: zoomBookURL),
           let decoded = try? JSONDecoder().decode(MobileZoomBook.self, from: data) {
            self.zoomBook = decoded
        } else {
            self.zoomBook = MobileZoomBook()
        }

        restoreCrashLeftoversIfNeeded()
    }

    private func saveZoomBook() {
        if let data = try? JSONEncoder().encode(zoomBook) {
            try? data.write(to: zoomBookURL, options: .atomic)
        }
    }

    @discardableResult
    private func saveLedger() -> Bool {
        let list = Array(placedRecords.values)
        if list.isEmpty {
            try? FileManager.default.removeItem(at: ledgerURL)
            return true
        }
        guard let data = try? JSONEncoder().encode(list) else { return false }
        do {
            try data.write(to: ledgerURL, options: .atomic)
            return true
        } catch {
            OpenUULogger.shared.warn("MOBILE_VP", "failed to persist placed-mobile-windows.json: \(error.localizedDescription)")
            return false
        }
    }

    /// Restores any windows left on a mobile virtual display or zoomed from a prior unexpected exit.
    func restoreCrashLeftoversIfNeeded() {
        guard let data = try? Data(contentsOf: ledgerURL),
              let saved = try? JSONDecoder().decode([PlacedMobileWindowRecord].self, from: data),
              !saved.isEmpty else {
            return
        }
        OpenUULogger.shared.info("MOBILE_VP", "restoring \(saved.count) crash-leftover mobile window(s)")
        for rec in saved {
            _ = restoreSingleRecord(rec)
        }
        placedRecords.removeAll()
        try? FileManager.default.removeItem(at: ledgerURL)
    }

    func cancelDisconnectGrace() {
        disconnectGraceTask?.cancel()
        disconnectGraceTask = nil
    }

    /// Holds mobile virtual display & fitted window for `seconds` across brief mobile network switches (Wi-Fi <-> 5G),
    /// then restores original desktop window frames & font zoom if the client has not reconnected.
    func scheduleDisconnectGraceRestore(
        seconds: TimeInterval = 15.0,
        keepDesktopVirtualDisplay: Bool,
        onRestored: (@MainActor () -> Void)? = nil
    ) {
        guard activeSpec?.enabled == true || !placedRecords.isEmpty else {
            onRestored?()
            return
        }
        disconnectGraceTask?.cancel()
        disconnectGraceTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled, let self else { return }
            self.disconnectGraceTask = nil
            await self.restoreAll(destroyMobileVirtualDisplay: !keepDesktopVirtualDisplay)
            onRestored?()
        }
    }

    func currentZoomSteps(for bundleID: String, deviceKind: String = "phone") -> Int {
        zoomBook.targetSteps(for: bundleID, deviceKind: deviceKind)
    }

    /// Restores a specific placed window before closing it so the app does not persist mobile dimensions or font zoom.
    func restoreBeforeClosing(windowID: UInt32) {
        guard let rec = placedRecords.removeValue(forKey: windowID) else { return }
        _ = restoreSingleRecord(rec)
        saveLedger()
    }

    func restoreAll(destroyMobileVirtualDisplay: Bool) async {
        cancelDisconnectGrace()
        activeSpec = nil
        let records = Array(placedRecords.values)
        placedRecords.removeAll()
        saveLedger()

        for rec in records {
            _ = restoreSingleRecord(rec)
        }
        if destroyMobileVirtualDisplay && virtualDisplayManager.isMobileViewportActive {
            virtualDisplayManager.destroyVirtualDisplay()
        }
    }

    func handleViewportRequest(
        enabled: Bool,
        canvasWidthPt: Float,
        canvasHeightPt: Float,
        devicePixelRatio: Float,
        preferredBaseWidth: UInt32,
        deviceKind: String,
        targetWindowID: UInt32,
        fontZoomDelta: Int32,
        hasDefaultZoomOverride: Bool,
        defaultZoomSteps: Int32,
        keepDesktopVirtualDisplay: Bool
    ) async {
        cancelDisconnectGrace()
        let normalizedKind = (deviceKind == "tablet") ? "tablet" : "phone"

        if hasDefaultZoomOverride {
            let clamped = min(max(Int(defaultZoomSteps), MobileZoomBook.stepRange.lowerBound), MobileZoomBook.stepRange.upperBound)
            if normalizedKind == "tablet" {
                if zoomBook.defaultTabletSteps != clamped {
                    zoomBook.defaultTabletSteps = clamped
                    zoomBook.tabletSteps.removeAll()
                    saveZoomBook()
                }
            } else {
                if zoomBook.defaultPhoneSteps != clamped {
                    zoomBook.defaultPhoneSteps = clamped
                    zoomBook.phoneSteps.removeAll()
                    saveZoomBook()
                }
            }
        }

        if !enabled {
            await restoreAll(destroyMobileVirtualDisplay: !keepDesktopVirtualDisplay)
            return
        }

        let spec = ActiveSpec(
            enabled: true,
            canvasWidthPt: CGFloat(max(canvasWidthPt, 200)),
            canvasHeightPt: CGFloat(max(canvasHeightPt, 200)),
            devicePixelRatio: CGFloat(max(devicePixelRatio, 1.0)),
            preferredBaseWidth: Int(preferredBaseWidth),
            deviceKind: normalizedKind,
            targetWindowID: targetWindowID
        )
        let prevSpec = activeSpec
        activeSpec = spec

        // Restore any previously placed window that is NO LONGER the target window!
        let staleIDs = placedRecords.keys.filter { $0 != targetWindowID }
        for oldID in staleIDs {
            if let rec = placedRecords.removeValue(forKey: oldID) {
                if !restoreSingleRecord(rec) {
                    // Window may have been closed externally; remember it so re-opening restores desktop size.
                    leftBehindByBundle[rec.bundleID] = rec
                }
            }
        }
        saveLedger()

        guard targetWindowID != 0, targetWindowID != MultiWindowCaptureManager.fullDesktopWindowID else {
            return
        }
        guard AXIsProcessTrusted() else {
            OpenUULogger.shared.warn("MOBILE_VP", "Accessibility permission missing; cannot fit window \(targetWindowID)")
            return
        }

        await fitTargetWindow(spec: spec, prevSpec: prevSpec, fontZoomDelta: Int(fontZoomDelta))
    }

    /// Re-applies fitting when a newly launched app's primary window first surfaces while mobile Touch Mode is active.
    func fitNewlyAdoptedWindowIfNeeded(windowID: UInt32) async {
        guard var spec = activeSpec, spec.enabled, windowID != 0, windowID != MultiWindowCaptureManager.fullDesktopWindowID else {
            return
        }
        if spec.targetWindowID == 0 || spec.targetWindowID == windowID {
            spec.targetWindowID = windowID
            activeSpec = spec
            await fitTargetWindow(spec: spec, prevSpec: nil, fontZoomDelta: 0)
        }
    }

    private func fitTargetWindow(spec: ActiveSpec, prevSpec: ActiveSpec?, fontZoomDelta: Int) async {
        let winID = CGWindowID(spec.targetWindowID)
        guard let info = (CGWindowListCopyWindowInfo([.optionIncludingWindow], winID) as? [[String: Any]])?.first,
              let pidNum = (info[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value,
              pidNum > 0 else {
            return
        }
        let pid = pid_t(pidNum)
        let cgRect = (info[kCGWindowBounds as String] as? NSDictionary).flatMap { CGRect(dictionaryRepresentation: $0) }
        guard let axWin = AXWindowLookup.find(pid: pid, windowID: winID, frame: cgRect) else {
            return
        }

        let runningApp = NSRunningApplication(processIdentifier: pid)
        let bundleID = runningApp?.bundleIdentifier ?? ""
        let title = AXWindowLookup.title(of: axWin) ?? (info[kCGWindowName as String] as? String) ?? ""

        // 1. Capture & persist original desktop frame BEFORE any mutation
        var record: PlacedMobileWindowRecord
        if let existing = placedRecords[spec.targetWindowID] {
            record = existing
        } else {
            let wasMin = AXWindowLookup.isMinimized(axWin)
            let wasFS = AXWindowLookup.isFullScreen(axWin)
            if wasMin {
                AXWindowLookup.unminimize(axWin)
                try? await Task.sleep(for: .milliseconds(140))
            }
            var origFrame = AXWindowLookup.frame(of: axWin) ?? cgRect ?? CGRect(x: 120, y: 100, width: 1024, height: 720)
            if wasFS {
                _ = AXWindowLookup.setFullScreen(axWin, false)
                try? await Task.sleep(for: .milliseconds(520))
                if let windowed = AXWindowLookup.frame(of: axWin) {
                    origFrame = windowed
                }
            }
            var inheritedZoom = 0
            if let owed = leftBehindByBundle[bundleID],
               abs(origFrame.width - owed.placedWidth) < 8 && abs(origFrame.height - owed.placedHeight) < 8 {
                origFrame = owed.originalFrame
                inheritedZoom = owed.appliedZoomSteps
                leftBehindByBundle.removeValue(forKey: bundleID)
            }
            record = PlacedMobileWindowRecord(
                windowID: spec.targetWindowID,
                pid: pid,
                bundleID: bundleID,
                title: title,
                originalX: origFrame.origin.x,
                originalY: origFrame.origin.y,
                originalWidth: origFrame.size.width,
                originalHeight: origFrame.size.height,
                wasFullScreen: wasFS,
                wasMinimized: wasMin,
                appliedZoomSteps: inheritedZoom,
                placedWidth: origFrame.size.width,
                placedHeight: origFrame.size.height,
                updatedAtEpochSec: Int64(Date().timeIntervalSince1970)
            )
            placedRecords[spec.targetWindowID] = record
            guard saveLedger() else {
                placedRecords.removeValue(forKey: spec.targetWindowID)
                return
            }
        }

        // 2. If ONLY font zoom was adjusted (A- / A+) without viewport dimension change, skip display mode churn!
        let geometryUnchanged = prevSpec != nil
            && prevSpec?.targetWindowID == spec.targetWindowID
            && abs((prevSpec?.canvasWidthPt ?? 0) - spec.canvasWidthPt) < 2
            && abs((prevSpec?.canvasHeightPt ?? 0) - spec.canvasHeightPt) < 2
            && prevSpec?.preferredBaseWidth == spec.preferredBaseWidth
            && virtualDisplayManager.isActive
            && virtualDisplayManager.isMobileViewportActive

        if !geometryUnchanged {
            let fit = MobileScreenFit(
                canvasWidthPt: spec.canvasWidthPt,
                canvasHeightPt: spec.canvasHeightPt,
                deviceKind: spec.deviceKind,
                preferredBaseWidth: spec.preferredBaseWidth
            )
            let vdReady = await virtualDisplayManager.ensureMobileVirtualDisplay(
                isPortrait: fit.isPortrait,
                ladderWidths: fit.ladderWidths,
                aspectRatio: fit.ratio,
                targetWidth: fit.baseWidth
            )
            if vdReady, let vBounds = virtualDisplayManager.displayBounds {
                let topInset = CGFloat(VirtualDisplayManager.mobileMenuBarAllowance - 4)
                var targetSize = fit.windowSize(forWidth: fit.baseWidth)
                var targetOrigin = CGPoint(x: vBounds.minX, y: vBounds.minY + topInset)

                _ = AXWindowLookup.setSize(axWin, targetSize)
                _ = AXWindowLookup.setPosition(axWin, targetOrigin)
                _ = AXWindowLookup.setSize(axWin, targetSize)

                if let actual = AXWindowLookup.frame(of: axWin)?.size {
                    let promotedW = fit.promotedWidth(
                        forActualWindow: actual,
                        attemptedTarget: targetSize,
                        currentWidth: fit.baseWidth
                    )
                    if promotedW > fit.baseWidth {
                        virtualDisplayManager.switchVirtualDisplayWidth(to: promotedW)
                        try? await Task.sleep(for: .milliseconds(90))
                        if let newBounds = virtualDisplayManager.displayBounds {
                            targetSize = fit.windowSize(forWidth: promotedW)
                            targetOrigin = CGPoint(x: newBounds.minX, y: newBounds.minY + topInset)
                            _ = AXWindowLookup.setPosition(axWin, targetOrigin)
                            _ = AXWindowLookup.setSize(axWin, targetSize)
                            _ = AXWindowLookup.setPosition(axWin, targetOrigin)
                        }
                    }
                }

                if let settled = AXWindowLookup.frame(of: axWin) {
                    record.placedWidth = settled.width
                    record.placedHeight = settled.height
                    record.updatedAtEpochSec = Int64(Date().timeIntervalSince1970)
                    placedRecords[spec.targetWindowID] = record
                    saveLedger()
                }
            }
        }

        // 3. Apply or adjust terminal/code-editor font zoom (`⌘+` / `⌘-`)
        if MobileZoomBook.isZoomable(bundleID) {
            var desiredTotal = zoomBook.targetSteps(for: bundleID, deviceKind: spec.deviceKind)
            if fontZoomDelta != 0 {
                desiredTotal = min(
                    max(record.appliedZoomSteps + fontZoomDelta, MobileZoomBook.stepRange.lowerBound),
                    MobileZoomBook.stepRange.upperBound
                )
                zoomBook.recordSteps(desiredTotal, for: bundleID, deviceKind: spec.deviceKind)
                saveZoomBook()
            }
            let diff = desiredTotal - record.appliedZoomSteps
            if diff != 0 {
                AXWindowLookup.activateProcess(pid, windowID: winID)
                AXWindowLookup.raise(axWin)
                try? await Task.sleep(for: .milliseconds(45))
                sendFontZoomSteps(diff, toPID: pid)
                record.appliedZoomSteps = desiredTotal
                record.updatedAtEpochSec = Int64(Date().timeIntervalSince1970)
                placedRecords[spec.targetWindowID] = record
                saveLedger()
            }
        }

        onWindowFitted?(spec.targetWindowID)
    }

    @discardableResult
    private func restoreSingleRecord(_ rec: PlacedMobileWindowRecord) -> Bool {
        let winID = CGWindowID(rec.windowID)
        let liveBounds = AXWindowLookup.cgBounds(of: winID)
        guard let axWin = AXWindowLookup.find(pid: rec.pid, windowID: winID, frame: liveBounds) else {
            return false
        }

        if rec.appliedZoomSteps != 0 {
            AXWindowLookup.activateProcess(rec.pid, windowID: winID)
            AXWindowLookup.raise(axWin)
            sendFontZoomSteps(-rec.appliedZoomSteps, toPID: rec.pid)
        }

        if AXWindowLookup.isFullScreen(axWin) && !rec.wasFullScreen {
            _ = AXWindowLookup.setFullScreen(axWin, false)
            usleep(220_000)
        }

        let mainBounds = CGDisplayBounds(CGMainDisplayID())
        let physical = VirtualDisplayManager.physicalDisplayBounds(excluding: virtualDisplayManager.displayID)
        let orig = rec.originalFrame
        let origCenter = CGPoint(x: orig.midX, y: orig.midY)
        let targetOrigin: CGPoint
        if physical.contains(where: { $0.contains(origCenter) }) {
            targetOrigin = orig.origin
        } else {
            targetOrigin = CGPoint(
                x: mainBounds.minX + max(40, (mainBounds.width - orig.width) * 0.5),
                y: mainBounds.minY + max(48, (mainBounds.height - orig.height) * 0.5)
            )
        }

        _ = AXWindowLookup.setSize(axWin, orig.size)
        _ = AXWindowLookup.setPosition(axWin, targetOrigin)
        _ = AXWindowLookup.setSize(axWin, orig.size)

        if rec.wasFullScreen {
            _ = AXWindowLookup.setFullScreen(axWin, true)
        } else if rec.wasMinimized {
            AXUIElementSetAttributeValue(axWin, kAXMinimizedAttribute as CFString, kCFBooleanTrue)
        }
        return true
    }

    private func sendFontZoomSteps(_ steps: Int, toPID pid: pid_t) {
        guard steps != 0 else { return }
        let keyCode: CGKeyCode = steps > 0 ? 24 /* '=' / '+' */ : 27 /* '-' */
        let count = min(abs(steps), 12)
        for _ in 0..<count {
            if let down = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: true),
               let up = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: false) {
                down.flags = .maskCommand
                up.flags = .maskCommand
                down.postToPid(pid)
                usleep(16_000)
                up.postToPid(pid)
                usleep(22_000)
            }
        }
    }
}
