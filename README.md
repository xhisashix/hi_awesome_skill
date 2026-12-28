# hi_awesome_skill

自作の Agent Skills を、会社の PC や他のリポジトリへ **`gh skill`（GitHub CLI）** と **Claude Code（`plugin install`）** の両方から導入できるようにするための共有リポジトリ雛形です。

`skills/<skill-name>/SKILL.md` を **Single Source of Truth（単一ソース）** として管理し、同じリポジトリ構成のまま両方のツールから利用できます。

## リポジトリ構成

```text
hi_awesome_skill/
├── .claude-plugin/
│   ├── marketplace.json        # Claude Code マーケットプレイス定義
│   └── plugin.json             # Claude Code プラグイン定義（./skills/ を自動検出）
├── skills/
│   ├── backlog-task-manager/   # 個人用Backlogタスク管理・チケット生成スキル
│   │   ├── SKILL.md
│   │   ├── examples/
│   │   │   └── sample-tickets.md
│   │   └── resources/
│   │       └── templates.md
│   ├── create-pr-body/         # PRタイトル・本文の自動生成スキル
│   │   ├── SKILL.md
│   │   ├── examples/
│   │   │   └── sample-pr.md
│   │   └── resources/
│   │       └── templates.md
│   └── dev-workflow/           # 5フェーズ開発ワークフロー＆ドキュメント同期スキル
│       ├── SKILL.md
│       └── resources/
│           └── checklists.md
├── scripts/
│   ├── new-skill.sh            # 新規スキル雛形作成スクリプト
│   └── validate.sh             # マニフェスト・SKILL.md 構造バリデーション
├── .gitignore
├── LICENSE
└── README.md
```

## 収録スキル一覧

| スキル名 | 概要 |
| :--- | :--- |
| `backlog-task-manager` | 個人用Backlog向けに「親1枚＋子3枚」等のローカルMarkdownチケットノート一式を作成・管理する（課題キー書き戻し・中断メモ追記・親転記対応／API・MCPは実行せず手動登録用） |
| `create-pr-body` | Git の差分・コミット履歴・ブランチ名・PRテンプレートを解析し、高品質な PR タイトルと本文を作成する |
| `dev-workflow` | 要件定義 → 設計（ドキュメント影響特定） → 実装 → テスト・品質ゲート → レビュー＆ドキュメント同期の 5 フェーズ標準開発フローを実行する |

---

## 導入方法 1: `gh skill`（GitHub CLI v2.90.0+）

GitHub CLI の `gh skill` を使って、必要なスキルだけをプロジェクト単位または PC 全体（ユーザー単位）に導入できます。

### 対話的にスキルを選んでインストール

```bash
gh skill install xhisashix/hi_awesome_skill
```

### スキル名を指定してインストール

```bash
# 現在のリポジトリ（プロジェクト）に導入（--scope project がデフォルト）
gh skill install xhisashix/hi_awesome_skill create-pr-body --scope project
gh skill install xhisashix/hi_awesome_skill dev-workflow --scope project

# 自分の PC 全体に導入（どのリポジトリからでも利用可能）
gh skill install xhisashix/hi_awesome_skill create-pr-body --scope user
```

### よく使うオプション・運用コマンド

```bash
# 対象エージェントを指定してインストール
gh skill install xhisashix/hi_awesome_skill create-pr-body --agent claude-code
gh skill install xhisashix/hi_awesome_skill create-pr-body --agent github-copilot
gh skill install xhisashix/hi_awesome_skill create-pr-body --agent cursor

# リリースタグ（バージョン）を固定してインストール
gh skill install xhisashix/hi_awesome_skill create-pr-body@v0.1.0
gh skill install xhisashix/hi_awesome_skill dev-workflow --pin v0.1.0

# 導入済みスキルのアップデート
gh skill update

# ローカルのリポジトリからインストールをテスト
gh skill install . --from-local

# 公開・リリース前のバリデーション（GitHub CLI 側チェック）
gh skill publish --dry-run
```

---

## 導入方法 2: Claude Code（`plugin install`）

Claude Code のプラグイン機能では、このリポジトリをマーケットプレイスとして登録し、プラグイン `hi-awesome-skill` をインストールします（`./skills/` 配下の全スキルが自動で読み込まれます）。

