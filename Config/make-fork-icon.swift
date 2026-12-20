#!/usr/bin/env swift
// Generates Limelight/Images.xcassets/AppIconFork.appiconset: the upstream
// Moonlight icon with a round pampanet.org badge in the bottom-right corner,
// so the personal build is easy to tell apart from the App Store app.
//
// Config/Fork.xcconfig selects it via ASSETCATALOG_COMPILER_APPICON_NAME.
// Re-run after upstream changes its icon (fastlane ios sync_upstream does):
//
//   swift Config/make-fork-icon.swift [repo-root]

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let root = URL(fileURLWithPath: CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : FileManager.default.currentDirectoryPath)
let baseURL = root.appendingPathComponent("Limelight/Images.xcassets/AppIcon.appiconset/1024x icon.png")
let logoURL = root.appendingPathComponent("Config/branding/pampanet-logo-512.png")
let outDir = root.appendingPathComponent("Limelight/Images.xcassets/AppIconFork.appiconset")
let outName = "AppIconFork-1024.png"

func fail(_ msg: String) -> Never {
    FileHandle.standardError.write((msg + "\n").data(using: .utf8)!)
    exit(1)
}

func loadImage(_ url: URL) -> CGImage {
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
        fail("Cannot read \(url.path)")
    }
    return img
}

let base = loadImage(baseURL)
let logo = loadImage(logoURL)

let size = 1024
let s = CGFloat(size)
let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
// No alpha channel: App Store Connect rejects 1024px icons with transparency.
guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                          bytesPerRow: 0, space: sRGB,
                          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
    fail("Cannot create drawing context")
}
ctx.interpolationQuality = .high
ctx.draw(base, in: CGRect(x: 0, y: 0, width: s, height: s))

// Badge geometry (CoreGraphics origin is bottom-left). The center sits close
// enough to the corner to read as a corner badge, but the whole circle stays
// inside the iOS squircle mask (corner radius ~22.4% of the icon) so the
// home screen never clips it.
let radius: CGFloat = 0.176 * s          // ~180 px
let ring: CGFloat = 0.014 * s            // white outline, ~14 px
let center = CGPoint(x: 0.805 * s, y: 0.195 * s)

func circle(_ r: CGFloat) -> CGRect {
    CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r)
}

// White ring with a soft drop shadow, to separate the badge from the icon.
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -0.006 * s), blur: 0.02 * s,
              color: CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 0.35))
ctx.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
ctx.fillEllipse(in: circle(radius))
ctx.restoreGState()

// Logo clipped to a circle. The logo's "P" fits within a circle of radius
// ~235 px around the center of the 512 px artwork; map that onto the badge.
let inner = radius - ring
let logoScale = inner / (0.46 * CGFloat(logo.width))
let logoSide = CGFloat(logo.width) * logoScale
ctx.saveGState()
ctx.addEllipse(in: circle(inner))
ctx.clip()
ctx.draw(logo, in: CGRect(x: center.x - logoSide / 2, y: center.y - logoSide / 2,
                          width: logoSide, height: logoSide))
ctx.restoreGState()

guard let out = ctx.makeImage() else { fail("Cannot render icon") }

try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
let pngURL = outDir.appendingPathComponent(outName)
guard let dest = CGImageDestinationCreateWithURL(pngURL as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    fail("Cannot write \(pngURL.path)")
}
CGImageDestinationAddImage(dest, out, nil)
guard CGImageDestinationFinalize(dest) else { fail("Cannot write \(pngURL.path)") }

// Single-size icon: actool derives every iPhone/iPad size from the 1024 px image.
let contents = """
{
  "images" : [
    {
      "filename" : "\(outName)",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}

"""
try contents.write(to: outDir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
print("Wrote \(pngURL.path)")
