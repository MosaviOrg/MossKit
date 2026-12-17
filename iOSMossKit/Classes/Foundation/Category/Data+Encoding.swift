//
//  Data+Encoding.swift
//  MOSS
//
//  Adapted from nostr-sdk-ios (https://github.com/nostr-sdk/nostr-sdk-ios),
//  Sources/NostrSDK/Data+Encoding.swift, Copyright (c) 2023 Nostr SDK, used
//  under the MIT License. nostr-sdk-ios copied it from planetary-social/nos
//  (Nos/Extensions/Data+Encoding.swift, by Matthew Lorentz), whose author
//  granted permission to redistribute it under the MIT License. See
//  THIRD_PARTY_NOTICES.md. Modifications are licensed under AGPL-3.0.
//

import Foundation

enum DataError: Error {
    case generic
}

public extension Data {
    var hexString: String {
        let hexDigits = Array("0123456789abcdef".utf16)
        var hexChars = [UTF16.CodeUnit]()
        hexChars.reserveCapacity(self.count * 2)

        for byte in self {
            let (index1, index2) = Int(byte).quotientAndRemainder(dividingBy: 16)
            hexChars.append(hexDigits[index1])
            hexChars.append(hexDigits[index2])
        }

        return String(utf16CodeUnits: hexChars, count: hexChars.count)
    }

    /// Converts base two bytes to base 5
    var base5: Data {
        var outputSize = (count * 8) / 5
        if ((count * 8) % 5) != 0 {
            outputSize += 1
        }
        var outputArray: [UInt8] = []
        for idx in (0..<outputSize) {
            let quotient = (idx * 5) / 8
            let remainder = (idx * 5) % 8
            var element = self[quotient] << remainder
            element >>= 3

            if (remainder > 3) && (idx + 1 < outputSize) {
                element = element | (self[quotient + 1] >> (8 - remainder + 3))
            }

            outputArray.append(element)
        }

        return Data(outputArray)
    }

    func base8FromBase5() throws -> Data {
        let destinationBase = 8
        let startingBase = 5
        let maxValueMask: UInt32 = ((UInt32(1)) << 8) - 1
        var value: UInt32 = 0
        var bits: Int = 0
        var output = Data()

        for idx in (0..<count) {
            value = (value << startingBase) | UInt32(self[idx])
            bits += startingBase
            while bits >= destinationBase {
                bits -= destinationBase
                output.append(UInt8((value >> bits) & maxValueMask))
            }
        }

        if ((value << (destinationBase - bits)) & maxValueMask) != 0 || bits >= startingBase {
            throw DataError.generic
        }

        return output
    }
}
