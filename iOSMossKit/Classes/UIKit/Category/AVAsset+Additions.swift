//
//  AVAsset+Additions.swift
//  Pods
//

import AVFoundation
import UIKit

public extension AVAsset {
    var durationInSeconds: Int {
        return Int(ceil(CMTimeGetSeconds(self.duration)))
    }

    func generateThumbnail(completion: @escaping (UIImage?) -> Void) {
        let imageGenerator = AVAssetImageGenerator(asset: self)
        imageGenerator.appliesPreferredTrackTransform = true
        let time = CMTime(seconds: 1.0, preferredTimescale: 600)

        imageGenerator.generateCGImagesAsynchronously(forTimes: [NSValue(time: time)]) { _, image, _, _, error in
            guard let cgImage = image, error == nil else {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            let uiImage = UIImage(cgImage: cgImage)
            DispatchQueue.main.async {
                completion(uiImage)
            }
        }
    }
}
