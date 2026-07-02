import Foundation
import IOKit

let lsusbVersion = "1.0.0"

let helpText = """
Usage: lsusb [options]

Options:
  -v, --version    Show version information
  -V, --verbose    Show verbose device information
  -t, --tree       Show USB topology tree
  -s bus:dev       Show only devices on the specified bus and/or device
  -d vendor:product
                   Show only devices with the specified vendor and/or product ID
  -h, --help       Show this help message

Examples:
  lsusb
  lsusb -v
  lsusb -V
  lsusb -t
  lsusb -d 045e:0040
  lsusb -s 001:002
"""

func main() {
    let args = Array(CommandLine.arguments.dropFirst())

    do {
        if args.contains("-h") || args.contains("--help") {
            print(helpText)
            return
        }

        let arguments = try ArgumentParser.parse(args)

        if arguments.version {
            print("lsusb \(lsusbVersion)")
            return
        }
        var devices = try USBEnumerator.enumerateDevices()

        // Apply filters.
        if let bus = arguments.busFilter {
            devices = devices.filter { $0.bus == bus }
        }
        if let device = arguments.deviceFilter {
            devices = devices.filter { $0.address == device }
        }
        if let vendor = arguments.vendorFilter {
            devices = devices.filter { $0.vendorID == vendor }
        }
        if let product = arguments.productFilter {
            devices = devices.filter { $0.productID == product }
        }

        if devices.isEmpty {
            return
        }

        if arguments.tree {
            print(TreeFormatter.formatTree(devices))
        } else if arguments.verbose {
            print(LinuxFormatter.formatVerbose(devices))
        } else {
            print(LinuxFormatter.formatDefault(devices))
        }

    } catch let error as ArgumentError {
        if case .helpRequested = error {
            print(helpText)
        } else {
            fputs("Error: \(error)\n", stderr)
            fputs("Use -h or --help for usage information.\n", stderr)
            exit(1)
        }
    } catch {
        fputs("Error: \(error)\n", stderr)
        exit(1)
    }
}

main()
