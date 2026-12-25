import AppKit

func expectFailure(_ generate: () throws -> String) {
    do { _ = try generate(); fatalError("Expected validation failure") }
    catch is Generator.Problem { return }
    catch { fatalError("Unexpected error") }
}

let words = try String(contentsOfFile: "Resources/words.txt", encoding: .utf8).split(separator: "\n")
precondition(words.count == 370104 && Set(words).count == words.count)
for length in Generator.lengths {
    for numbers in [true, false] {
        for special in [true, false] {
            let password = try Generator.random(length: length, numbers: numbers, special: special)
            let chars = Set(password)
            precondition(password.count == length)
            precondition(chars.isSubset(of: Generator.letters + Generator.digits + Generator.symbols))
            precondition(chars.isDisjoint(with: Generator.digits) != numbers)
            precondition(chars.isDisjoint(with: Generator.symbols) != special)
        }
    }
}
for length in [0, 4, 65] {
    expectFailure { try Generator.random(length: length, numbers: true, special: true) }
}
let small: [Substring] = ["alpha", "beta", "gamma", "delta"]
for _ in 0..<50 {
    let output = try Generator.memorable("{word}-{word:uppercase}-{word:lowercase}-{word:capitalize}-{number:4}-{symbol:2}-{random:8}-{random}", words: small)
    let parts = output.split(separator: "-")
    precondition(parts.count == 8 && Set(parts.prefix(4).map { $0.lowercased() }).count == 4)
    precondition(parts[1] == parts[1].uppercased() && parts[2] == parts[2].lowercased())
    precondition(parts[3] == parts[3].capitalized)
    precondition(parts[4].count == 4 && Set(parts[4]).isSubset(of: Generator.digits))
    precondition(parts[5].count == 2 && Set(parts[5]).isSubset(of: Generator.symbols))
    precondition(parts[6].count == 8 && parts[7].count == 1)
}
for invalid in ["", "literal", "{}", "{word", "}", "{word:typo}", "{wrong}", "{symbol:0}", "{random:-1}",
                "{number:11x}", "{number:1025}", "{random:1024}a", "{number:}", "{word:one:two}"] {
    expectFailure { try Generator.memorable(invalid, words: words) }
}
expectFailure { try Generator.memorable("{word}{word}", words: ["only"]) }
let phrase = try Generator.memorable(Generator.defaultPattern, words: words)
precondition(!phrase.isEmpty)

let domain = "test." + UUID().uuidString
let prefs = UserDefaults(suiteName: domain)!
defer { prefs.removePersistentDomain(forName: domain) }
let standard = try Preferences.quick(in: prefs)
precondition(standard.count == 16)
prefs.set(31, forKey: "quickLength")
prefs.set(false, forKey: "quickNumbers")
prefs.set(false, forKey: "quickSymbols")
let quick = try Preferences.quick(in: prefs)
precondition(quick.count == 31 && Set(quick).isSubset(of: Generator.letters))

let board = NSPasteboard.withUniqueName()
defer { board.releaseGlobally() }
try Clipboard.copy(quick, to: board)
precondition(board.types?.contains(Clipboard.concealed) == true && board.string(forType: .string) == quick)
print("Generator, dictionary, preferences and isolated clipboard passed.")
