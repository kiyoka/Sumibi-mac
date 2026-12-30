import XCTest
@testable import SumibiCore

final class RomajiToHiraganaTests: XCTestCase {
    func testBasicVowels() {
        XCTAssertEqual(RomajiToHiragana.convert("aiueo"), "あいうえお")
        XCTAssertEqual(RomajiToHiragana.convert("a"), "あ")
        XCTAssertEqual(RomajiToHiragana.convert("i"), "い")
        XCTAssertEqual(RomajiToHiragana.convert("u"), "う")
        XCTAssertEqual(RomajiToHiragana.convert("e"), "え")
        XCTAssertEqual(RomajiToHiragana.convert("o"), "お")
    }

    func testBasicConsonantsAndCommonWords() {
        XCTAssertEqual(RomajiToHiragana.convert("kakikukeko"), "かきくけこ")
        XCTAssertEqual(RomajiToHiragana.convert("sashisuseso"), "さしすせそ")
        XCTAssertEqual(RomajiToHiragana.convert("tachitsuteto"), "たちつてと")
        XCTAssertEqual(RomajiToHiragana.convert("naninuneno"), "なにぬねの")
        XCTAssertEqual(RomajiToHiragana.convert("hahifuheho"), "はひふへほ")
        XCTAssertEqual(RomajiToHiragana.convert("watashi"), "わたし")
        XCTAssertEqual(RomajiToHiragana.convert("nihon"), "にほん")
        XCTAssertEqual(RomajiToHiragana.convert("ohayou"), "おはよう")
        XCTAssertEqual(RomajiToHiragana.convert("arigatou"), "ありがとう")
        XCTAssertEqual(RomajiToHiragana.convert("sayonara"), "さよなら")
        XCTAssertEqual(RomajiToHiragana.convert("konnitiha"), "こんにちは")
    }

    func testYouonSokuonNAndLongVowels() {
        // 拗音
        XCTAssertEqual(RomajiToHiragana.convert("kyou"), "きょう")
        XCTAssertEqual(RomajiToHiragana.convert("shashin"), "しゃしん")
        XCTAssertEqual(RomajiToHiragana.convert("chuugakkou"), "ちゅうがっこう")
        XCTAssertEqual(RomajiToHiragana.convert("nyuugaku"), "にゅうがく")
        XCTAssertEqual(RomajiToHiragana.convert("hyakka"), "ひゃっか")
        XCTAssertEqual(RomajiToHiragana.convert("myouji"), "みょうじ")
        XCTAssertEqual(RomajiToHiragana.convert("ryokou"), "りょこう")

        // 促音
        XCTAssertEqual(RomajiToHiragana.convert("kitte"), "きって")
        XCTAssertEqual(RomajiToHiragana.convert("gakkou"), "がっこう")
        XCTAssertEqual(RomajiToHiragana.convert("nippon"), "にっぽん")
        XCTAssertEqual(RomajiToHiragana.convert("zasshi"), "ざっし")
        XCTAssertEqual(RomajiToHiragana.convert("koppu"), "こっぷ")
        XCTAssertEqual(RomajiToHiragana.convert("maccha"), "まっちゃ")
        XCTAssertEqual(RomajiToHiragana.convert("chotto"), "ちょっと")

        // 撥音
        XCTAssertEqual(RomajiToHiragana.convert("nn"), "ん")
        XCTAssertEqual(RomajiToHiragana.convert("sensei"), "せんせい")
        XCTAssertEqual(RomajiToHiragana.convert("hon"), "ほん")
        XCTAssertEqual(RomajiToHiragana.convert("sanpo"), "さんぽ")
        XCTAssertEqual(RomajiToHiragana.convert("tenki"), "てんき")

        // 長音
        XCTAssertEqual(RomajiToHiragana.convert("o-saka"), "おーさか")
        XCTAssertEqual(RomajiToHiragana.convert("ko-hi-"), "こーひー")
        XCTAssertEqual(RomajiToHiragana.convert("ra-men"), "らーめん")
    }

    func testVariantsDakutenAndComplexSentences() {
        XCTAssertEqual(RomajiToHiragana.convert("si"), "し")
        XCTAssertEqual(RomajiToHiragana.convert("shi"), "し")
        XCTAssertEqual(RomajiToHiragana.convert("ti"), "ち")
        XCTAssertEqual(RomajiToHiragana.convert("chi"), "ち")
        XCTAssertEqual(RomajiToHiragana.convert("tu"), "つ")
        XCTAssertEqual(RomajiToHiragana.convert("tsu"), "つ")
        XCTAssertEqual(RomajiToHiragana.convert("hu"), "ふ")
        XCTAssertEqual(RomajiToHiragana.convert("fu"), "ふ")

        XCTAssertEqual(RomajiToHiragana.convert("gagigugego"), "がぎぐげご")
        XCTAssertEqual(RomajiToHiragana.convert("zazizuzezo"), "ざじずぜぞ")
        XCTAssertEqual(RomajiToHiragana.convert("dadidudedo"), "だぢづでど")
        XCTAssertEqual(RomajiToHiragana.convert("babibubebo"), "ばびぶべぼ")
        XCTAssertEqual(RomajiToHiragana.convert("papipupepo"), "ぱぴぷぺぽ")

        XCTAssertEqual(RomajiToHiragana.convert("watashinonamaehanakanodesu"), "わたしのなまえはなかのです")
        XCTAssertEqual(RomajiToHiragana.convert("watashinonamaehanishiyamadesu"), "わたしのなまえはにしやまです")
        XCTAssertEqual(RomajiToHiragana.convert("kyouhaiitenkidesune"), "きょうはいいてんきですね")
        XCTAssertEqual(RomajiToHiragana.convert("nihongowobenkyoushimasu"), "にほんごをべんきょうします")
    }

