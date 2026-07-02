import Foundation

/// Formats USB devices as a topology tree.
enum TreeFormatter {
    /// Builds and renders a tree of USB buses and devices.
    static func formatTree(_ devices: [USBDevice]) -> String {
        let nodes = buildNodes(from: devices)
        var lines: [String] = []

        for (busIndex, busNode) in nodes.enumerated() {
            let isLastBus = busIndex == nodes.count - 1
            lines.append("Bus \(decimal(busNode.bus, 3))")
            lines.append(contentsOf: render(children: busNode.children, prefix: isLastBus ? "    " : "│   "))
        }

        return lines.joined(separator: "\n")
    }

    // MARK: - Private

    private final class BusNode {
        let bus: Int
        var children: [DeviceNode] = []

        init(bus: Int) { self.bus = bus }
    }

    private final class DeviceNode {
        let device: USBDevice
        var children: [DeviceNode] = []

        init(device: USBDevice) { self.device = device }
    }

    private static func buildNodes(from devices: [USBDevice]) -> [BusNode] {
        // Create a node for every device indexed by registry ID.
        var byID: [UInt64: DeviceNode] = [:]
        for device in devices {
            byID[device.registryID] = DeviceNode(device: device)
        }

        // Attach children to their parents; collect roots.
        var roots: [DeviceNode] = []
        for device in devices {
            let node = byID[device.registryID]!
            if let parentID = device.parentRegistryID, let parent = byID[parentID] {
                parent.children.append(node)
            } else {
                roots.append(node)
            }
        }

        // Group root devices by bus.
        var busGroups: [Int: BusNode] = [:]
        for root in roots.sorted(by: { $0.device.address < $1.device.address }) {
            let busNode = busGroups[root.device.bus] ?? BusNode(bus: root.device.bus)
            busNode.children.append(root)
            busGroups[root.device.bus] = busNode
        }

        return busGroups.keys.sorted().map { busGroups[$0]! }
    }

    /// Decodes hub depth from `locationID` lower nibbles.
    private static func depth(_ locationID: UInt32) -> Int {
        var depth = 0
        for shift in stride(from: 20, through: 0, by: -4) {
            let nibble = (locationID >> shift) & 0xF
            if nibble != 0 { depth += 1 }
        }
        return depth
    }

    private static func render(children: [DeviceNode], prefix: String) -> [String] {
        var lines: [String] = []

        for (index, node) in children.enumerated() {
            let isLast = index == children.count - 1
            let connector = isLast ? "└──" : "├──"
            let device = node.device
            let port = device.portNumber.map { "Port \($0): " } ?? ""
            let id = "ID \(hex(device.vendorID, 4)):\(hex(device.productID, 4))"
            let name = device.displayName.isEmpty ? "" : " \(device.displayName)"
            let speed = device.speed.map { " @ \($0)" } ?? ""

            lines.append("\(prefix)\(connector) \(port)\(id)\(name)\(speed)")

            let childPrefix = prefix + (isLast ? "    " : "│   ")
            lines.append(contentsOf: render(children: node.children, prefix: childPrefix))
        }

        return lines
    }

    private static func hex(_ value: Int, _ width: Int) -> String {
        return "0x" + String(value, radix: 16, uppercase: false).leftPad(to: width, with: "0")
    }

    private static func decimal(_ value: Int, _ width: Int) -> String {
        return String(value).leftPad(to: width, with: "0")
    }
}
