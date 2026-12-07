import AppKit
import ApplicationServices
import CoreGraphics
import Foundation

/// Exact AXUIElement <-> CGWindowID mapping helpers.
///
/// The old code matched AX windows by "position within N pt of the SCWindow frame" and otherwise fell back to
/// `windows[0]`. With several windows of one app (WeChat main window + chat/image windows) or content-inset
/// popovers this silently moved / raised the WRONG window. We now resolve the exact window via the long-standing
/// `_AXUIElementGetWindow` symbol (loaded dynamically, graceful fallback to strict frame matching, never `windows[0]`).
enum AXWindowLookup {
    private typealias GetWindowFn = @convention(c) (AXUIElement, UnsafeMutablePointer<CGWindowID>) -> AXError
    private typealias GetProcessForPIDFn = @convention(c) (pid_t, UnsafeMutablePointer<UInt32>) -> Int32
    private typealias SetFrontProcessWithOptionsFn = @convention(c) (UnsafePointer<UInt32>, UInt32, UInt32) -> Int32

    private static let getWindowFn: GetWindowFn? = {
        guard let handle = dlopen("/System/Library/Frameworks/ApplicationServices.framework/ApplicationServices", RTLD_NOW),
              let sym = dlsym(handle, "_AXUIElementGetWindow") else {
            return nil
        }
        return unsafeBitCast(sym, to: GetWindowFn.self)
    }()

