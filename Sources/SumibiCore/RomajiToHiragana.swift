import Foundation

/// LLMへ送信する前にローマ字をひらがなへ事前変換する（Issue #82）。
///
/// Emacs版Sumibi PR #99（Issue #97）と同じ変換テーブルと規則を使う。
/// - 英単語辞書に一致する単語は変換せず保持する。
/// - 1文字でも変換できない文字を含む単語（タイプミス・数字・記号混じり等）は、部分変換せず単語全体を元のまま保持する。
public enum RomajiToHiragana {
    /// 最長一致（3文字→2文字→1文字）で検索するローマ字→ひらがな変換テーブル。
    /// Emacs版 `sumibi--romaji-to-hiragana-table` と同一。
    private static let table: [String: String] = [
        // 3文字の拗音・外来音
        "kya": "きゃ", "kyu": "きゅ", "kyo": "きょ",
        "sha": "しゃ", "shu": "しゅ", "sho": "しょ", "she": "しぇ",
        "cha": "ちゃ", "chu": "ちゅ", "cho": "ちょ", "che": "ちぇ",
        "tya": "ちゃ", "tyu": "ちゅ", "tyo": "ちょ", "tye": "ちぇ",
        "nya": "にゃ", "nyu": "にゅ", "nyo": "にょ",
        "nna": "んな", "nni": "んに", "nnu": "んぬ", "nne": "んね", "nno": "んの",
        "hya": "ひゃ", "hyu": "ひゅ", "hyo": "ひょ",
        "mya": "みゃ", "myu": "みゅ", "myo": "みょ",
        "rya": "りゃ", "ryu": "りゅ", "ryo": "りょ",
        "gya": "ぎゃ", "gyu": "ぎゅ", "gyo": "ぎょ",
        "jya": "じゃ", "jyu": "じゅ", "jyo": "じょ",
        "bya": "びゃ", "byu": "びゅ", "byo": "びょ",
        "pya": "ぴゃ", "pyu": "ぴゅ", "pyo": "ぴょ",
        "kwa": "くぁ", "kwi": "くぃ", "kwe": "くぇ", "kwo": "くぉ",
        "tsa": "つぁ", "tsi": "つぃ", "tse": "つぇ", "tso": "つぉ",
        "gwa": "ぐぁ", "gwi": "ぐぃ", "gwe": "ぐぇ", "gwo": "ぐぉ",
        "dyi": "でぃ", "dyu": "どゅ", "dye": "でぇ", "dyo": "どぉ",
        "xwi": "うぃ", "xwe": "うぇ", "xwo": "うぉ",
        "tyi": "てぃ",
        "xtu": "っ",
        "xya": "ゃ", "xyu": "ゅ", "xyo": "ょ", "xwa": "ゎ",
        "xka": "ヵ", "xke": "ヶ",
        // 2文字の組み合わせ
        "shi": "し", "chi": "ち", "tsu": "つ", "fu": "ふ",
        "ja": "じゃ", "ju": "じゅ", "ji": "じ", "jo": "じょ", "je": "じぇ",
        "fa": "ふぁ", "fi": "ふぃ", "fe": "ふぇ", "fo": "ふぉ",
        "va": "ヴぁ", "vi": "ヴぃ", "vu": "ヴ", "ve": "ヴぇ", "vo": "ヴぉ",
        "wi": "うぃ", "we": "うぇ", "wo": "を",
        "nn": "ん",
        "xa": "ぁ", "xi": "ぃ", "xu": "ぅ", "xe": "ぇ", "xo": "ぉ",
        "ka": "か", "ki": "き", "ku": "く", "ke": "け", "ko": "こ",
        "sa": "さ", "si": "し", "su": "す", "se": "せ", "so": "そ",
        "ta": "た", "ti": "ち", "tu": "つ", "te": "て", "to": "と",
        "na": "な", "ni": "に", "nu": "ぬ", "ne": "ね", "no": "の",
        "ha": "は", "hi": "ひ", "hu": "ふ", "he": "へ", "ho": "ほ",
        "ma": "ま", "mi": "み", "mu": "む", "me": "め", "mo": "も",
        "ya": "や", "yi": "い", "yu": "ゆ", "ye": "いぇ", "yo": "よ",
        "ra": "ら", "ri": "り", "ru": "る", "re": "れ", "ro": "ろ",
        "wa": "わ",
        "ga": "が", "gi": "ぎ", "gu": "ぐ", "ge": "げ", "go": "ご",
        "za": "ざ", "zi": "じ", "zu": "ず", "ze": "ぜ", "zo": "ぞ",
        "da": "だ", "di": "ぢ", "du": "づ", "de": "で", "do": "ど",
        "ba": "ば", "bi": "び", "bu": "ぶ", "be": "べ", "bo": "ぼ",
        "pa": "ぱ", "pi": "ぴ", "pu": "ぷ", "pe": "ぺ", "po": "ぽ",
        // 1文字（母音・ん）
        "a": "あ", "i": "い", "u": "う", "e": "え", "o": "お",
        "n": "ん",
        // 長音記号
        "-": "ー",
    ]

