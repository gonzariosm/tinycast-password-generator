import AppKit

@MainActor
enum Clipboard {
    static let concealed = NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType")

    static func copy(_ secret: String, to board: NSPasteboard) throws {
        let item = NSPasteboardItem()
        guard !secret.isEmpty, item.setData(Data(), forType: concealed),
              item.setString(secret, forType: .string) else { throw Generator.Problem.pasteboard }
        board.prepareForNewContents(with: .currentHostOnly)
        guard board.writeObjects([item]) else { throw Generator.Problem.pasteboard }
    }
}