    private static let frontProcessFns: (getPSN: GetProcessForPIDFn, setFront: SetFrontProcessWithOptionsFn)? = {
        guard let appSvc = dlopen("/System/Library/Frameworks/ApplicationServices.framework/ApplicationServices", RTLD_LAZY),
              let sl = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY),
              let s1 = dlsym(appSvc, "GetProcessForPID"),
              let s2 = dlsym(sl, "_SLPSSetFrontProcessWithOptions") else {
            return nil
        }
        return (
            unsafeBitCast(s1, to: GetProcessForPIDFn.self),
            unsafeBitCast(s2, to: SetFrontProcessWithOptionsFn.self)
        )
    }()

    static func windowID(of element: AXUIElement) -> CGWindowID? {
        guard let fn = getWindowFn else { return nil }
        var wid: CGWindowID = 0
        return fn(element, &wid) == .success && wid != 0 ? wid : nil
    }

    static func windows(pid: pid_t) -> [AXUIElement] {
        let appAX = AXUIElementCreateApplication(pid)
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(appAX, kAXWindowsAttribute as CFString, &ref) == .success,
              let list = ref as? [AXUIElement] else {
            return []
        }
        return list
    }

    /// Returns `kAXWindowsAttribute` unioned with `kAXChildrenAttribute` (`kAXWindowRole`), `kAXMainWindowAttribute`,
    /// and `kAXFocusedWindowAttribute` (deduped) so floating `NSPanel` / Qt preview windows omitted from
    /// `kAXWindowsAttribute` (including when unfocused or minimized in the Dock) are still discovered.
    static func allWindows(pid: pid_t) -> [AXUIElement] {
        var list = windows(pid: pid)
        let appAX = AXUIElementCreateApplication(pid)
        var childrenRef: CFTypeRef?
        if AXUIElementCopyAttributeValue(appAX, kAXChildrenAttribute as CFString, &childrenRef) == .success,
           let children = childrenRef as? [AXUIElement] {
            for child in children {
                var roleRef: CFTypeRef?
                if AXUIElementCopyAttributeValue(child, kAXRoleAttribute as CFString, &roleRef) == .success,
                   (roleRef as? String) == (kAXWindowRole as String),
                   !list.contains(where: { CFEqual($0, child) }) {
                    list.append(child)
                }
            }
        }
        for attr in [kAXMainWindowAttribute as CFString, kAXFocusedWindowAttribute as CFString] {
            var ref: CFTypeRef?
            if AXUIElementCopyAttributeValue(appAX, attr, &ref) == .success,
               let raw = ref,
               CFGetTypeID(raw) == AXUIElementGetTypeID() {
                let el = raw as! AXUIElement
                if !list.contains(where: { CFEqual($0, el) }) {
                    list.append(el)
                }
            }
        }
        return list
    }

    /// Strictly returns `kAXFocusedWindowAttribute` ONLY (no `kAXMainWindowAttribute` fallback).
    /// Crucial before posting `⌘W`: floating/child preview windows (such as WeChat's Image Viewer) often cannot
    /// become `mainWindow`, so `kAXMainWindowAttribute` still points to WeChat's main window!
    static func focusedWindowID(pid: pid_t) -> CGWindowID? {
        let appAX = AXUIElementCreateApplication(pid)
        var ref: CFTypeRef?
        if AXUIElementCopyAttributeValue(appAX, kAXFocusedWindowAttribute as CFString, &ref) == .success,
           let raw = ref,
           CFGetTypeID(raw) == AXUIElementGetTypeID(),
           let wid = windowID(of: raw as! AXUIElement),
           wid != 0 {
            return wid
        }
        return nil
    }

    static func focusedOrMainWindowID(pid: pid_t) -> CGWindowID? {
        let appAX = AXUIElementCreateApplication(pid)
        for attr in [kAXFocusedWindowAttribute as CFString, kAXMainWindowAttribute as CFString] {
            var ref: CFTypeRef?
            if AXUIElementCopyAttributeValue(appAX, attr, &ref) == .success,
               let raw = ref,
               CFGetTypeID(raw) == AXUIElementGetTypeID(),
               let wid = windowID(of: raw as! AXUIElement),
               wid != 0 {
                return wid
            }
        }
        return nil
    }

    /// Returns `true` if `element` exposes native macOS window control buttons (close/minimize/zoom) or `AXDialog` subrole.
    /// Note: Cross-platform toolkits like Qt (WeChat 4.0) report `kAXStandardWindowSubrole` even on borderless transient
    /// floating popovers (such as the `352x136` inline sticker suggestion bar), so `AXStandardWindow` alone is NOT
    /// sufficient to prove a floating-layer (`windowLayer > 0`) window is a standalone application window.
    static func hasDialogOrWindowControls(_ element: AXUIElement) -> Bool {
        var subroleRef: CFTypeRef?
        if AXUIElementCopyAttributeValue(element, kAXSubroleAttribute as CFString, &subroleRef) == .success,
           let subrole = subroleRef as? String,
           subrole == (kAXDialogSubrole as String) {
            return true
        }
        for attr in [
            kAXCloseButtonAttribute as CFString,
            kAXMinimizeButtonAttribute as CFString,
            kAXZoomButtonAttribute as CFString,
        ] {
            var btnRef: CFTypeRef?
            if AXUIElementCopyAttributeValue(element, attr, &btnRef) == .success,
               btnRef != nil {
                return true
            }
        }
        return false
    }

    /// Distinguishes genuine interactive child/preview windows (even when pinned Always-on-Top at `windowLayer == 3`,
    /// such as WeChat 4.0's pinned Image Viewer or Built-in Browser) from borderless transient popovers/menus.
    static func isStandardOrDialogWindow(_ element: AXUIElement) -> Bool {
        if hasDialogOrWindowControls(element) {
            return true
        }
        var subroleRef: CFTypeRef?
        if AXUIElementCopyAttributeValue(element, kAXSubroleAttribute as CFString, &subroleRef) == .success,
           let subrole = subroleRef as? String,
           subrole == (kAXStandardWindowSubrole as String) {
            // Borderless windows reporting `AXStandardWindow` without any close/minimize/zoom controls (e.g. Qt/WeChat 4.0)
            // must be large enough to be a genuine standalone window rather than a `352x136` sticker strip or `@` popover.
            if let frame = frame(of: element) {
                return frame.width >= 460 && frame.height >= 360
            }
            return true
        }
        return false
    }

    static func activateProcess(_ pid: pid_t, windowID: CGWindowID = 0) {
        let appAX = AXUIElementCreateApplication(pid)
        AXUIElementSetAttributeValue(appAX, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
        if let fns = frontProcessFns {
            var psn: [UInt32] = [0, 0]
            let gotPSN = psn.withUnsafeMutableBufferPointer { buf -> Bool in
                guard let base = buf.baseAddress else { return false }
                return fns.getPSN(pid, base) == 0 && (buf[0] != 0 || buf[1] != 0)
            }
            if gotPSN {
                psn.withUnsafeBufferPointer { buf in
                    if let base = buf.baseAddress {
                        // 0x200 == kCPSUserGenerated: forces foreground activation even when OpenUU runs in background on macOS 14+
                        _ = fns.setFront(base, windowID, 0x200)
                    }
                }
            }
        }
        if let running = NSRunningApplication(processIdentifier: pid) {
            if #available(macOS 14.0, *) {
                _ = running.activate(options: [.activateAllWindows])
            } else {
                _ = running.activate(options: [.activateAllWindows, .activateIgnoringOtherApps])
            }
        }
    }

    static func title(of element: AXUIElement) -> String? {
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXTitleAttribute as CFString, &ref) == .success,
              let str = ref as? String else {
            return nil
        }
        return str
    }

    static func unminimize(_ element: AXUIElement) {
        AXUIElementSetAttributeValue(element, kAXMinimizedAttribute as CFString, kCFBooleanFalse)
    }

    static func frame(of element: AXUIElement) -> CGRect? {
        var posRef: CFTypeRef?
        var sizeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXPositionAttribute as CFString, &posRef) == .success,
              AXUIElementCopyAttributeValue(element, kAXSizeAttribute as CFString, &sizeRef) == .success,
              let posVal = posRef, let sizeVal = sizeRef,
              CFGetTypeID(posVal) == AXValueGetTypeID(), CFGetTypeID(sizeVal) == AXValueGetTypeID() else {
            return nil
        }
        var pt = CGPoint.zero
        var sz = CGSize.zero
        AXValueGetValue(posVal as! AXValue, .cgPoint, &pt)
        AXValueGetValue(sizeVal as! AXValue, .cgSize, &sz)
        return CGRect(origin: pt, size: sz)
    }

    /// Finds the AX window for `windowID`. Falls back to a STRICT frame match (origin AND size within 3pt).
    /// Returns nil instead of guessing, so callers never move/raise an unrelated window.
    static func find(pid: pid_t, windowID: CGWindowID, frame: CGRect?) -> AXUIElement? {
        let list = allWindows(pid: pid)
        if windowID != 0, let exact = list.first(where: { self.windowID(of: $0) == windowID }) {
            return exact
        }
        guard let frame else { return nil }
        return list.first { win in
            guard let f = self.frame(of: win) else { return false }
            return abs(f.minX - frame.minX) < 3 && abs(f.minY - frame.minY) < 3 &&
                abs(f.width - frame.width) < 3 && abs(f.height - frame.height) < 3
        }
    }

    @discardableResult
    static func setPosition(_ element: AXUIElement, _ origin: CGPoint) -> Bool {
        var pt = origin
        guard let val = AXValueCreate(.cgPoint, &pt) else { return false }
        return AXUIElementSetAttributeValue(element, kAXPositionAttribute as CFString, val) == .success
    }

    @discardableResult
    static func setSize(_ element: AXUIElement, _ size: CGSize) -> Bool {
        var sz = size
        guard let val = AXValueCreate(.cgSize, &sz) else { return false }
        return AXUIElementSetAttributeValue(element, kAXSizeAttribute as CFString, val) == .success
    }

    static func isMinimized(_ element: AXUIElement) -> Bool {
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXMinimizedAttribute as CFString, &ref) == .success,
              let num = ref as? NSNumber else {
            return false
        }
        return num.boolValue
    }

    static func isFullScreen(_ element: AXUIElement) -> Bool {
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, "AXFullScreen" as CFString, &ref) == .success,
              let num = ref as? NSNumber else {
            return false
        }
        return num.boolValue
    }

    @discardableResult
    static func setFullScreen(_ element: AXUIElement, _ fullScreen: Bool) -> Bool {
        AXUIElementSetAttributeValue(
            element,
            "AXFullScreen" as CFString,
            fullScreen ? kCFBooleanTrue : kCFBooleanFalse
        ) == .success
    }

    /// Triggers the target application's native "New Window" / "新建窗口" menu item via Accessibility
    /// (supporting Safari ⌥⌘N, VS Code ⇧⌘N, Terminal submenu, Finder ⌘N, Ghostty, etc., without
    /// accidentally triggering "New Note" / "New Event" in Notes or Calendar).
    static func triggerNewWindowMenu(pid: pid_t) -> Bool {
        let appAX = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(appAX, 1.0)
        var menuBarRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(appAX, kAXMenuBarAttribute as CFString, &menuBarRef) == .success,
              let rawBar = menuBarRef,
              CFGetTypeID(rawBar) == AXUIElementGetTypeID() else {
            return false
        }
        let menuBar = rawBar as! AXUIElement
        let exactTitles: Set<String> = [
            "新建窗口", "新窗口", "New Window", "New OS Window", "新建访达窗口", "New Finder Window"
        ]
        let prefixTitles: [String] = [
            "新建窗口（", "新建窗口 (", "New Window ("
        ]

        func searchMenu(_ element: AXUIElement, depth: Int) -> Bool {
            if depth > 4 { return false }
            var childrenRef: CFTypeRef?
            guard AXUIElementCopyAttributeValue(element, kAXChildrenAttribute as CFString, &childrenRef) == .success,
                  let children = childrenRef as? [AXUIElement] else {
                return false
            }
            for item in children {
                var roleRef: CFTypeRef?
                let role = (AXUIElementCopyAttributeValue(item, kAXRoleAttribute as CFString, &roleRef) == .success)
                    ? (roleRef as? String ?? "") : ""
                if role == (kAXMenuItemRole as String) {
                    var titleRef: CFTypeRef?
                    let rawTitle = (AXUIElementCopyAttributeValue(item, kAXTitleAttribute as CFString, &titleRef) == .success)
                        ? (titleRef as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines) : ""
                    let cleanTitle = rawTitle.replacingOccurrences(of: "…", with: "")
                        .replacingOccurrences(of: "...", with: "")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    let matched = exactTitles.contains(cleanTitle) ||
                        prefixTitles.contains(where: { cleanTitle.hasPrefix($0) })
                    if matched {
                        var enabledRef: CFTypeRef?
                        let enabled = (AXUIElementCopyAttributeValue(item, kAXEnabledAttribute as CFString, &enabledRef) == .success)
                            ? ((enabledRef as? NSNumber)?.boolValue ?? true) : true
                        if enabled && AXUIElementPerformAction(item, kAXPressAction as CFString) == .success {
                            return true
                        }
                    }
                }
                if searchMenu(item, depth: depth + 1) {
                    return true
                }
            }
            return false
        }

        return searchMenu(menuBar, depth: 0)
    }

    static func raise(_ element: AXUIElement) {
        AXUIElementSetAttributeValue(element, kAXMinimizedAttribute as CFString, kCFBooleanFalse)
        AXUIElementSetAttributeValue(element, kAXMainAttribute as CFString, kCFBooleanTrue)
        AXUIElementSetAttributeValue(element, kAXFocusedAttribute as CFString, kCFBooleanTrue)
        AXUIElementPerformAction(element, kAXRaiseAction as CFString)
    }

    /// Presses the window's own Accessibility Close button (`kAXCloseButtonAttribute` -> `kAXPressAction`).
    /// Unlike `⌘W` (which AppKit routes through `keyWindow` -> `mainWindow` and can accidentally close WeChat's
    /// main window when a child/image window isn't key), `kAXPressAction` acts strictly on THIS window instance.
    @discardableResult
    static func pressCloseButton(of element: AXUIElement) -> Bool {
        var closeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXCloseButtonAttribute as CFString, &closeRef) == .success,
              let raw = closeRef,
              CFGetTypeID(raw) == AXUIElementGetTypeID() else {
            return false
        }
        let closeBtn = raw as! AXUIElement
        var enabledRef: CFTypeRef?
        if AXUIElementCopyAttributeValue(closeBtn, kAXEnabledAttribute as CFString, &enabledRef) == .success,
           let enabled = enabledRef as? NSNumber,
           !enabled.boolValue {
            return false
        }
        return AXUIElementPerformAction(closeBtn, kAXPressAction as CFString) == .success
    }

    /// Returns `true` if `windowID` is still visible on-screen (alpha > 0.01).
    static func isWindowOnScreen(_ windowID: CGWindowID) -> Bool {
        guard windowID != 0,
              let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .optionIncludingWindow], windowID) as? [[String: Any]],
              let info = list.first else {
            return false
        }
        if let alpha = (info[kCGWindowAlpha as String] as? NSNumber)?.doubleValue, alpha <= 0.01 {
            return false
        }
        return true
    }

    /// Returns `true` if `pid` owns at least one other visible normal/child window besides `windowID`.
    static func hasOtherNormalOnScreenWindow(pid: pid_t, excluding windowID: CGWindowID) -> Bool {
        guard pid != 0,
              let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return false
        }
        return list.contains { info in
            guard (info[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value == pid else { return false }
            let wid = (info[kCGWindowNumber as String] as? NSNumber)?.uint32Value ?? 0
            guard wid != 0 && wid != windowID else { return false }
            if let alpha = (info[kCGWindowAlpha as String] as? NSNumber)?.doubleValue, alpha <= 0.01 { return false }
            let layer = (info[kCGWindowLayer as String] as? NSNumber)?.intValue ?? -1
            guard layer >= 0 && layer <= 25 else { return false }
            guard let dict = info[kCGWindowBounds as String] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation: dict) else { return false }
            return rect.width >= 140 && rect.height >= 120
        }
    }

    /// Live CG bounds (top-left global coordinates, same space as SCWindow.frame / CGEvent.location).
    static func cgBounds(of windowID: CGWindowID) -> CGRect? {
        guard windowID != 0,
              let info = (CGWindowListCopyWindowInfo([.optionIncludingWindow], windowID) as? [[String: Any]])?.first,
              let dict = info[kCGWindowBounds as String] as? NSDictionary else {
            return nil
        }
        return CGRect(dictionaryRepresentation: dict)
    }
}