    /// 空白・句読点・括弧で区切られた各単語に対して、英単語を保持しつつローマ字→ひらがな変換を行う。
    ///
    /// - 空白・改行・句読点・括弧の区切り自体はそのまま維持する。
    /// - URL・メールアドレス・ファイルパス・識別子（`://`、`@`、`/`、`\`、`_` を含む語）や
    ///   ドメイン・拡張子（`sumibi.org`、`Conversion.swift`、`foo.ai` 等）は誤変換を避けて保護する。
    public static func convertPreservingEnglish(_ text: String) -> String {
        guard !text.isEmpty else { return text }
        var output = ""
        output.reserveCapacity(text.count)
        var tokenStart: String.Index?
        var index = text.startIndex
        while index < text.endIndex {
            let character = text[index]
            if character.isWhitespace {
                if let start = tokenStart {
                    output += convertChunk(String(text[start..<index]))
                    tokenStart = nil
                }
                output.append(character)
            } else if tokenStart == nil {
                tokenStart = index
            }
            index = text.index(after: index)
        }
        if let start = tokenStart {
            output += convertChunk(String(text[start..<text.endIndex]))
        }
        return output
    }

    private static let punctuationDelimiters: Set<Character> = [
        ",", ";", "!", "?", "(", ")", "[", "]", "{", "}", "\"", "'",
        "、", "。", "，", "．", "！", "？", "；", "：",
        "（", "）", "「", "」", "『", "』", "【", "】", "〈", "〉", "《", "》", "〔", "〕",
        "…", "・",
    ]

    private static func convertChunk(_ chunk: String) -> String {
        // URL・メールアドレス・パス・スネークケース等の識別子は丸ごと保持する。
        if chunk.contains("://") || chunk.contains(where: { "@/\\_".contains($0) }) {
            return chunk
        }
        var output = ""
        output.reserveCapacity(chunk.count)
        var segmentStart: String.Index?
        var index = chunk.startIndex
        while index < chunk.endIndex {
            let character = chunk[index]
            if punctuationDelimiters.contains(character) {
                if let start = segmentStart {
                    output += convertDotAwareSegment(String(chunk[start..<index]))
                    segmentStart = nil
                }
                output.append(character)
            } else if segmentStart == nil {
                segmentStart = index
            }
            index = chunk.index(after: index)
        }
        if let start = segmentStart {
            output += convertDotAwareSegment(String(chunk[start..<chunk.endIndex]))
        }
        return output
    }

    /// 句点や三点リーダーとしての先頭・末尾の`.`を分離しつつ、ドメインや拡張子は保護して変換する。
    private static func convertDotAwareSegment(_ segment: String) -> String {
        guard segment.contains(".") else {
            return convert(segment, preserveEnglish: true)
        }
        let leadingDots = segment.prefix(while: { $0 == "." })
        let withoutLeading = segment.dropFirst(leadingDots.count)
        let trailingDotsCount = withoutLeading.reversed().prefix(while: { $0 == "." }).count
        let core = String(withoutLeading.dropLast(trailingDotsCount))
        let trailingDots = String(repeating: ".", count: trailingDotsCount)

        guard !core.isEmpty else { return segment }
        guard core.contains(".") else {
            return String(leadingDots) + convert(core, preserveEnglish: true) + trailingDots
        }

        // 内部に`.`を含む場合（例: `sumibi.org`, `foo.ai`, `Conversion.swift` vs `watashidesu.kyouha`）。
        // すべての部分が英単語辞書外の純粋なローマ字で変換可能、かつ末尾部分が4文字以上のときだけ文連結とみなす。
        let parts = core.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        guard let last = parts.last, last.count >= 4, parts.allSatisfy({ !$0.isEmpty }) else {
            return segment
        }
        var convertedParts: [String] = []
        convertedParts.reserveCapacity(parts.count)
        for part in parts {
            if EnglishWordsDictionary.contains(part) {
                return segment
            }
            let converted = convert(part, preserveEnglish: false)
            if converted == part {
                return segment
            }
            convertedParts.append(converted)
        }
        return String(leadingDots) + convertedParts.joined(separator: ".") + trailingDots
    }

    /// 単一トークンのローマ字文字列をひらがなに変換する。
    ///
    /// - Parameters:
    ///   - romaji: 変換対象の文字列。
    ///   - preserveEnglish: `true` の場合、英単語辞書に含まれる単語を変換せず保持する。
    /// - Returns: 全体が変換可能な場合はひらがな文字列、1文字でも変換できない場合は元の文字列。
    public static func convert(_ romaji: String, preserveEnglish: Bool = false) -> String {
        guard !romaji.isEmpty else { return romaji }
        if preserveEnglish && EnglishWordsDictionary.contains(romaji) {
            return romaji
        }

        let characters = Array(romaji.lowercased())
        let count = characters.count
        var result = ""
        result.reserveCapacity(count)
        var position = 0

        while position < count {
            let current = characters[position]

            // ハイフンは長音として扱う。
            if current == "-" {
                result.append("ー")
                position += 1
                continue
            }

            // 促音: a/i/u/e/o/n 以外の同一子音が連続する場合（tt, kk, pp, cc など）。
            if position + 1 < count,
               current == characters[position + 1],
               isSokuonConsonant(current) {
                result.append("っ")
                position += 1
                continue
            }

            // 最長一致（3文字→2文字→1文字）でテーブルを検索する。
            var matched = false
            let maxLength = min(3, count - position)
            for length in stride(from: maxLength, through: 1, by: -1) {
                let key = String(characters[position..<(position + length)])
                if let hiragana = table[key] {
                    result += hiragana
                    position += length
                    matched = true
                    break
                }
            }

            // 1箇所でも変換できない文字があれば、部分変換せず単語全体を元のまま返す。
            if !matched {
                return romaji
            }
        }

        return result
    }

    private static func isSokuonConsonant(_ character: Character) -> Bool {
        guard character.isASCII, let scalar = character.unicodeScalars.first,
              character.unicodeScalars.count == 1 else { return false }
        let value = scalar.value
        guard (97...122).contains(value) else { return false }
        switch character {
        case "a", "i", "u", "e", "o", "n": return false
        default: return true
        }
    }
}
