# common-skill

汎用的な Claude Code の skill を、配布可能なプラグインとしてまとめたリポジトリです。

このリポジトリは Claude Code のマーケットプレイスです。自前のプラグインを11個収録し、外部のプラグインを4つ参照しています。プラグインは skill ごとに分かれているので、必要なものだけをインストールできます。

## プラグイン

### skill-check

- skill-check: skill のフォルダが Agent Skills のベストプラクティスに沿っているかを、2つのフェーズで診断します。1つめのフェーズでは、スクリプト（`scripts/check_skill.py`）が構造を機械的に検査します。2つめのフェーズでは、6つの観点から定性的にレビューします。スクリプトの実行には PyYAML が必要です（`pip install pyyaml`）。

### eli13

- eli13: あるトピックを13歳にもわかるように説明します。説明には、大きな図と少ない言葉でできたシンプルな HTML アーティファクトを使います。最後に、出力を日本語に翻訳します。

### ja-refine

- ja-refine: LLM が生成した日本語を、意味を変えずに、理解しやすい日本語へ書き直します。この skill 自体は文章の規則を持っていません。4つの外部 skill を決まった順序で呼び出し、それらの規則が衝突したときは、どれを優先するかを決めます。

モードは2つあり、プロンプトの内容から skill が選びます。

| モード | 用途 | 適用する skill（左から順） |
|---|---|---|
| `doc`（既定） | 専門的な文書や社内の公的な文書。仕様書、報告書、議事録、提案書、README など | japanese-tech-writing → natural-japanese → yomiyasu |
| `blog` | ブログ記事など、不特定多数の読み手に向けた文章 | japanese-tech-writing → cognitive-rhythm-writing → natural-japanese → yomiyasu |

モードを判定できない場合は、`doc` モードで動作します。ファイルを渡した場合はそのファイルを結果で上書きし、テキストを貼り付けた場合は結果を返答に書きます。

### socratic-tutor-ja

- socratic-tutor-ja: 指定したトピックを、ソクラテス式の問答で習得するまで教えます。最初に診断の質問で出発点を判定し、サブスキルごとのレベル（0〜5）をスキルマップで管理します。質問は一度に1つで、間隔をあけた復習と最終評価があります。「〜を教えて」「クイズを出して」のように、教えてほしいとはっきり頼んだときに使います。単発の質問には使いません。

