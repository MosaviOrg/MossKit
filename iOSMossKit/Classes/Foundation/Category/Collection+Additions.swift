//
//  Collection+Additions.swift
//  MOSS
//

import Foundation
import CoreGraphics

// MARK: JSON
extension Collection {

    /// Convert a collection to a string.
    /// If an error happened, It would return nil.
    public var jsonString: String? {
        switch self {
        case let str as String:
            return str
        case _ as [Any]:
            return try? getJSONString()
        case _ as [AnyHashable: Any]:
            return try? getJSONString()
        default:
            return nil
        }
    }

    /// Convert a collection to a string
    /// - Parameter prettyPrinted: Like JSONSerialization.WritingOptions
    /// - Returns: A string
    public func getJSONString(prettyPrinted: Bool = false) throws -> String {
        guard JSONSerialization.isValidJSONObject(self) else {
            throw JSONError.invalidJSON
        }
        var options = JSONSerialization.WritingOptions()
        if prettyPrinted {
            options.insert(.prettyPrinted)
        }
        let jsonData = try JSONSerialization.data(withJSONObject: self, options: options)
        guard let jsonString = String(data: jsonData, encoding: .utf8) else {
            throw JSONError.invalidString
        }
        return jsonString
    }
}

// MARK: - JSONStringConvertible
public protocol JSONStringConvertible {

    /// JSON object when formmating.
    /// Rule 1: For Collection type, return the elements array or dictionary.
    /// Rule 2: For numberic type, return number itself. For NaN (not a number), return "nan".
    /// Rule 3: For boolean type, return boolean type itself.
    /// Rule 4: For other type, return `description`.
    /// - Note: To customize the JSON output when converting, even like `UIColor`, you can implements and provide your own String.
    var safeJSONObject: JSONStringConvertible { get }
}
// Any Boolean type, return self
extension Bool: JSONStringConvertible {
    public var safeJSONObject: JSONStringConvertible {
        return self
    }
}
// Any Integer type, return self
extension JSONStringConvertible where Self: BinaryInteger {
    public var safeJSONObject: JSONStringConvertible {
        return self
    }
}
// Any ObjectiveCBridgeable to NSNumber (See Swift Standard Library source code)
extension Int8: JSONStringConvertible {}
extension UInt8: JSONStringConvertible {}
extension Int16: JSONStringConvertible {}
extension UInt16: JSONStringConvertible {}
extension Int32: JSONStringConvertible {}
extension UInt32: JSONStringConvertible {}
extension Int64: JSONStringConvertible {}
extension UInt64: JSONStringConvertible {}
extension Int: JSONStringConvertible {}
extension UInt: JSONStringConvertible {}
// Any Floating type, need NaN check
extension JSONStringConvertible where Self: FloatingPoint {
    public var safeJSONObject: JSONStringConvertible {
        if isNaN {
            return "nan"
        } else {
            return self
        }
    }
}
extension NSNumber: JSONStringConvertible {
    public var safeJSONObject: JSONStringConvertible {
        if self.isNaN {
            return "nan"
        } else {
            return self
        }
    }
}
// Any ObjectiveCBridgeable to NSNumber (See Swift Standard Library source code)
extension Float: JSONStringConvertible {}
extension Double: JSONStringConvertible {}
extension CGFloat: JSONStringConvertible {}
// Collection
extension Array: JSONStringConvertible {
    public var safeJSONObject: JSONStringConvertible {
        var array: [JSONStringConvertible] = []
        forEach { element in
            if let json = element as? JSONStringConvertible {
                // Dynamic Dispatch
                array.append(json.safeJSONObject)
            } else if let json = element as? CustomStringConvertible {
                // Static Dispatch
                array.append(json.description)
            }
        }
        return array
    }
}
extension Dictionary: JSONStringConvertible {
    public var safeJSONObject: JSONStringConvertible {
        var dictionary: [AnyHashable: JSONStringConvertible] = [:]
        forEach { key, value in
            if let json = value as? JSONStringConvertible {
                // Dynamic Dispatch
                dictionary.updateValue(json.safeJSONObject, forKey: key)
            } else if let json = value as? CustomStringConvertible {
                // Static Dispatch
                dictionary.updateValue(json.description, forKey: key)
            }
        }
        return dictionary
    }
}
extension String: JSONStringConvertible {
    public var safeJSONObject: JSONStringConvertible {
        return self
    }
}
