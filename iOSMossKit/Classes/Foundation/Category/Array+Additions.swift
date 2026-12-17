//
//  Array+Additions.swift
//  MOSS
//

import Foundation

extension Array {
    /// Merges two arrays and removes duplicate values.
    public static func concat<T: Hashable>(value1: [T], value2: [T]) -> [T] {
        let set = Set(value1 + value2)
        return [T](set)
    }
    /// Returns values from `origin` that are not present in `value`.
    /// - Parameters:
    ///   - origin: The source array.
    ///   - value: Values to exclude.
    /// - Returns: The set difference as an array.
    public static func difference<T: Hashable>(origin: [T], value: [T]) -> [T] {
        let set = Set(origin).subtracting(value)
        return [T](set)
    }

    /// Split array into chunks of the size
    /// - Parameter size: The size of each chunk. Must be greater than 0
    /// - Returns: An array of arrays
    public func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else {
            fatalError("Size must be greater than 0")
        }
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }

    /// Safe get value function
    /// - Parameter index: Int
    /// - Returns: Element, maybe nil
    public func value(of index: Int) -> Element? {
        if index < 0 || index >= count {
            return nil
        }
        return self[index]
    }

    public mutating func setValue(of index: Int, value: Element?) {
        if index < 0 || index >= count {
            return
        }
        if let value {
            self[index] = value
        } else {
            self.remove(at: index)
        }
    }

    /// Append a single optional element if it's not nil
    /// - Parameter element: An optional element to append
    public mutating func appendOptional(_ element: Element?) {
        if let element = element {
            self.append(element)
        }
    }

    /// Append optional array contents
    /// - Parameter array: An optional array of elements to append
    public mutating func appendOptional(contentsOf array: [Element?]?) {
        if let array = array {
            self.append(contentsOf: array.compactMap { $0 })
        }
    }
}
