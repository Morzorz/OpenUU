#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let fm = FileManager.default
let scriptURL = URL(fileURLWithPath: CommandLine.arguments[0]).standardizedFileURL
let rootDir = scriptURL.deletingLastPathComponent().deletingLastPathComponent()

func loadCGImage(at url: URL) -> CGImage {
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
        fputs("ERROR: Failed to load image at \(url.path)\n", stderr)
        exit(1)
    }
    return img
}

let srcAppIconURL = rootDir.appendingPathComponent("apps/macos/Resources/AppIcon.png")
let srcBrandMarkURL = rootDir.appendingPathComponent("apps/macos/Resources/BrandMark.png")
let srcAppIcon = loadCGImage(at: srcAppIconURL)
let srcBrandMark = loadCGImage(at: srcBrandMarkURL)

print("Loaded AppIcon.png:   \(srcAppIcon.width)x\(srcAppIcon.height)")
print("Loaded BrandMark.png: \(srcBrandMark.width)x\(srcBrandMark.height)")

let bgR: CGFloat = 10.0 / 255.0   // #0A0F1D
let bgG: CGFloat = 15.0 / 255.0
let bgB: CGFloat = 29.0 / 255.0

func cropImage(_ image: CGImage, insetMin: CGFloat, insetMax: CGFloat) -> CGImage {
    let scaleX = CGFloat(image.width) / 1024.0
    let scaleY = CGFloat(image.height) / 1024.0
    let x = (insetMin * scaleX).rounded()
    let y = (insetMin * scaleY).rounded()
    let w = ((insetMax - insetMin) * scaleX).rounded()
    let h = ((insetMax - insetMin) * scaleY).rounded()
    let rect = CGRect(x: x, y: y, width: w, height: h)
    guard let cropped = image.cropping(to: rect) else {
        fputs("ERROR: Failed to crop image to \(rect)\n", stderr)
        exit(1)
    }
    return cropped
}

func pngData(from image: CGImage) -> Data {
    let data = NSMutableData()
    guard let dest = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else {
        fputs("ERROR: Failed to create in-memory PNG destination\n", stderr)
        exit(1)
    }
    CGImageDestinationAddImage(dest, image, nil)
    if !CGImageDestinationFinalize(dest) {
        fputs("ERROR: Failed to finalize in-memory PNG\n", stderr)
        exit(1)
    }
    return data as Data
}

func savePNG(_ image: CGImage, to url: URL) {
    let dir = url.deletingLastPathComponent()
    try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fputs("ERROR: Failed to create PNG destination at \(url.path)\n", stderr)
        exit(1)
    }
    CGImageDestinationAddImage(dest, image, nil)
    if !CGImageDestinationFinalize(dest) {
        fputs("ERROR: Failed to finalize PNG at \(url.path)\n", stderr)
        exit(1)
    }
    print("  -> Wrote \(url.path) (\(image.width)x\(image.height))")
}

func renderRGBA(size: Int, draw: (CGContext, CGRect) -> Void) -> CGImage {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
    guard let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: bitmapInfo
    ) else {
        fputs("ERROR: Failed to allocate RGBA CGContext (\(size)x\(size))\n", stderr)
        exit(1)
    }
    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    let rect = CGRect(x: 0, y: 0, width: size, height: size)
    draw(ctx, rect)
    guard let out = ctx.makeImage() else {
        fputs("ERROR: Failed to make CGImage from RGBA context\n", stderr)
        exit(1)
    }
    return out
}

func renderOpaqueRGB(size: Int, draw: (CGContext, CGRect) -> Void) -> CGImage {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGImageAlphaInfo.noneSkipLast.rawValue
    guard let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: bitmapInfo
    ) else {
        fputs("ERROR: Failed to allocate opaque RGB CGContext (\(size)x\(size))\n", stderr)
        exit(1)
    }
    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    let rect = CGRect(x: 0, y: 0, width: size, height: size)
    draw(ctx, rect)
    guard let out = ctx.makeImage() else {
        fputs("ERROR: Failed to make opaque CGImage\n", stderr)
        exit(1)
    }
    return out
}

