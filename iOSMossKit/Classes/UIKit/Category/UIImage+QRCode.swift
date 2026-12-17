//
//  UIImage+QRCode.swift
//  MOSS
//

import UIKit
import Vision

public extension UIImage {

    /// QRCode UIImage with string, scale default is 1.0
    static func QRCodeImage(_ string: String, scale: CGFloat = 1.0) -> UIImage? {
        guard let ciImage = QRCodeCIImage(string, scale: scale) else { return nil }
        return UIImage.init(ciImage: ciImage)
    }

    /// QRCode CIImage with string, scale default is 1.0
    static func QRCodeCIImage(_ string: String, scale: CGFloat = 1.0) -> CIImage? {
        let data = string.data(using: .utf8, allowLossyConversion: false)
        let filter = CIFilter(name: "CIQRCodeGenerator")
        filter?.setValue(data, forKey: "inputMessage")
        filter?.setValue("Q", forKey: "inputCorrectionLevel")

        return filter?.outputImage?.transformed(by: .init(scaleX: scale, y: scale))
    }

    /// Read QRCode from image
    func readQRCode(completion: @escaping (String?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self,
                  let cgImage = self.cgImage else {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            let request = VNDetectBarcodesRequest { request, error in
                guard error == nil,
                      let results = request.results as? [VNBarcodeObservation],
                      let firstQRCode = results.first(where: { $0.symbology == .qr }),
                      let payloadString = firstQRCode.payloadStringValue else {
                    DispatchQueue.main.async {
                        completion(nil)
                    }
                    return
                }

                DispatchQueue.main.async {
                    completion(payloadString)
                }
            }

            request.symbologies = [.qr]

            // Handle image orientation to ensure correct QR code detection
            let orientation = CGImagePropertyOrientation(self.imageOrientation)
            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
            do {
                try handler.perform([request])
            } catch {
                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }
    }
}

// MARK: - Helper Extension
private extension CGImagePropertyOrientation {
    init(_ uiOrientation: UIImage.Orientation) {
        switch uiOrientation {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
