import Foundation

/// IOKit registry property keys used to extract USB device information.
///
/// Most keys are documented in Apple’s IOUSBFamily headers. The string constants
/// here mirror the values used by the modern `IOUSBHostDevice` stack as well as
/// the legacy `IOUSBDevice` stack so the tool works across macOS versions.
enum USBPropertyKeys {
    static let idVendor = "idVendor"
    static let idProduct = "idProduct"
    static let bcdDevice = "bcdDevice"
    static let bcdUSB = "bcdUSB"
    static let bDeviceClass = "bDeviceClass"
    static let bDeviceSubClass = "bDeviceSubClass"
    static let bDeviceProtocol = "bDeviceProtocol"

    static let locationID = "locationID"
    static let usbAddress = "USB Address"

    static let vendorName = "USB Vendor Name"
    static let productName = "USB Product Name"
    static let serialNumber = "USB Serial Number"

    static let deviceSpeed = "Device Speed"
    static let usbSpeed = "USBSpeed"
    static let usbLinkSpeed = "UsbLinkSpeed"

    static let busPowerAvailable = "Bus Power Available"
    static let powerAllocated = "Power Allocated"

    static let manufacturer = "Manufacturer"
    static let product = "Product"
}
