//
//  NSNumber+Additions.swift
//  MOSS
//

import Foundation

extension NSNumber {
    /// This property is `true` for both quiet and signaling NaNs (Not a Number).
    public var isNaN: Bool {
        return self.doubleValue.isNaN
    }
}