/// Queries WindowServer's Managed Spaces table so we can reliably detect genuinely open windows on inactive
/// macOS Desktop Spaces or Full-Screen Spaces EVEN when `kAXWindowsAttribute` omits them (e.g. WeChat 4.0's
/// singleton Qt/NSPanel Image Viewer left in Full Screen or on Desktop 2 while WeChat's main window is on Desktop 1),
/// while strictly excluding ordered-out / pooled internal backing windows (`spaces == []`).
enum CGSWindowSpaceInspector {
    private typealias MainConnFn = @convention(c) () -> UInt32
    private typealias CopyDisplaySpacesFn = @convention(c) (UInt32) -> Unmanaged<CFArray>?
    private typealias CopySpacesForWindowsFn = @convention(c) (UInt32, Int32, CFArray) -> Unmanaged<CFArray>?

    private struct Symbols {
        let mainConn: MainConnFn
        let copyDisplaySpaces: CopyDisplaySpacesFn
        let copySpacesForWindows: CopySpacesForWindowsFn
    }

    private static let symbols: Symbols? = {
        let paths = [
            "/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight",
            "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics",
            "/System/Library/Frameworks/ApplicationServices.framework/ApplicationServices"
        ]
        for path in paths {
            guard let handle = dlopen(path, RTLD_LAZY) else { continue }
            if let s1 = dlsym(handle, "CGSMainConnectionID"),
               let s2 = dlsym(handle, "CGSCopyManagedDisplaySpaces"),
               let s3 = dlsym(handle, "CGSCopySpacesForWindows") {
                return Symbols(
                    mainConn: unsafeBitCast(s1, to: MainConnFn.self),
                    copyDisplaySpaces: unsafeBitCast(s2, to: CopyDisplaySpacesFn.self),
                    copySpacesForWindows: unsafeBitCast(s3, to: CopySpacesForWindowsFn.self)
                )
            }
        }
        return nil
    }()

