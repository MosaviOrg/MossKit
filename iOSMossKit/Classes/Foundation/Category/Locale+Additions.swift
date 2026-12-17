//
//  Locale+Additions.swift
//  MOSS
//

import Foundation

public extension Locale {
    private enum Keys: String {
        case kCFLocaleLanguageCodeKey
        case kCFLocaleCountryCodeKey
        case kCFLocaleScriptCodeKey
    }

    /// Returns ordered list of preffered language codes detected from iOS language settings.
    /// Adapted from CrowdinSDK (MIT License); see THIRD_PARTY_NOTICES.md.
    static var preferredLocalizations: [String] {
        let localizations: [String] = Locale.preferredLanguages.compactMap({
            var components = Locale.components(fromIdentifier: $0)
            if let regionCode = Locale.current.regionCode, let countryCode = components[Keys.kCFLocaleCountryCodeKey.rawValue], regionCode == countryCode {
                components[Keys.kCFLocaleCountryCodeKey.rawValue] = nil
            }
            return Locale.identifier(fromComponents: components).replacingOccurrences(of: "_", with: "-")
        })

        return localizations
    }
}
