//
//  Dictionary+Additions.swift
//  MOSS
//

import Foundation

public protocol DictionaryProtocol: Collection {
    associatedtype Key: Hashable
    associatedtype Value
}
extension Dictionary: DictionaryProtocol {
    public typealias Key = Key
    public typealias Value = Value
}

extension DictionaryProtocol {

    // MARK: URL Query

    /// The URL Query string
    /// - Parameter sorted: sorted by alpha order
    /// - Returns: Query String
    public func urlQueryString(sorted: Bool = false) -> String? {
        guard let dict = self as? [String: Value] else { return nil }
        var items = [String]()
        items.reserveCapacity(dict.count)
        if sorted {
            let sortedDict = dict.sorted { $0.key < $1.key }
            sortedDict.forEach { key, value in
                let item = "\(key)=\(String(describing: value))"
                items.append(item)
            }
        } else {
            dict.forEach { key, value in
                let item = "\(key)=\(String(describing: value))"
                items.append(item)
            }
        }
        return items.joined(separator: "&")
    }

    /// The URL Query string
    public var urlQueryString: String? {
        guard let dict = self as? [Key: Value] else { return nil }
        var items = [String]()
        items.reserveCapacity(dict.count)
        dict.forEach { key, value in
            let item = "\(key)=\(value)"
            items.append(item)
        }
        return items.joined(separator: "&")
    }

    /// The URL Query string which been encoded
    public var urlEncodeQueryString: String? {
        guard let dict = self as? [Key: Value] else { return nil }
        var items = [String]()
        items.reserveCapacity(dict.count)
        dict.forEach { key, value in
            if let encodeKey = "\(key)".urlEncoded,
                let encodeValue = "\(value)".urlEncoded {
                let item = "\(encodeKey)=\(encodeValue)"
                items.append(item)
            }
        }
        return items.joined(separator: "&")
    }

    // MARK: Convenient Function

    /// Returns the `Int32` value for key, or default value when not found.
    public func int32(forKey key: Key, default defaultValue: Int32 = 0) -> Int32 {
        guard let dictionary = self as? [Key: Value] else {
            return defaultValue
        }
        guard let value = dictionary[key] else {
            return defaultValue
        }
        if let number = value as? NSNumber {
            return number.int32Value
        } else if let string = value as? NSString {
            return string.intValue
        } else {
            return defaultValue
        }
    }

    /// Returns the `Int64` value for key, or default value when not found.
    public func int64(forKey key: Key, default defaultValue: Int64 = 0) -> Int64 {
        guard let dictionary = self as? [Key: Value] else {
            return defaultValue
        }
        guard let value = dictionary[key] else {
            return defaultValue
        }
        if let number = value as? NSNumber {
            return number.int64Value
        } else if let string = value as? NSString {
            return string.longLongValue
        } else {
            return defaultValue
        }
    }

    /// Returns the `Float` value for key, or default value when not found.
    public func float(forKey key: Key, default defaultValue: Float = 0.0) -> Float {
        guard let dictionary = self as? [Key: Value] else {
            return defaultValue
        }
        guard let value = dictionary[key] else {
            return defaultValue
        }
        if let number = value as? NSNumber {
            return number.floatValue
        } else if let string = value as? NSString {
            return string.floatValue
        } else {
            return defaultValue
        }
    }

    /// Returns the `Double` value for key, or default value when not found.
    public func double(forKey key: Key, default defaultValue: Double = 0.0) -> Double {
        guard let dictionary = self as? [Key: Value] else {
            return defaultValue
        }
        guard let value = dictionary[key] else {
            return defaultValue
        }
        if let number = value as? NSNumber {
            return number.doubleValue
        } else if let string = value as? NSString {
            return string.doubleValue
        } else {
            return defaultValue
        }
    }

    /// Returns the `String` value for key, or default value when not found.
    public func string(forKey key: Key, default defaultValue: String? = nil) -> String? {
        guard let dictionary = self as? [Key: Value] else {
            return defaultValue
        }
        guard let value = dictionary[key] else {
            return defaultValue
        }
        if let string = value as? String {
            return string
        } else if let number = value as? NSNumber {
            return number.stringValue
        } else {
            return defaultValue
        }
    }

    /// Returns the `Array` value for key, or default value when not found.
    /// - Note: This is generic function, you should provide the type during declaration, like `let array: [String]? = dict.array(forKey:"key")`
    public func array<T>(forKey key: Key, default defaultValue: [T]? = nil) -> [T]? {
        guard let dictionary = self as? [Key: Value] else {
            return defaultValue
        }
        guard let value = dictionary[key] else {
            return defaultValue
        }
        if let array = value as? [T] {
            return array
        } else {
            return defaultValue
        }
    }

    /// Returns the `Dictionary` value for key, or default value when not found. This is the non-optional version.
    /// - Note:This is generic function, you should provide the type during declaration. like `let dict: [String: Any]? = dict.dictionary(forKey:"key")`
    public func dictionary<K, V>(forKey key: Key, default defaultValue: [K: V]? = nil) -> [K: V]? {
        guard let dictionary = self as? [Key: Value] else {
            return defaultValue
        }
        guard let value = dictionary[key] else {
            return defaultValue
        }
        if let dictionary = value as? [K: V] {
            return dictionary
        } else {
            return defaultValue
        }
    }

    /// Returns the object for key, or default value when not found. This is the non-optional version.
    /// - Note:This is generic function, you should provide the type during declaration. like `let object: NSObject? = dict.object(forKey:"key")`
    public func object<T>(forKey key: Key, default defaultValue: T? = nil) -> T? {
        guard let dictionary = self as? [Key: Value] else {
            return defaultValue
        }
        guard let value = dictionary[key] else {
            return defaultValue
        }
        if let object = value as? T {
            return object
        } else {
            return defaultValue
        }
    }
}
