import Foundation
import IOKit

/// Errors that can occur while enumerating USB devices.
enum USBEnumerationError: Error, CustomStringConvertible {
    case failedToCreateIterator
    case failedToReadProperties

    var description: String {
        switch self {
        case .failedToCreateIterator:
            return "Failed to create IOKit registry iterator"
        case .failedToReadProperties:
            return "Failed to read device properties"
        }
    }
}

/// Enumerates USB devices using IOKit.
enum USBEnumerator {
    /// Discovers all USB devices attached to the system.
    ///
    /// - Returns: An array of `USBDevice` values sorted by bus and device address.
    static func enumerateDevices() throws -> [USBDevice] {
        var iterator: io_iterator_t = 0
        let result = IORegistryCreateIterator(
            kIOMainPortDefault,
            kIOUSBPlane,
            IOOptionBits(kIORegistryIterateRecursively),
            &iterator
        )

        guard result == KERN_SUCCESS, iterator != 0 else {
            throw USBEnumerationError.failedToCreateIterator
        }

        defer { IOObjectRelease(iterator) }

        var devices: [USBDevice] = []
        while true {
            let service = IOIteratorNext(iterator)
            guard service != 0 else { break }
            defer { IOObjectRelease(service) }

            // Focus on modern IOUSBHostDevice entries. Some older systems may use
            // IOUSBDevice, but on macOS 11+ the host stack exposes IOUSBHostDevice.
            guard IOObjectConformsTo(service, "IOUSBHostDevice") != 0 else { continue }

            var propertiesRef: Unmanaged<CFMutableDictionary>?
            let propsResult = IORegistryEntryCreateCFProperties(
                service,
                &propertiesRef,
                kCFAllocatorDefault,
                0
            )

            guard propsResult == KERN_SUCCESS,
                  let properties = propertiesRef?.takeRetainedValue() as? [String: Any]
            else {
                throw USBEnumerationError.failedToReadProperties
            }

            if let device = USBDevice(service: service, properties: properties) {
                devices.append(device)
            }
        }

        return devices.sorted {
            if $0.bus != $1.bus { return $0.bus < $1.bus }
            return $0.address < $1.address
        }
    }
}