func drawDarkPlateBackdrop(in ctx: CGContext, rect: CGRect) {
    let cs = CGColorSpaceCreateDeviceRGB()
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let radius = max(rect.width, rect.height) * 0.62

    let bgCols = [
        CGColor(colorSpace: cs, components: [22.0/255.0, 34.0/255.0, 54.0/255.0, 1.0])!,
        CGColor(colorSpace: cs, components: [12.0/255.0, 19.0/255.0, 34.0/255.0, 1.0])!,
        CGColor(colorSpace: cs, components: [bgR, bgG, bgB, 1.0])!,
    ] as CFArray
    if let bgGrad = CGGradient(colorsSpace: cs, colors: bgCols, locations: [0.0, 0.62, 1.0]) {
        ctx.drawRadialGradient(bgGrad, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [.drawsAfterEndLocation])
    }

    let glowCols = [
        CGColor(colorSpace: cs, components: [56.0/255.0, 200.0/255.0, 220.0/255.0, 0.22])!,
        CGColor(colorSpace: cs, components: [45.0/255.0, 120.0/255.0, 220.0/255.0, 0.08])!,
        CGColor(colorSpace: cs, components: [bgR, bgG, bgB, 0.0])!,
    ] as CFArray
    if let glowGrad = CGGradient(colorsSpace: cs, colors: glowCols, locations: [0.0, 0.55, 1.0]) {
        ctx.drawRadialGradient(
            glowGrad,
            startCenter: CGPoint(x: rect.midX - rect.width * 0.02, y: rect.midY + rect.height * 0.02),
            startRadius: rect.width * 0.02,
            endCenter: center,
            endRadius: rect.width * 0.44,
            options: [.drawsAfterEndLocation]
        )
    }
}

func runProcess(_ executable: String, _ arguments: [String]) -> Int32 {
    let proc = Process()
    proc.executableURL = URL(fileURLWithPath: executable)
    proc.arguments = arguments
    try? proc.run()
    proc.waitUntilExit()
    return proc.terminationStatus
}

// Cropped 824x824 squircle body from AppIcon.png (matches macOS IconCompositor.swift)
let squircleCrop = cropImage(srcAppIcon, insetMin: 100, insetMax: 924)

// =========================================================================
// 1. macOS AppIcon.icns (multi-resolution from AppIcon.png)
// =========================================================================
print("\n[macOS] Regenerating AppIcon.icns...")
let tempIconset = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("OpenUU-\(UUID().uuidString).iconset")
try? fm.createDirectory(at: tempIconset, withIntermediateDirectories: true)
let iconsetSpecs: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]
for (name, px) in iconsetSpecs {
    let img = renderRGBA(size: px) { ctx, rect in
        ctx.clear(rect)
        ctx.draw(srcAppIcon, in: rect)
    }
    let outURL = tempIconset.appendingPathComponent(name)
    guard let dest = CGImageDestinationCreateWithURL(outURL as CFURL, UTType.png.identifier as CFString, 1, nil) else { exit(1) }
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
}
let icnsURL = rootDir.appendingPathComponent("apps/macos/Resources/AppIcon.icns")
if runProcess("/usr/bin/iconutil", ["-c", "icns", tempIconset.path, "-o", icnsURL.path]) == 0 {
    print("  -> Wrote \(icnsURL.path)")
} else {
    fputs("WARNING: iconutil failed to generate \(icnsURL.path)\n", stderr)
}
try? fm.removeItem(at: tempIconset)

// =========================================================================
// 2. ANDROID ASSETS
// =========================================================================
print("\n[Android] Syncing brand & launcher icons...")
let androidResDir = rootDir.appendingPathComponent("apps/android/app/src/main/res")

let wrongEyeForeground = androidResDir.appendingPathComponent("drawable/ic_launcher_foreground.xml")
if fm.fileExists(atPath: wrongEyeForeground.path) {
    try fm.removeItem(at: wrongEyeForeground)
    print("  -> Removed wrong eye vector: \(wrongEyeForeground.path)")
}

let androidBgXML = """
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#FF0A0F1D"
        android:pathData="M0,0h108v108h-108z" />
</vector>
"""
let androidBgURL = androidResDir.appendingPathComponent("drawable/ic_launcher_background.xml")
try? fm.createDirectory(at: androidBgURL.deletingLastPathComponent(), withIntermediateDirectories: true)
try androidBgXML.write(to: androidBgURL, atomically: true, encoding: .utf8)
print("  -> Updated \(androidBgURL.path) (#0A0F1D)")

// 2a. Adaptive launcher foreground (432x432 xxxhdpi):
// Transparent BrandMark centered at 284x284 (~65.7% of 432 canvas, maximally bold inside 66% / 285px safe zone)
let adaptiveSize = 432
let artBox: CGFloat = 284
let artOffset = (CGFloat(adaptiveSize) - artBox) / 2.0
let adaptiveFg = renderRGBA(size: adaptiveSize) { ctx, rect in
    ctx.clear(rect)
    ctx.draw(srcBrandMark, in: CGRect(x: artOffset, y: artOffset, width: artBox, height: artBox))
}
savePNG(adaptiveFg, to: androidResDir.appendingPathComponent("drawable-xxxhdpi/ic_launcher_foreground.png"))

