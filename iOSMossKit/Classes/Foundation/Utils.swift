//
//  Utils.swift
//  MOSS
//

import Foundation

public enum JSONError: Error {
    case invalidJSON
    case invalidString
}

/// Check param is an empty string or not
public func isEmptyString(_ string: Any?) -> Bool {
    guard let value = optionalCast(string) else {
        return true
    }
    guard let string = value as? String else {
        return true
    }
    return string.isEmpty
}

/// Check param is an empty array or not
public func isEmptyArray(_ array: Any?) -> Bool {
    guard let value = optionalCast(array) else {
        return true
    }
    guard let array = value as? [Any] else {
        return true
    }
    return array.isEmpty
}

/// Check param is an empty dictionary or not
public func isEmptyDictionary(_ dictionary: Any?) -> Bool {
    guard let value = optionalCast(dictionary) else {
        return true
    }
    guard let dictionary = value as? [AnyHashable: Any] else {
        return true
    }
    return dictionary.isEmpty
}

public func optionalCast<T>(_ value: T) -> T? {
    let object = value as AnyObject?
    switch object {
    case .none:
        return nil
    case .some(let castObject):
        return (castObject as? T)
    }
}

public let HTTP_URL_REGEX_STRING = #"(http[s]?://|www\.)(?:[a-zA-Z]|[0-9]|[$-_@.&+]|[!*'(),]|(?:%[0-9a-fA-F][0-9a-fA-F]))+(?:#[a-zA-Z0-9_-]*)?(?<![.,;'\<\>\(\)\[\]])"#