### 1. マーケットプレイスを登録する

```bash
# ターミナルから実行する場合
claude plugin marketplace add xhisashix/hi_awesome_skill

# Claude Code の対話セッション内から実行する場合
/plugin marketplace add xhisashix/hi_awesome_skill
```

### 2. プラグインをインストールする

```bash
# ターミナルから実行する場合
claude plugin install hi-awesome-skill@hi-awesome-skill

# スコープを指定する場合（user / project / local）
claude plugin install hi-awesome-skill@hi-awesome-skill --scope user
claude plugin install hi-awesome-skill@hi-awesome-skill --scope project
claude plugin install hi-awesome-skill@hi-awesome-skill --scope local

# Claude Code の対話セッション内から実行する場合
/plugin install hi-awesome-skill@hi-awesome-skill
```

### 3. リポジトリ・チームで自動共有する（`.claude/settings.json`）

他のリポジトリの `.claude/settings.json` に以下を追記してコミットすると、そのリポジトリを開いたメンバーへ同じプラグイン構成を共有できます。

```json
{
  "extraKnownMarketplaces": {
    "hi-awesome-skill": {
      "source": {
        "source": "github",
        "repo": "xhisashix/hi_awesome_skill"
      }
    }
  },
  "enabledPlugins": {
    "hi-awesome-skill@hi-awesome-skill": true
  }
}
```

### 4. ローカルでの動作確認

```bash
# プラグインマニフェストの検証
claude plugin validate .

# インストールせずにローカルディレクトリをプラグインとして読み込んで起動
claude --plugin-dir .
```

---

## 新しいスキルの追加手順

`./skills/` 配下にディレクトリを追加するだけで、`gh skill` と Claude Code の両方に自動で認識されます（`.claude-plugin/` の書き換えは不要です）。

```bash
# 1. 雛形を作成する
./scripts/new-skill.sh my-skill "スキルの説明（何をいつ行うか）"

# 2. 生成された SKILL.md を編集する
#    skills/my-skill/SKILL.md

# 3. 構造とマニフェストを検証する
./scripts/validate.sh

# 4. 必要に応じて gh skill / claude CLI の検証も実行する
#    gh skill publish --dry-run
#    claude plugin validate .

# 5. コミット & プッシュ（必要に応じてリリース用タグも作成）
git add .
git commit -m "feat: add my-skill"
git push origin main
# git tag v0.1.0 && git push origin v0.1.0
```

---

## 会社の PC や Private リポジトリで使う際のポイント

### 1. Private リポジトリの認証

このリポジトリを **Private** にして運用する場合でも、会社の PC 側で GitHub へのアクセス権限があればそのまま導入できます。

- **`gh skill` の場合**: 事前に `gh auth login` でログインしておく（GitHub Enterprise / SAML SSO が有効な組織リポジトリの場合は、対象組織への SSO 認可も完了させておく）。
- **Claude Code の場合**: `gh` CLI 認証または SSH 鍵が設定されていれば取得できます。SSH 接続が必要な場合は `marketplace add` 時に Git URL（例: `git@github.com:xhisashix/hi_awesome_skill.git`）を指定してください。
- **会社の機密情報を入れない**: 個人用リポジトリと会社用で使い分ける場合は、社内固有の手順・API・ドメイン知識を含むスキルは社内向け Private リポジトリに分離することを推奨します。

### 2. 将来スキルが増えて複数プラグインに分割したくなった場合

現在は「1リポジトリ = 1プラグイン（`hi-awesome-skill`）」のシンプルな構成ですが、ジャンルごとにプラグインを分けて選択インストールできるようにしたい場合は、以下のように `plugins/` 配下へ分割できます。

```text
hi_awesome_skill/
├── .claude-plugin/
│   └── marketplace.json
└── plugins/
    ├── frontend-skills/
    │   ├── .claude-plugin/
    │   │   └── plugin.json
    │   └── skills/
    │       └── ui-review/
    │           └── SKILL.md
    └── backend-skills/
        ├── .claude-plugin/
        │   └── plugin.json
        └── skills/
            └── api-design/
                └── SKILL.md
```

`plugins/<bundle>/skills/<skill>/SKILL.md` の形式は、`gh skill` の自動検出規約と Claude Code マーケットプレイスの両方に対応しています。
