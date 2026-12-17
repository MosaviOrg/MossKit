//
//  URL+Additions.swift
//  MOSS
//

import Foundation

public extension URL {

    /// Normalize self
    func normalize() -> URL? {
        if let urlStr = Self.normalizeURL(self.absoluteString) {
            return .init(string: urlStr)
        }
        return nil
    }

    /// Returns a normalized representation of the URL.
    static func normalizeURL(_ url: String) -> String? {
        var url = url.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\\s+", with: "", options: .regularExpression)

        // Handle repeated prefixes using regex
        let protocols = ["wss://", "ws://", "http://", "https://"]
        do {
            for el in protocols {
                let regex = try NSRegularExpression(pattern: "(\(el))+", options: .caseInsensitive)
                url = regex.stringByReplacingMatches(in: url, options: [], range: NSRange(location: 0, length: url.count), withTemplate: el)
            }
        } catch {
            return nil
        }

        guard var urlComponents = URLComponents(string: url) else {
            return nil
        }
        urlComponents.path = urlComponents.path.replacingOccurrences(of: "/+", with: "/", options: .regularExpression)
        if urlComponents.path.hasSuffix("/") {
            urlComponents.path.removeLast()
        }
        if (urlComponents.port == 80 && urlComponents.scheme == "ws") ||
            (urlComponents.port == 443 && urlComponents.scheme == "wss") ||
            (urlComponents.port == 80 && urlComponents.scheme == "http") ||
            (urlComponents.port == 443 && urlComponents.scheme == "https") {
            urlComponents.port = nil
        }
        urlComponents.queryItems?.sort(by: { $0.name < $1.name })
        urlComponents.fragment = nil

        return urlComponents.url?.absoluteString.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
