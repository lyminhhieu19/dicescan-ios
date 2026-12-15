import Foundation
import CoreMedia
import CoreVideo
import CoreImage
import CoreGraphics

final class FrameScanner {
    private let ciContext = CIContext(options: [.useSoftwareRenderer: false])
    private let targetWidth = 480

    /// Lay CGImage tu sample buffer (goi dong bo tren queue cua ReplayKit).
    func cgImage(from sampleBuffer: CMSampleBuffer) -> CGImage? {
        guard let pb = CMSampleBufferGetImageBuffer(sampleBuffer) else { return nil }
        let ci = CIImage(cvPixelBuffer: pb)
        return ciContext.createCGImage(ci, from: ci.extent)
    }

    /// Thu nho ve be rong 480 roi chay detector.
    func detect(cgImage: CGImage) -> DiceDetection? {
        let W = targetWidth
        let ratio = Double(W) / Double(max(1, cgImage.width))
        let H = max(1, Int((Double(cgImage.height) * ratio).rounded()))
        var gray = [UInt8](repeating: 0, count: W * H)
        let cs = CGColorSpaceCreateDeviceGray()
        gray.withUnsafeMutableBytes { raw in
            guard let base = raw.baseAddress else { return }
            guard let ctx = CGContext(
                data: base,
                width: W,
                height: H,
                bitsPerComponent: 8,
                bytesPerRow: W,
                space: cs,
                bitmapInfo: CGImageAlphaInfo.none.rawValue
            ) else { return }
            ctx.interpolationQuality = .medium
            ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: W, height: H))
        }
        return DiceDetector.analyze(gray: gray, W: W, H: H)
    }
}
