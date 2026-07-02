import Foundation

/// Formats USB devices in the style of Linux `lsusb`.
enum LinuxFormatter {
    /// Default `lsusb` one-line output for each device.
    static func formatDefault(_ devices: [USBDevice]) -> String {
        devices.map { device in
            let name = device.displayName
            let idPart = "ID \(hex(device.vendorID, 4)):\(hex(device.productID, 4))"
            let suffix = name.isEmpty ? "" : " \(name)"
            return "Bus \(decimal(device.bus, 3)) Device \(decimal(device.address, 3)): \(idPart)\(suffix)"
        }.joined(separator: "\n")
    }

    /// Verbose output for each device.
    static func formatVerbose(_ devices: [USBDevice]) -> String {
        devices.map { formatDeviceVerbose($0) }.joined(separator: "\n\n")
    }

    // MARK: - Private

    private static func formatDeviceVerbose(_ device: USBDevice) -> String {
        var lines: [String] = []

        lines.append("Bus \(decimal(device.bus, 3)) Device \(decimal(device.address, 3)): ID \(hex(device.vendorID, 4)):\(hex(device.productID, 4)) \(device.displayName)")

        if let vendor = device.vendorName {
            lines.append("  Vendor Name: \(vendor)")
        }
        if let product = device.productName {
            lines.append("  Product Name: \(product)")
        }
        if let serial = device.serialNumber {
            lines.append("  Serial Number: \(serial)")
        }
        if let version = device.deviceVersion {
            lines.append("  Device Version: \(bcd(version))")
        }
        if let usbVersion = device.usbVersion {
            lines.append("  USB Version: \(bcd(usbVersion))")
        }
        if let speed = device.speed {
            lines.append("  Speed: \(speed)")
        }
        if let power = device.power {
            lines.append("  Power: \(String(format: "%.2f", Double(power) / 1000.0)) W (\(power) mA)")
        }

        lines.append("  Location ID: 0x\(String(device.locationID, radix: 16, uppercase: false).leftPad(to: 8, with: "0"))")

        if let deviceClass = device.deviceClass {
            lines.append("  bDeviceClass: \(hex(deviceClass, 2))")
        }
        if let deviceSubClass = device.deviceSubClass {
            lines.append("  bDeviceSubClass: \(hex(deviceSubClass, 2))")
        }
        if let deviceProtocol = device.deviceProtocol {
            lines.append("  bDeviceProtocol: \(hex(deviceProtocol, 2))")
        }

        return lines.joined(separator: "\n")
    }

    private static func hex(_ value: Int, _ width: Int) -> String {
        return "0x" + String(value, radix: 16, uppercase: false).leftPad(to: width, with: "0")
    }

    private static func decimal(_ value: Int, _ width: Int) -> String {
        return String(value).leftPad(to: width, with: "0")
    }

    private static func bcd(_ value: Int) -> String {
        let major = value >> 8
        let minor = value & 0xFF
        return String(format: "%d.%02x", major, minor)
    }
}

extension String {
    func leftPad(to length: Int, with character: Character) -> String {
        if self.count >= length { return self }
        let pad = String(repeating: character, count: length - self.count)
        return pad + self
    }
}