    func testCaseInsensitiveAndEmptyString() {
        XCTAssertEqual(RomajiToHiragana.convert("WATASHI"), "わたし")
        XCTAssertEqual(RomajiToHiragana.convert("Watashi"), "わたし")
        XCTAssertEqual(RomajiToHiragana.convert("WaTaShI"), "わたし")
        XCTAssertEqual(RomajiToHiragana.convert(""), "")
        XCTAssertEqual(RomajiToHiragana.convertPreservingEnglish(""), "")
    }

    func testUnconvertibleSequencesNumbersAndSymbolsArePreservedWhole() {
        XCTAssertEqual(RomajiToHiragana.convert("shimasit"), "shimasit")
        XCTAssertEqual(RomajiToHiragana.convert("axyz"), "axyz")
        XCTAssertEqual(RomajiToHiragana.convert("tesutoq"), "tesutoq")
        XCTAssertEqual(RomajiToHiragana.convert("xyz"), "xyz")
        XCTAssertEqual(RomajiToHiragana.convert("konnitiha,genkidesuka"), "konnitiha,genkidesuka")
        XCTAssertEqual(RomajiToHiragana.convert("n"), "ん")
        XCTAssertEqual(RomajiToHiragana.convert("k"), "k")
        XCTAssertEqual(RomajiToHiragana.convert("s"), "s")
        XCTAssertEqual(RomajiToHiragana.convert("123"), "123")
        XCTAssertEqual(RomajiToHiragana.convert("!@#"), "!@#")
        XCTAssertEqual(RomajiToHiragana.convert("watashi123"), "watashi123")
        XCTAssertEqual(RomajiToHiragana.convert("!!a"), "!!a")
    }

    func testEnglishWordsDictionaryMatchesSCOWLWordCountAndPreservesEnglishWords() {
        XCTAssertEqual(EnglishWordsDictionary.words.count, 3_679)

        for word in ["change", "test", "hello", "world", "about", "think", "attention", "additional",
                     "Test", "HELLO", "Attention"] {
            XCTAssertEqual(RomajiToHiragana.convert(word, preserveEnglish: true), word)
        }

        // 辞書にない語のうちローマ字として変換可能なものは変換され、不可なものは保持される。
        XCTAssertEqual(RomajiToHiragana.convert("wikipedia", preserveEnglish: true), "うぃきぺぢあ")
        XCTAssertEqual(RomajiToHiragana.convert("xyz", preserveEnglish: true), "xyz")

        // 日本語のローマ字は preserveEnglish の有無によらず変換される。
        XCTAssertEqual(RomajiToHiragana.convert("watashi", preserveEnglish: true), "わたし")
        XCTAssertEqual(RomajiToHiragana.convert("watashi", preserveEnglish: false), "わたし")
        XCTAssertEqual(RomajiToHiragana.convert("kyou", preserveEnglish: true), "きょう")
        XCTAssertEqual(RomajiToHiragana.convert("kyou", preserveEnglish: false), "きょう")
    }

    func testConvertPreservingEnglishHandlesSpacesMixedWordsAndNewlines() {
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("watashi no namae ha nishiyama desu ."),
            "わたし の なまえ は にしやま です ."
        )
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("kore wo change shimasit"),
            "これ を change shimasit"
        )
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("Hello world kyou ha ii tenki"),
            "Hello world きょう は いい てんき"
        )
        // 改行や複数スペースのレイアウトを崩さない。
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("watashi ha\nnishiyama desu"),
            "わたし は\nにしやま です"
        )
        // 既に日本語の文字列はそのまま保持される。
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("既に日本語です"),
            "既に日本語です"
        )
    }

    func testConvertPreservingEnglishHandlesPunctuationWhileProtectingURLsAndDomains() {
        // 句読点・括弧を含むローマ字文がひらがなへ事前変換される。
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("gennzai,jituunnyouwokokoromiteimasu."),
            "げんざい,じつうんようをこころみています."
        )
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("gennzai、jituunnyouwokokoromiteimasu。"),
            "げんざい、じつうんようをこころみています。"
        )
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("konnitiha,genkidesuka"),
            "こんにちは,げんきですか"
        )
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("watashidesu.kyouhaiitenkidesu."),
            "わたしです.きょうはいいてんきです."
        )
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("(watashi) 「ohayou」 kore? sugoi!"),
            "(わたし) 「おはよう」 これ? すごい!"
        )
        XCTAssertEqual(
            RomajiToHiragana.convertPreservingEnglish("kore wo change shimasit."),
            "これ を change shimasit."
        )

        // URL・メール・パス・識別子・ドメイン・拡張子・小数は誤変換せず保護する。
        for protected in [
            "https://example.com/watashi,desu.",
            "user@example.com",
            "sumibi.org",
            "example.com",
            "Conversion.swift",
            "foo.ai",
            "kiyoka.io",
            "snake_case",
            "Sources/SumibiCore/Conversion.swift",
            "100.5",
        ] {
            XCTAssertEqual(RomajiToHiragana.convertPreservingEnglish(protected), protected)
        }
    }
}
