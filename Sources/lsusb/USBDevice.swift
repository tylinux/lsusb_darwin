import Foundation
import IOKit

/// Represents a USB device discovered via IOKit.
struct USBDevice {
    /// IOKit registry entry ID, used to uniquely identify the device.
    let registryID: UInt64

    /// USB bus number (top 8 bits of `locationID`).
    let bus: Int

    /// USB device address on the bus ("USB Address" property).
    let address: Int

    /// USB vendor ID.
    let vendorID: Int

    /// USB product ID.
    let productID: Int

    /// Device release number (bcdDevice).
    let deviceVersion: Int?

    /// USB specification version (bcdUSB).
    let usbVersion: Int?

    /// Device class / subclass / protocol.
    let deviceClass: Int?
    let deviceSubClass: Int?
    let deviceProtocol: Int?

    /// Raw `locationID` from IOKit.
    let locationID: UInt32

    /// Human-readable vendor name.
    let vendorName: String?

    /// Human-readable product name.
    let productName: String?

    /// Serial number string.
    let serialNumber: String?

    /// Link/device speed string.
    let speed: String?

    /// Power information, in milliamps when available.
    let power: Int?

    /// Parent registry entry ID in the `IOUSB` plane; `nil` for root hubs/controllers.
    let parentRegistryID: UInt64?

    /// Connected hub port number, when available.
    let portNumber: Int?

    /// Raw registry properties, kept for verbose output.
    let rawProperties: [String: Any]

    /// Linux `lsusb`-style display name.
    var displayName: String {
        let vendor = vendorName ?? ""
        let product = productName ?? ""
        let parts = [vendor, product].filter { !$0.isEmpty }
        return parts.isEmpty ? "" : parts.joined(separator: " ")
    }
}

extension USBDevice {
    /// Parses an IOKit registry entry into a `USBDevice`.
    ///
    /// - Parameters:
    ///   - service: The IOKit registry entry (`io_registry_entry_t`).
    ///   - properties: The dictionary returned by `IORegistryEntryCreateCFProperties`.
    /// - Returns: A parsed `USBDevice`, or `nil` if required fields are missing.
    init?(service: io_registry_entry_t, properties: [String: Any]) {
        guard let vendorID = USBDevice.int(from: properties[USBPropertyKeys.idVendor]),
              let productID = USBDevice.int(from: properties[USBPropertyKeys.idProduct]),
              let locationID = USBDevice.uint32(from: properties[USBPropertyKeys.locationID])
        else {
            return nil
        }

        self.registryID = {
            var id: UInt64 = 0
            IORegistryEntryGetRegistryEntryID(service, &id)
            return id
        }()

        self.locationID = locationID
        self.bus = Int((locationID >> 24) & 0xFF)
        self.address = USBDevice.int(from: properties[USBPropertyKeys.usbAddress]) ?? 0

        self.vendorID = vendorID
        self.productID = productID
        self.deviceVersion = USBDevice.int(from: properties[USBPropertyKeys.bcdDevice])
        self.usbVersion = USBDevice.int(from: properties[USBPropertyKeys.bcdUSB])
        self.deviceClass = USBDevice.int(from: properties[USBPropertyKeys.bDeviceClass])
        self.deviceSubClass = USBDevice.int(from: properties[USBPropertyKeys.bDeviceSubClass])
        self.deviceProtocol = USBDevice.int(from: properties[USBPropertyKeys.bDeviceProtocol])

        self.vendorName = USBDevice.string(from: properties[USBPropertyKeys.vendorName])
            ?? USBDevice.string(from: properties[USBPropertyKeys.manufacturer])
        self.productName = USBDevice.string(from: properties[USBPropertyKeys.productName])
            ?? USBDevice.string(from: properties[USBPropertyKeys.product])
        self.serialNumber = USBDevice.string(from: properties[USBPropertyKeys.serialNumber])

        self.speed = USBDevice.string(from: properties[USBPropertyKeys.usbLinkSpeed])
            ?? USBDevice.string(from: properties[USBPropertyKeys.usbSpeed])
            ?? USBDevice.string(from: properties[USBPropertyKeys.deviceSpeed])

        self.power = USBDevice.int(from: properties[USBPropertyKeys.powerAllocated])
            ?? USBDevice.int(from: properties[USBPropertyKeys.busPowerAvailable])

        self.rawProperties = properties

        // Resolve parent and port information from the IOUSB plane.
        var parentService: io_registry_entry_t = 0
        let parentResult = IORegistryEntryGetParentEntry(service, kIOUSBPlane, &parentService)
        if parentResult == KERN_SUCCESS, parentService != 0 {
            var parentID: UInt64 = 0
            IORegistryEntryGetRegistryEntryID(parentService, &parentID)
            self.parentRegistryID = parentID
            IOObjectRelease(parentService)
        } else {
            self.parentRegistryID = nil
        }

        self.portNumber = USBDevice.int(from: properties["PortNum"])
            ?? USBDevice.int(from: properties["usb-port-number"])
    }

    // MARK: - Helpers

    private static func int(from value: Any?) -> Int? {
        guard let value = value else { return nil }
        if let number = value as? NSNumber {
            return number.intValue
        }
        if let string = value as? String {
            return Int(string)
        }
        return nil
    }

    private static func uint32(from value: Any?) -> UInt32? {
        guard let value = value else { return nil }
        if let number = value as? NSNumber {
            return number.uint32Value
        }
        if let string = value as? String {
            return UInt32(string)
        }
        return nil
    }

    private static func string(from value: Any?) -> String? {
        guard let value = value else { return nil }
        if let string = value as? String, !string.isEmpty {
            return string
        }
        return nil
    }
}