// 2b. Legacy & round launcher mipmaps (mdpi..xxxhdpi)
let mipmapSpecs: [(String, Int)] = [
    ("mipmap-mdpi", 48),
    ("mipmap-hdpi", 72),
    ("mipmap-xhdpi", 96),
    ("mipmap-xxhdpi", 144),
    ("mipmap-xxxhdpi", 192),
]

for (folder, px) in mipmapSpecs {
    let legacyIcon = renderRGBA(size: px) { ctx, rect in
        ctx.clear(rect)
        ctx.draw(squircleCrop, in: rect)
    }
    savePNG(legacyIcon, to: androidResDir.appendingPathComponent("\(folder)/ic_launcher.png"))

    let roundIcon = renderRGBA(size: px) { ctx, rect in
        ctx.clear(rect)
        ctx.saveGState()
        ctx.addEllipse(in: rect)
        ctx.clip()
        drawDarkPlateBackdrop(in: ctx, rect: rect)
        let box = rect.width * 0.84
        let inset = (rect.width - box) / 2.0
        ctx.draw(srcBrandMark, in: CGRect(x: inset, y: inset, width: box, height: box))
        ctx.restoreGState()
    }
    savePNG(roundIcon, to: androidResDir.appendingPathComponent("\(folder)/ic_launcher_round.png"))
}

// 2c. In-app Android brand icon (256x256 transparent BrandMark, no outer dark squircle)
let androidBrandIcon = renderRGBA(size: 256) { ctx, rect in
    ctx.clear(rect)
    ctx.draw(srcBrandMark, in: rect)
}
savePNG(androidBrandIcon, to: androidResDir.appendingPathComponent("drawable-nodpi/openuu_brand_icon.png"))

// =========================================================================
// 3. iOS ASSETS
// =========================================================================
print("\n[iOS] Syncing brand & app icons...")
let iosAssetsDir = rootDir.appendingPathComponent("apps/ios/Resources/Assets.xcassets")

// 3a. iOS AppIcon (1024x1024 opaque full-bleed dark navy + enlarged BrandMark, zero bevel bleed)
let iosAppIcon = renderOpaqueRGB(size: 1024) { ctx, rect in
    drawDarkPlateBackdrop(in: ctx, rect: rect)
    let box: CGFloat = 888 // ~86% visible artwork fill after BrandMark's 1.5% padding
    let offset = (1024.0 - box) / 2.0
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -10),
        blur: 28,
        color: CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 0.55])
    )
    ctx.draw(srcBrandMark, in: CGRect(x: offset, y: offset, width: box, height: box))
    ctx.restoreGState()
}
savePNG(iosAppIcon, to: iosAssetsDir.appendingPathComponent("AppIcon.appiconset/AppIcon.png"))

// 3b. iOS in-app BrandIcon.imageset (256x256 transparent BrandMark, no outer dark squircle)
let iosBrandDir = iosAssetsDir.appendingPathComponent("BrandIcon.imageset")
try? fm.createDirectory(at: iosBrandDir, withIntermediateDirectories: true)

let iosBrandIcon = renderRGBA(size: 256) { ctx, rect in
    ctx.clear(rect)
    ctx.draw(srcBrandMark, in: rect)
}
savePNG(iosBrandIcon, to: iosBrandDir.appendingPathComponent("BrandIcon.png"))

let brandContentsJSON = """
{
  "images" : [
    {
      "filename" : "BrandIcon.png",
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
"""
try brandContentsJSON.write(
    to: iosBrandDir.appendingPathComponent("Contents.json"),
    atomically: true,
    encoding: .utf8
)
print("  -> Wrote \(iosBrandDir.appendingPathComponent("Contents.json").path)")

// =========================================================================
// 4. WINDOWS ASSETS (AppIcon.png squircle for badge + transparent BrandMark AppIcon.ico)
// =========================================================================
print("\n[Windows] Syncing brand & desktop icons...")
let winResDir = rootDir.appendingPathComponent("apps/windows/OpenUUApp/Resources")

let winBadgePNG = renderRGBA(size: 256) { ctx, rect in
    ctx.clear(rect)
    ctx.draw(squircleCrop, in: rect)
}
savePNG(winBadgePNG, to: winResDir.appendingPathComponent("AppIcon.png"))

