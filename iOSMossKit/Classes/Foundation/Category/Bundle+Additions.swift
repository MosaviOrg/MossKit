//
//  Bundle+Additions.swift
//  MOSS
//

import Foundation

extension Bundle {
    public static func infoValue<T>(forKey key: String) -> T? {
        guard let infoDictionary: [String: Any] = Bundle.main.infoDictionary else { return nil }
        guard let value: T = infoDictionary[key] as? T else { return nil }

        return value
    }
}
