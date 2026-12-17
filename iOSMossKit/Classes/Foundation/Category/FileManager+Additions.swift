//
//  FileManager+Additions.swift
//  MOSS
//

import Foundation

public extension FileManager {

    /// Returns the sandbox Documents directory path.
    /// Usage: `FileManager.default.documentDirectory`
    /// - Returns: `/Users/...../Application/Documents`
    public var documentDirectory: String {
        let documentDirectoryURL = urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentDirectoryURL.path
    }

    /// Sandbox caches directory path
    public var cachesDirectory: String {
        let cachesDirectoryURL = urls(for: .cachesDirectory, in: .userDomainMask).first!
        return cachesDirectoryURL.path
    }

    /// Moves a file to the destination and creates the destination directory when needed.
    /// - Parameters:
    ///   - sourcePath: The source file path.
    ///   - destinationPath: The destination file path.
    public func moveItem(at sourcePath: String, to destinationPath: String) throws {
        let destinationURL = URL(fileURLWithPath: destinationPath)
        let destinationDirectory = destinationURL.deletingLastPathComponent().path

        // Check whether the destination directory exists.
        if !fileExists(atPath: destinationDirectory) {
            // Create the destination directory.
            try createDirectory(atPath: destinationDirectory, withIntermediateDirectories: true, attributes: nil)
        }

        // Move the file.
        try moveItem(atPath: sourcePath, toPath: destinationPath)
    }

    /// Copies a file to the destination and creates the destination directory when needed.
    /// - Parameters:
    ///   - sourcePath: The source file path.
    ///   - destinationPath: The destination file path.
    public func copyItem(at sourcePath: String, to destinationPath: String) throws {
        let destinationURL = URL(fileURLWithPath: destinationPath)
        let destinationDirectory = destinationURL.deletingLastPathComponent().path

        // Check whether the destination directory exists.
        if !fileExists(atPath: destinationDirectory) {
            // Create the destination directory.
            try createDirectory(atPath: destinationDirectory, withIntermediateDirectories: true, attributes: nil)
        }

        // Copy the file.
        try copyItem(atPath: sourcePath, toPath: destinationPath)
    }

    /// Returns a path relative to the sandbox home directory.
    /// - Parameter path: A file path without a `file://` prefix.
    /// - Returns: A relative path such as `Application/Documents`.
    static func getRelativePath(_ path: String) -> String {
        // Resolve the sandbox home directory.
        let homeDir = NSHomeDirectory()
        // Device paths may include `/private`, which is not needed when rebuilding the path.
        let temp = path.replacingOccurrences(of: "^/private", with: "", options: .regularExpression)
        return temp.replacingOccurrences(of: homeDir + "/", with: "")
    }

    /// Returns an absolute path relative to the sandbox home directory.
    static func getAbsolutePath(_ path: String) -> String {
        // Resolve the sandbox home directory.
        let homeDir = NSHomeDirectory()
        return homeDir + "/" + path
    }

    /// Returns a file's size in bytes.
    static func getFileSize(_ url: URL) -> Int64? {
        do {
            let fileAttributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = fileAttributes[FileAttributeKey.size] as? Int64 {
                return fileSize
            } else {
                return nil
            }
        } catch {
            print("Error retrieving file size: \(error)")
            return nil
        }
    }

    /// Formats values above 100 KB as MB and smaller values as KB.
    static func formatFileSize(_ size: Int64) -> String {
        if size > 1024 * 100 { // > 100KB
            let fileSizeInMB = Double(size) / (1024 * 1024)
            return String(format: "%.2f MB", fileSizeInMB)
        } else {
            let fileSizeInKB = Double(size) / (1024)
            return String(format: "%.2f KB", fileSizeInKB)
        }
    }

    /// Returns a named temporary subdirectory and creates it when needed.
    func temporaryDirectory(named directoryName: String) throws -> URL {
        let directoryURL = temporaryDirectory.appendingPathComponent(
            directoryName,
            isDirectory: true
        )
        try createDirectory(
            at: directoryURL,
            withIntermediateDirectories: true
        )
        return directoryURL
    }

    /// Generates a unique file URL inside a named temporary subdirectory.
    func uniqueTemporaryFileURL(
        inDirectoryNamed directoryName: String,
        fileName: String? = nil,
        pathExtension: String? = nil
    ) throws -> URL {
        let directoryURL = try temporaryDirectory(named: directoryName)
        let fileName = fileName?.trimmingCharacters(
            in: .whitespacesAndNewlines
        ) ?? ""
        let uniqueFileName = fileName.isEmpty
            ? UUID().uuidString
            : UUID().uuidString + "_" + fileName
        let fileURL = directoryURL.appendingPathComponent(
            uniqueFileName,
            isDirectory: false
        )

        guard let pathExtension, !pathExtension.isEmpty else {
            return fileURL
        }
        return fileURL.appendingPathExtension(pathExtension)
    }
}