let icoSizes = [16, 24, 32, 48, 64, 128, 256]
var icoPayloads: [Data] = []
for sz in icoSizes {
    let img = renderRGBA(size: sz) { ctx, rect in
        ctx.clear(rect)
        ctx.draw(srcBrandMark, in: rect)
    }
    icoPayloads.append(pngData(from: img))
}

var icoData = Data()
func appendLE16(_ v: UInt16) {
    var le = v.littleEndian
    icoData.append(Data(bytes: &le, count: 2))
}
func appendLE32(_ v: UInt32) {
    var le = v.littleEndian
    icoData.append(Data(bytes: &le, count: 4))
}
appendLE16(0) // Reserved
appendLE16(1) // ICO type
appendLE16(UInt16(icoSizes.count))
var offset = UInt32(6 + 16 * icoSizes.count)
for (i, sz) in icoSizes.enumerated() {
    let bytes = icoPayloads[i]
    let dim: UInt8 = sz >= 256 ? 0 : UInt8(sz)
    icoData.append(dim)
    icoData.append(dim)
    icoData.append(0)
    icoData.append(0)
    appendLE16(1)
    appendLE16(32)
    appendLE32(UInt32(bytes.count))
    appendLE32(offset)
    offset += UInt32(bytes.count)
}
for bytes in icoPayloads {
    icoData.append(bytes)
}
let winIcoURL = winResDir.appendingPathComponent("AppIcon.ico")
try icoData.write(to: winIcoURL)
print("  -> Wrote \(winIcoURL.path) (\(icoData.count) bytes, transparent BrandMark)")

// =========================================================================
// 5. WEB ASSETS (deploy/cloudflare-worker/public)
// =========================================================================
print("\n[Web] Syncing website favicon, transparent logo, and app-icon...")
let webPublicDir = rootDir.appendingPathComponent("deploy/cloudflare-worker/public")
let webAssetsDir = webPublicDir.appendingPathComponent("assets")

// 5a. favicon.png (64x64 transparent BrandMark)
let favicon = renderRGBA(size: 64) { ctx, rect in
    ctx.clear(rect)
    ctx.draw(srcBrandMark, in: rect)
}
savePNG(favicon, to: webPublicDir.appendingPathComponent("favicon.png"))

// 5b. logo-192.png (apple-touch-icon -> opaque dark plate matching iOS AppIcon)
let appleTouchIcon = renderOpaqueRGB(size: 192) { ctx, rect in
    ctx.draw(iosAppIcon, in: rect)
}
savePNG(appleTouchIcon, to: webAssetsDir.appendingPathComponent("logo-192.png"))

// 5c. logo.webp (192x192 transparent BrandMark) & app-icon.webp (192x192 enlarged squircle for Dock demo)
let cwebpPath = "/opt/homebrew/bin/cwebp"
if fm.isExecutableFile(atPath: cwebpPath) {
    let tmpDir = URL(fileURLWithPath: NSTemporaryDirectory())
    let tmpMarkPNG = tmpDir.appendingPathComponent("openuu-logo-\(UUID().uuidString).png")
    let tmpAppPNG = tmpDir.appendingPathComponent("openuu-appicon-\(UUID().uuidString).png")

    let webMark = renderRGBA(size: 192) { ctx, rect in
        ctx.clear(rect)
        ctx.draw(srcBrandMark, in: rect)
    }
    let webAppIcon = renderRGBA(size: 192) { ctx, rect in
        ctx.clear(rect)
        ctx.draw(squircleCrop, in: rect)
    }
    savePNG(webMark, to: tmpMarkPNG)
    savePNG(webAppIcon, to: tmpAppPNG)

    let logoWebpURL = webAssetsDir.appendingPathComponent("logo.webp")
    let appIconWebpURL = webAssetsDir.appendingPathComponent("app-icon.webp")
    if runProcess(cwebpPath, ["-quiet", "-lossless", tmpMarkPNG.path, "-o", logoWebpURL.path]) == 0 {
        print("  -> Wrote \(logoWebpURL.path) (192x192 transparent BrandMark)")
    }
    if runProcess(cwebpPath, ["-quiet", "-lossless", tmpAppPNG.path, "-o", appIconWebpURL.path]) == 0 {
        print("  -> Wrote \(appIconWebpURL.path) (192x192 enlarged AppIcon squircle)")
    }
    try? fm.removeItem(at: tmpMarkPNG)
    try? fm.removeItem(at: tmpAppPNG)
} else {
    print("  -> Skipped .webp generation (cwebp not found)")
}

print("\nAll macOS, iOS, Android, Windows & Web brand icons synced successfully!")