この skill は、Jane Street の [socratic-tutor](https://github.com/janestreet/agent_skills)（MIT License、Copyright (c) 2026 Jane Street Group, LLC）を日本語に訳し、日本語のトリガー語とコマンドを加えたものです。Jane Street の公式版ではありません。原典の著作権表示と許諾表示は [`plugins/socratic-tutor-ja/LICENSE`](plugins/socratic-tutor-ja/LICENSE) に原文のまま収録しています。上流の方針により、この翻訳を上流に提案することはしません。

### digital-agency-html

- digital-agency-html: [デジタル庁デザインシステム](https://design.digital.go.jp/)に準拠した HTML を作ります。デザイントークン（色、タイポグラフィ、余白、角丸）、コンポーネントのパターン、アクセシビリティの指針（JIS X 8341-3 / WCAG 2.2 AA）に従うよう指示する、数行だけの skill です。

### pr-review-catchup

- pr-review-catchup: 1つのリポジトリで自分のレビューを待っている PR について、前回レビューしてからの変更、指摘するコメントの案、承認してよいかをまとめます。対象は今いるリポジトリ（または引数で渡した `owner/repo`）だけです。材料の収集は読み取り専用のスクリプト（`scripts/collect.sh`）で行います。承認やコメントの投稿は、利用者がはっきり頼んだときにだけ行います。[GitHub CLI](https://cli.github.com/)（`gh`）にログインしている必要があります。

### 学習系プラグイン

未知の分野を学ぶ際、知識の不足で AI や専門家に適切な質問をできない問題に対処する5つの skill です。すべて個別にインストールでき、他のプラグインや特定の検索 API、追加のスクリプトを必須としません。既定の出力言語は日本語です。

| プラグイン | 使う場面 | 主な成果物 |
|---|---|---|
| domain-mapper | その分野にどんな領域があるか、何から学ぶべきかを知りたい | 知識マップ、概念の関係、推奨学習順序 |
| vocabulary-discovery | 専門家の語彙や検索語を知らず、曖昧な表現しかできない | 日英の専門用語、使い分け、検索語・指示例 |
| question-discovery | 何が分からないか分からず、自分が聞くべき質問を考えられない | 優先順位・段階・質問の意義を添えた質問集 |
| knowledge-gap-analyzer | 既存の知識や経験から学習目標までの差分を知りたい | 根拠付きの理解度診断、優先する学習項目 |
| prompt-translator | やりたいことは分かるが、AI への具体的な指示にできない | そのまま使えるプロンプト、追加した用語の説明 |

利用例: 最初に `domain-mapper` で分野の地図を作り、`vocabulary-discovery` で語彙を獲得し、`question-discovery` で質問を見つけます。すでに関連する経験がある場合は `knowledge-gap-analyzer` から始めても構いません。実践時に `prompt-translator` で具体的な指示に変換します。この順序は必須ではなく、各 skill は単体で完結します。別の skill を自動起動しません。

`question-discovery` は利用者が AI や専門家に対して聞く質問を作り、`knowledge-gap-analyzer` は必要に応じて短い診断をします。一方、既存の `socratic-tutor-ja` は AI が利用者に質問して習得まで教える skill です。継続的な指導が必要な場合に使い分けてください。

## ja-refine が利用する外部 skill

`ja-refine` は以下の skill に依存しています。**どれも、このリポジトリにはコピーしていません。** マーケットプレイスのマニフェストには、各上流の取得元と、固定するコミットだけを書いています。インストール時に、Claude Code が上流から取得します。

| プラグイン | 上流 | 作者 | ライセンス |
|---|---|---|---|
| yomiyasu | https://github.com/nanaism/yomiyasu (v3.1.0) | nanaism | MIT |
| natural-japanese | https://github.com/coji/natural-japanese (v2.0.0) | coji | MIT |
| japanese-tech-writing | https://gist.github.com/k16shikano/fd287c3133457c4fd8f5601d34aa817d | k16shikano | Unlicense |
| cognitive-rhythm-writing | https://gist.github.com/k16shikano/eb2929f13ed19c97188393d297be8432 | k16shikano | Unlicense |

2つの gist の中身はそれぞれ `SKILL.md` 1つだけで、単体ではプラグインではありません。マーケットプレイスのエントリで各 gist の git URL をプラグインのソースとして登録し、Claude Code が skill として認識できるようにしています。

外部 skill はコミットを固定しているので、上流が更新されても自動では切り替わりません。切り替える手順は「外部 skill がバージョンアップしたとき」に書いています。

natural-japanese は lint スクリプトを [`uv`](https://docs.astral.sh/uv/) で実行し、yomiyasu は Python 3 でチェックを実行します。これらがない環境では、各 skill は目視での確認に切り替えます。

## インストール

```
/plugin marketplace add hirokita117/common-skill
/plugin install skill-check@common-skill
/plugin install eli13@common-skill
/plugin install ja-refine@common-skill
/plugin install socratic-tutor-ja@common-skill
/plugin install digital-agency-html@common-skill
/plugin install pr-review-catchup@common-skill
/plugin install domain-mapper@common-skill
/plugin install vocabulary-discovery@common-skill
/plugin install question-discovery@common-skill
/plugin install knowledge-gap-analyzer@common-skill
/plugin install prompt-translator@common-skill
```

2行目以降は、使いたいプラグインの行だけを実行します。

`ja-refine` をインストールすると、上記の4つの外部プラグインも依存関係としてインストールされます。

インストール後は、次のように skill を呼び出します。

```
/skill-check:skill-check [skill フォルダのパス]
/eli13:eli13 [トピック]
/ja-refine:ja-refine [doc|blog] [ファイルまたは依頼内容]
/socratic-tutor-ja:socratic-tutor-ja [学びたいトピック]
/digital-agency-html:digital-agency-html [作りたい HTML の内容]
/pr-review-catchup:pr-review-catchup [owner/repo]
/domain-mapper:domain-mapper [トピック・学ぶ目的]
/vocabulary-discovery:vocabulary-discovery [分野・知りたい概念・曖昧な表現]
/question-discovery:question-discovery [トピック・学ぶ目的]
/knowledge-gap-analyzer:knowledge-gap-analyzer [学習目標・現在の知識や経験]
/prompt-translator:prompt-translator [やりたいこと・対象AI・制約]
```

### 以前の common-skill プラグインから移行する

skill-check と eli13 は、以前は `common-skill` という1つのプラグインに入っていました。このプラグインは廃止したので、インストール済みの場合は次の手順で入れ替えます。呼び出し名も `/common-skill:skill-check` から `/skill-check:skill-check` のように変わります。

```
/plugin marketplace update common-skill
/plugin uninstall common-skill@common-skill
/plugin install skill-check@common-skill
/plugin install eli13@common-skill
```

## 外部 skill がバージョンアップしたとき

外部 skill の新しいバージョンを使うには、このリポジトリの管理者が `.claude-plugin/marketplace.json` を更新します。更新しないかぎり、利用者の環境には固定したコミットの内容が入り続けます。

### 管理者の手順

1. 上流の変更内容を読みます。GitHub のリポジトリならリリースノートと差分を、gist ならリビジョンの差分を確認します。`ja-refine` は各 skill の次の部分を前提にしているので、ここが変わっていないかを確かめます。

   | skill | `ja-refine` が前提にしている部分 |
   |---|---|
   | yomiyasu | 検査コマンドの `run --stdin`、`verify --final -`、`--state-dir`。文書の種類（`formal`、`article` など）と読み手（`expert`、`informed`、`general`）の名前 |
   | natural-japanese | lint の `--genre`（`tech`、`business`、`essay`）。深さの指定（`quick`、`full`） |
   | japanese-tech-writing、cognitive-rhythm-writing | frontmatter の `name`。この名前が skill の呼び出し名になります |

2. 固定するコミットの SHA を調べます。

   ```
   git ls-remote https://github.com/nanaism/yomiyasu 'refs/tags/<タグ>^{}'
   git ls-remote https://github.com/coji/natural-japanese 'refs/tags/<タグ>^{}'
   git ls-remote https://gist.github.com/k16shikano/<gist の ID>.git HEAD
   ```

   タグの後ろの `^{}` は、タグが指すコミットの SHA を得るための指定です。この指定で何も表示されないタグでは、`^{}` を外して調べます。

3. `.claude-plugin/marketplace.json` の該当エントリを書き換えます。`sha` を新しい SHA にし、`ref` があれば新しいタグにします。`description` と、この README の表に書いたバージョンも合わせて直します。

4. 前提にしている部分が変わっていた場合は、`plugins/ja-refine/skills/ja-refine/SKILL.md` をそれに合わせて直し、`plugins/ja-refine/.claude-plugin/plugin.json` と `marketplace.json` にある `ja-refine` の `version` を上げます。

5. `claude plugin validate .` でマニフェストを検証し、文章を1つ `ja-refine` に通して動作を確かめてから、`main` にマージします。

### 利用者の手順

管理者が `main` を更新したあと、次を実行して Claude Code を再起動します。

```
/plugin marketplace update common-skill
/plugin update ja-refine@common-skill
```

外部 skill が更新されないときは、そのプラグインを個別に更新します（例: `/plugin update yomiyasu@common-skill`）。

## 構成

```
common-skill/
├── .claude-plugin/
│   └── marketplace.json   # マーケットプレイスの定義（自前11個 + 外部4つ）
└── plugins/
    ├── skill-check/       # skill-check プラグイン
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── skill-check/
    │           ├── SKILL.md
    │           └── scripts/
    │               ├── check_skill.py
    │               └── list_skills.py
    ├── eli13/             # eli13 プラグイン
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── eli13/
    │           └── SKILL.md
    ├── ja-refine/         # ja-refine プラグイン
    │   ├── .claude-plugin/
    │   │   └── plugin.json   # 4つの依存関係を宣言
    │   └── skills/
    │       └── ja-refine/
    │           └── SKILL.md
    ├── socratic-tutor-ja/ # socratic-tutor-ja プラグイン（Jane Street の socratic-tutor の日本語訳）
    │   ├── LICENSE        # 原典の MIT License と翻訳部分の著作権表示
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── socratic-tutor-ja/
    │           └── SKILL.md
    ├── digital-agency-html/  # digital-agency-html プラグイン
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── digital-agency-html/
    │           └── SKILL.md
    ├── pr-review-catchup/    # pr-review-catchup プラグイン
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── pr-review-catchup/
    │           ├── SKILL.md
    │           └── scripts/
    │               └── collect.sh   # PR ごとの材料を集める（読み取り専用）
    ├── domain-mapper/
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── domain-mapper/
    │           └── SKILL.md
    ├── vocabulary-discovery/
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── vocabulary-discovery/
    │           └── SKILL.md
    ├── question-discovery/
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── question-discovery/
    │           └── SKILL.md
    ├── knowledge-gap-analyzer/
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── knowledge-gap-analyzer/
    │           └── SKILL.md
    └── prompt-translator/
        ├── .claude-plugin/
        │   └── plugin.json
        └── skills/
            └── prompt-translator/
                └── SKILL.md
```
