import Cocoa

// Read args: first arg = comma-separated menu items
let items: [String]
if CommandLine.arguments.count > 1 {
    items = CommandLine.arguments[1].components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
} else {
    items = ["Paste"]
}

// Minimal app setup
let app = NSApplication.shared
app.setActivationPolicy(.accessory)

// Build menu
let menu = NSMenu(title: "Kitty")

// Track selection
var selectedTitle = ""

class ActionHandler: NSObject {
    @objc func menuItemClicked(_ sender: NSMenuItem) {
        // Write to temp file since we can't easily return from NSMenu
        let path = "/tmp/kitty-menu-choice"
        try? sender.title.write(toFile: path, atomically: true, encoding: .utf8)
        NSApp.stop(nil)
    }
}

let handler = ActionHandler()

for item in items {
    if item == "---" {
        menu.addItem(NSMenuItem.separator())
    } else {
        let menuItem = NSMenuItem(title: item, action: #selector(ActionHandler.menuItemClicked(_:)), keyEquivalent: "")
        menuItem.target = handler
        menu.addItem(menuItem)
    }
}

// Dismiss handler
class MenuCloseDelegate: NSObject, NSMenuDelegate {
    func menuDidClose(_ menu: NSMenu) {
        // Small delay to let click handler fire first
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            NSApp.stop(nil)
        }
    }
}

let closeDelegate = MenuCloseDelegate()
menu.delegate = closeDelegate

// Show at mouse position
let mouseLocation = NSEvent.mouseLocation
menu.popUp(positioning: nil, at: mouseLocation, in: nil)
app.run()

// Read choice from temp file
if let choice = try? String(contentsOfFile: "/tmp/kitty-menu-choice", encoding: .utf8) {
    print(choice)
    try? FileManager.default.removeItem(atPath: "/tmp/kitty-menu-choice")
}
