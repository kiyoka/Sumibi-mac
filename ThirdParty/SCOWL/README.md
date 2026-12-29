# SCOWL (Spell Checker Oriented Word Lists)

`Sources/SumibiCore/EnglishWordsDictionary.swift` は、ローマ字→ひらがな事前変換時に一般的な英単語をひらがなへ誤変換せず保持するための辞書です。

## データソースとライセンス

- **プロジェクト名**: SCOWL (Spell Checker Oriented Word Lists)
- **URL**: http://wordlist.aspell.net/
- **バージョン**: 2020.12.07
- **使用ファイル**: `final/english-words.10`
- **抽出条件**: 3〜10 文字のアルファベットのみで構成される単語（小文字化・重複除去、3,679 語）。Emacs 版 Sumibi [PR #99](https://github.com/kiyoka/Sumibi/pull/99)（[Issue #97](https://github.com/kiyoka/Sumibi/issues/97)）と同一。
- **ライセンス**: Public Domain

## 再生成手順

SCOWL 2020.12.07 の `final/english-words.10` を取得して展開したあと、リポジトリルートで以下を実行します。

```sh
python3 Scripts/generate_english_words.py \
  --scowl /path/to/scowl-2020.12.07/final/english-words.10 \
  --output Sources/SumibiCore/EnglishWordsDictionary.swift
```

Emacs 版 Sumibi の `lisp/sumibi-english-words.el` から同一の単語一覧を再生成することもできます。

```sh
python3 Scripts/generate_english_words.py \
  --emacs-el /path/to/Sumibi/lisp/sumibi-english-words.el \
  --output Sources/SumibiCore/EnglishWordsDictionary.swift
```
