//
//  ServiceCenter.swift
//  MOSS
//

import Foundation

/// Root protocol for services registered with ``ServiceCenter``.
/// - Note: Define an application-specific protocol that inherits from this protocol.
public protocol MSServiceProtocol {
    /// Called after the service instance is initialized for the first time.
    func onServiceInit()
}

/// Base class for service implementations registered with ``ServiceCenter``.
/// - Note: A service must inherit from this class and conform to an
///   application-specific protocol that inherits from ``MSServiceProtocol``.
open class MSService {
    required public init() {}
}

/// Service management Center
open class ServiceCenter {
    static public let shared = ServiceCenter()

    private var registry = [String: MSService.Type]()
    private var instances = [String: Any]()
    private let lock = NSRecursiveLock()

    private init() {}

    /// Register Service
    /// - Parameters:
    ///   - serviceClass: Service Class must be subclass of ``MSService``
    ///   - protocolType: Protocol must confirm ``MSServiceProtocol``
    public func register<ServiceType: MSService, ProtocolType>(_ serviceClass: ServiceType.Type, for protocolType: ProtocolType.Type) {
        lock.lock()
        defer { lock.unlock() }
        registry["\(protocolType.self)"] = serviceClass
    }

    /// Get Service Class
    /// - Parameter protocolType: Protocol must confirm ``MSServiceProtocol``
    /// - Returns: Result is sub class of ``MSService``
    public func getService<ProtocolType>(_ protocolType: ProtocolType.Type) -> MSService.Type? {
        lock.lock()
        defer { lock.unlock() }
        return registry["\(protocolType)"]
    }

    /// Get Service Instance
    /// - Parameter protocolType: Protocol must confirm ``MSServiceProtocol``
    /// - Returns: Result is the instance of ``MSServiceProtocol``
    public func getServiceInstance<ProtocolType>(_ protocolType: ProtocolType.Type) -> ProtocolType? {
        let key = "\(protocolType)"
        lock.lock()
        defer { lock.unlock() }
        // Return an existing service instance.
        if let instance = instances[key] as? ProtocolType {
            return instance
        }
        // Resolve the registered service class.
        guard let serviceClass = registry[key] else {
            return nil
        }
        // Initialize and retain the service instance.
        guard let instance = serviceClass.init() as? ProtocolType else {
            return nil
        }
        instances[key] = instance
        if let service = instance as? MSServiceProtocol {
            service.onServiceInit()
        }
        return instance
    }
}