    struct SpaceSnapshot {
        let connectionID: UInt32
        let activeSpaceIDs: Set<UInt64>
        let inactiveSpaceIDs: Set<UInt64>
        let fullScreenSpaceIDs: Set<UInt64>
    }

    static func currentSpaceSnapshot() -> SpaceSnapshot? {
        guard let sym = symbols else { return nil }
        let cid = sym.mainConn()
        guard cid != 0,
              let rawArr = sym.copyDisplaySpaces(cid)?.takeRetainedValue() as? [[String: Any]] else {
            return nil
        }
        var active: Set<UInt64> = []
        var allSpaces: Set<UInt64> = []
        var fullScreen: Set<UInt64> = []
        for displayDict in rawArr {
            if let curDict = displayDict["Current Space"] as? [String: Any],
               let curID = (curDict["ManagedSpaceID"] as? NSNumber)?.uint64Value,
               curID != 0 {
                active.insert(curID)
            }
            if let spacesList = displayDict["Spaces"] as? [[String: Any]] {
                for sp in spacesList {
                    if let spID = (sp["ManagedSpaceID"] as? NSNumber)?.uint64Value, spID != 0 {
                        allSpaces.insert(spID)
                        let spType = (sp["type"] as? NSNumber)?.intValue ?? 0
                        if spType == 4 {
                            fullScreen.insert(spID)
                        }
                    }
                }
            }
        }
        let inactive = allSpaces.subtracting(active)
        return SpaceSnapshot(
            connectionID: cid,
            activeSpaceIDs: active,
            inactiveSpaceIDs: inactive,
            fullScreenSpaceIDs: fullScreen
        )
    }

    static func spaceIDs(for windowID: CGWindowID, connectionID: UInt32) -> Set<UInt64> {
        guard windowID != 0, connectionID != 0, let sym = symbols else { return [] }
        let query = [NSNumber(value: windowID)] as CFArray
        guard let arr = sym.copySpacesForWindows(connectionID, 0x7, query)?.takeRetainedValue() as? [NSNumber] else {
            return []
        }
        var out: Set<UInt64> = []
        out.reserveCapacity(arr.count)
        for n in arr {
            let v = n.uint64Value
            if v != 0 {
                out.insert(v)
            }
        }
        return out
    }
}
