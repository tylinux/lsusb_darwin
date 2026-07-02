import Foundation

/// Parsed command-line arguments.
struct Arguments {
    var version = false
    var verbose = false
    var tree = false
    var busFilter: Int?
    var deviceFilter: Int?
    var vendorFilter: Int?
    var productFilter: Int?

    /// Whether any filter is active.
    var hasFilter: Bool {
        busFilter != nil || deviceFilter != nil || vendorFilter != nil || productFilter != nil
    }
}

/// Parses `ProcessInfo` arguments into `Arguments`.
enum ArgumentParser {
    /// Parses the given argument array.
    ///
    /// - Parameter args: Argument array (without the executable path).
    /// - Returns: Parsed `Arguments`.
    /// - Throws: `ArgumentError` if an option or its value is invalid.
    static func parse(_ args: [String]) throws -> Arguments {
        var arguments = Arguments()
        var index = 0

        while index < args.count {
            let arg = args[index]

            switch arg {
            case "-v", "--version":
                arguments.version = true
                index += 1

            case "-V", "--verbose":
                arguments.verbose = true
                index += 1

            case "-t", "--tree":
                arguments.tree = true
                index += 1

            case "-s":
                index += 1
                guard index < args.count else {
                    throw ArgumentError.missingValue(for: "-s")
                }
                let (bus, device) = try parseBusDevice(args[index])
                arguments.busFilter = bus
                arguments.deviceFilter = device
                index += 1

            case "-d":
                index += 1
                guard index < args.count else {
                    throw ArgumentError.missingValue(for: "-d")
                }
                let (vendor, product) = try parseVendorProduct(args[index])
                arguments.vendorFilter = vendor
                arguments.productFilter = product
                index += 1

            case "-h", "--help":
                throw ArgumentError.helpRequested

            default:
                throw ArgumentError.unknownOption(arg)
            }
        }

        return arguments
    }

    // MARK: - Helpers

    private static func parseBusDevice(_ value: String) throws -> (Int?, Int?) {
        let parts = value.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2 else {
            throw ArgumentError.invalidFilter("-s", value)
        }

        let bus: Int? = parts[0].isEmpty ? nil : try parseDecimal(String(parts[0]))
        let device: Int? = parts[1].isEmpty ? nil : try parseDecimal(String(parts[1]))

        guard bus != nil || device != nil else {
            throw ArgumentError.invalidFilter("-s", value)
        }

        return (bus, device)
    }

    private static func parseVendorProduct(_ value: String) throws -> (Int?, Int?) {
        let parts = value.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2 else {
            throw ArgumentError.invalidFilter("-d", value)
        }

        let vendor: Int? = parts[0] == "*" ? nil : try parseHex(String(parts[0]))
        let product: Int? = parts[1] == "*" ? nil : try parseHex(String(parts[1]))

        guard vendor != nil || product != nil else {
            throw ArgumentError.invalidFilter("-d", value)
        }

        return (vendor, product)
    }

    private static func parseDecimal(_ value: String) throws -> Int {
        guard let int = Int(value) else {
            throw ArgumentError.invalidNumber(value)
        }
        return int
    }

    /// Parses a value as a hexadecimal integer, matching Linux `lsusb -d` semantics.
    private static func parseHex(_ value: String) throws -> Int {
        let cleaned = value.hasPrefix("0x") || value.hasPrefix("0X")
            ? String(value.dropFirst(2))
            : value

        guard let int = Int(cleaned, radix: 16) else {
            throw ArgumentError.invalidNumber(value)
        }
        return int
    }
}

// MARK: - Errors

enum ArgumentError: Error, CustomStringConvertible {
    case missingValue(for: String)
    case invalidFilter(String, String)
    case invalidNumber(String)
    case unknownOption(String)
    case helpRequested

    var description: String {
        switch self {
        case .missingValue(let option):
            return "Option \(option) requires a value"
        case .invalidFilter(let option, let value):
            return "Invalid filter for \(option): \(value)"
        case .invalidNumber(let value):
            return "Invalid number: \(value)"
        case .unknownOption(let option):
            return "Unknown option: \(option)"
        case .helpRequested:
            return "" // Help is printed separately.
        }
    }
}
