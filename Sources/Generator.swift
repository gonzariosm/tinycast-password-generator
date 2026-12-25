import Foundation

struct Generator {
    static let letters = Array("abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ")
    static let digits = Array("23456789")
    static let symbols = Array("!@#$*^&%")
    static let defaultPattern = "{word:capitalize}-{word}-{word}-{word}-{number:4}{symbol}"
    static let lengths = 5...64

    enum Problem: String, LocalizedError {
        case length = "Elige una longitud de 5 a 64."
        case format = "Revisa las llaves, el tipo de bloque y su modificador."
        case empty = "Incluye al menos un bloque aleatorio entre llaves."
        case limit = "Máximo 256 caracteres de formato y 1.024 de resultado."
        case dictionary = "El diccionario no está disponible o faltan palabras."
        case pasteboard = "No se ha podido copiar al portapapeles."
        var errorDescription: String? { rawValue }
    }

    // Swift's standard random APIs use SystemRandomNumberGenerator by default.
    private static func sample(_ alphabet: [Character], _ count: Int) -> [Character] {
        (0..<count).map { _ in alphabet.randomElement()! }
    }

    private static func mixed(_ count: Int, numbers: Bool, special: Bool) -> String {
        var pool = letters
        var output: [Character] = []
        for set in [numbers ? digits : [], special ? symbols : []] {
            pool += set
            if !set.isEmpty { output += sample(set, 1) }
        }
        // A single {random} draws from the entire alphabet.
        if count < output.count { return String(sample(pool, count)) }
        output += sample(pool, count - output.count)
        output.shuffle()
        return String(output)
    }

    static func random(length: Int, numbers: Bool, special: Bool) throws -> String {
        guard lengths.contains(length) else { throw Problem.length }
        return mixed(length, numbers: numbers, special: special)
    }

    // The bundled list is unique. Draw without replacement using a partial shuffle.
    static func memorable(_ pattern: String, words: [Substring]) throws -> String {
        guard pattern.utf8.count <= 256 else { throw Problem.limit }
        var rest = pattern[...]
        var result = ""
        var available = words.count
        var swaps = [Int: Int]()
        var generated = false
        while !rest.isEmpty {
            let literal = rest.prefix { $0 != "{" && $0 != "}" }
            result += literal
            rest = rest.dropFirst(literal.count)
            if rest.isEmpty { break }
            guard rest.first == "{", let end = rest.firstIndex(of: "}") else { throw Problem.format }
            let parts = rest[rest.index(after: rest.startIndex)..<end]
                .split(separator: ":", omittingEmptySubsequences: false)
            rest = rest[rest.index(after: end)...]
            guard parts.count <= 2 else { throw Problem.format }
            let modifier = parts.count == 2 ? parts[1] : nil
            switch parts[0] {
            case "word":
                guard available > 0 else { throw Problem.dictionary }
                let index = Int.random(in: 0..<available)
                let word = words[swaps[index] ?? index]
                available -= 1
                swaps[index] = swaps[available] ?? available
                switch modifier {
                case "uppercase": result += word.uppercased()
                case "lowercase": result += word.lowercased()
                case "capitalize": result += word.prefix(1).uppercased() + word.dropFirst().lowercased()
                case nil: result += Bool.random() ? word.uppercased() : word.lowercased()
                default: throw Problem.format
                }
            case "number", "symbol", "random":
                let value = modifier ?? "1"
                guard value.utf8.allSatisfy({ (48...57).contains($0) }),
                      let n = Int(value), n > 0 else { throw Problem.format }
                guard n <= 1024 else { throw Problem.limit }
                if parts[0] == "random" {
                    result += mixed(n, numbers: true, special: true)
                } else {
                    result += String(sample(parts[0] == "number" ? digits : symbols, n))
                }
            default: throw Problem.format
            }
            generated = true
            guard result.count <= 1024 else { throw Problem.limit }
        }
        guard generated else { throw Problem.empty }
        guard result.count <= 1024 else { throw Problem.limit }
        return result
    }
}
