# Renovate

依存関係の自動更新ツール。GitHub App（Mend Renovate）として動作し、バージョン更新のPRを自動作成します。

## 概要

[Mend Renovate](https://github.com/apps/renovate) をGitHub Appとしてインストールして運用しています。

- スケジュール: 毎週土曜の午前9時（JST）まで
- Dependency Dashboard: リポジトリの issue として作成され、検出された更新の一覧と状態を確認できる
- PRには `dependencies` ラベルが自動付与される

## 設定ファイル

リポジトリルートの `renovate.json` で設定を管理しています。

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended", "group:allNonMajor", "helpers:pinGitHubActionDigests"],
  "enabledManagers": ["github-actions", "mise", "pre-commit", "custom.regex"],
  "labels": ["dependencies"],
  "timezone": "Asia/Tokyo",
  "schedule": ["before 9am on saturday"],
  "minimumReleaseAge": "3 days",
  "packageRules": [
    {
      "matchUpdateTypes": ["minor", "patch"],
      "automerge": true
    },
    {
      "matchManagers": ["mise"],
      "matchDepNames": ["python"],
      "allowedVersions": "~3.12"
    },
    {
      "matchManagers": ["mise"],
      "matchDepNames": ["npm:ccusage", "npm:@ccusage/codex"],
      "groupName": "ccusage"
    },
    {
      "matchManagers": ["mise"],
      "matchDepNames": ["eza"],
      "allowedVersions": "<=0.23.4",
      "description": "eza 0.23.5 is not published to crates.io yet, so the asdf plugin (cargo-quickinstall) cannot install it. Remove this cap once crates.io catches up."
    },
    {
      "matchDepNames": ["rysk-tanaka/workflows"],
      "enabled": false
    }
  ],
  "customManagers": [
    {
      "customType": "regex",
      "description": "Track pinned PyPI-backed MCP server versions in MCP config and docs. The depName group is an explicit allowlist (extend with `|` when pinning another PyPI package) so npm-backed entries (@playwright/mcp, @drawio/mcp) are not matched as PyPI packages.",
      "managerFilePatterns": ["/(^|/)\\.mcp\\.json$/", "/^docs/mcp\\.md$/"],
      "matchStrings": ["(?<depName>awslabs\\.aws-documentation-mcp-server)@(?<currentValue>\\d+(?:\\.\\d+)+)"],
      "datasourceTemplate": "pypi"
    }
  ]
}
```

各フィールドの説明。

- `extends` - `config:recommended` で推奨プリセットを適用（range更新なし等）。`prHourlyLimit` のデフォルト 2 件/時に小粒な更新が詰まって後回しにならないよう、`group:allNonMajor` で minor / patch 更新を 1 PR に集約し、major と digest は個別 PR とする。`helpers:pinGitHubActionDigests` で GitHub Actions をコミット SHA にピン留めする
- `enabledManagers` - 有効にするマネージャを限定。対応しているマネージャは以下の4つ
  - `github-actions` - `.github/workflows/` 内のアクションバージョン
  - `mise` - `.config/mise/config.toml` のツールバージョン
  - `pre-commit` - `.pre-commit-config.yaml` のフックバージョン
  - `custom.regex` - 正規表現ベースのカスタムマネージャ（後述の customManagers セクション参照）
- `labels` - 作成されるPRに付与するラベル
- `timezone` / `schedule` - 更新チェックのスケジュール
- `minimumReleaseAge` - 公開直後に取り下げられたバージョンや侵害されたパッケージを避けるため、リリースから 3 日経過するまで更新 PR を作成しない

### packageRules

`packageRules` でマネージャ・パッケージごとの挙動をカスタマイズできます。

上記の設定例では以下の5ルールを定義しています。

- マイナー・パッチ更新を自動マージ。破壊的変更の可能性があるメジャー更新と digest 更新は手動レビュー対象となる。SHA にピン留めした GitHub Actions もタグが上がる更新は通常どおり major / minor / patch として判定され、digest 更新になるのは `# v2` のようなタグ参照のまま参照先のコミットが変わった場合のみ。Renovate はデフォルトで GitHub の Auto-merge 機能（`platformAutomerge`）を使用するため、リポジトリ設定で「Allow auto-merge」が有効になっている必要がある
- Python のバージョンを `~3.12`（3.12.x の範囲）に制限。3.13 以降への自動更新PRが作成されなくなる
- `ccusage` と `@ccusage/codex` を `groupName` でグループ化。同一モノレポから公開されるパッケージのため、1つのPRにまとめる
- `eza` を `0.23.4` 以下に制限。0.23.5 が crates.io 未公開で、asdf プラグイン（cargo-quickinstall）がインストールできないため。crates.io に公開されたら制限を外す
- `rysk-tanaka/workflows` の更新を無効化。自前の reusable workflow は `@main` 参照で常に最新を使うため、digest のピン留め・更新 PR の対象から外す

### automerge と CI 検証

マイナー・パッチ更新の automerge を安全に運用するため、`.github/workflows/mise-install.yml` で `mise install` を実行する CI を設けています。

- `.config/mise/config.toml` が変更された PR に対して自動実行される
- `mise install` が失敗した場合、CI が red になり automerge がブロックされる
- GitHub Ruleset（"Require mise install check"）で `mise-install` ジョブを required status check に設定済み。Repository Admin は bypass 対象のため、main への直接 push には影響しない

これにより、ツールのインストールが失敗するバージョンが自動マージされるリスクを防止しています。

パッケージの指定には `matchDepNames` を使用します。以前は `matchPackageNames` が使われていましたが、Renovate v39 以降は `matchDepNames` に統一されています。

### customManagers

専用マネージャが存在しないファイル内のバージョン文字列は、regex カスタムマネージャで追従します。

現在は `awslabs.aws-documentation-mcp-server`（AWS Documentation MCP Server、詳細は `docs/mcp.md` 参照）を対象に、`.mcp.json` と `docs/mcp.md` 内の `awslabs.aws-documentation-mcp-server@X.Y.Z` を PyPI データソースで追跡しています。両ファイルが同一 PR で更新されるため、実設定とドキュメントの乖離が起きません。`depName` の選択肢は明示的な許可リストで、npm 由来のエントリ（`@playwright/mcp` 等）を PyPI パッケージとして誤検出しないようにしています。PyPI 由来の MCP サーバーを追加・固定する場合は選択肢に追記します。

注意点。

- regex はバージョン文字列の書き換えのみ行う。エンドポイント URL 変更などファイル構造の変更は手動対応
- `enabledManagers` に `custom.regex` を含めないと customManagers 定義があっても動作しない

## miseマネージャとの連携

Renovateの [mise マネージャ](https://docs.renovatebot.com/modules/manager/mise/) は `.config/mise/config.toml` の `[tools]` セクションからバージョンがピン留めされたツールを検出します。

### バージョンピン留めの要件

miseマネージャはセマンティックバージョニングに従う具体的なバージョン文字列のみを追跡対象とします。以下のような指定は検出対象外です。

- `latest` - 最新版の動的指定
- `lts` - LTSの動的指定
- パスやURL指定

このリポジトリでは以下のツールが追跡対象外となっています。

| ツール | バージョン指定 | 理由 |
| --- | --- | --- |
| node | `lts` | LTS追従で十分なため |

それ以外のツールはバージョンがピン留めされており、Renovateの追跡対象です。

claude-code（`aqua:anthropics/claude-code`）もピン留めされた追跡対象です。Renovate の更新は週次で `minimumReleaseAge` の待ち時間もあるため、それより早く最新版にしたいときは `mise run upgrade-claude` で手動更新します。

### 対応するツールバックエンド

miseマネージャは以下のバックエンドのツールを検出します。

- 標準ツール（`python = "3.12.12"` 等）
- `aqua:` プレフィックス
- `cargo:` プレフィックス
- `github:` プレフィックス
- `npm:` プレフィックス

## Dependency Dashboard

Renovateはリポジトリに "Dependency Dashboard" という issue を自動作成します。

- 検出された依存関係と現在のバージョン、最新バージョンを一覧表示
- チェックボックスで個別に更新PRの作成を手動トリガーできる
- スケジュール外のタイミングで更新したい場合に便利

## PRマージ後のローカル対応

Renovate PRをマージした後、ローカル環境を同期するには `git pull` の後に以下を実行します。

```bash
mise run sync-tools
```

`sync-tools` タスクは `mise install`（新バージョン導入）→ 不要バージョンの一覧表示と `y/N` 確認付き削除 → 削除後の注意表示（python 削除時は `.venv` や uv tool の環境の再作成）→ Codex CLI の健全性チェック（バージョン遅れ・設定モデルの撤去検知）をまとめて実行します。確認をスキップしたい場合は `mise run sync-tools --yes` を使います。

以下は `sync-tools` が内部で行う処理を手動で実行する場合の手順です。

```bash
git pull
mise install
```

`mise install` は `config.toml` に記載された新しいバージョンをインストールします。ただし旧バージョンの自動削除は行いません。

旧バージョンが蓄積した場合は `mise prune -y` でまとめて削除できます。`-y` を付けないと対話的UIが起動します。

```bash
# 不要なバージョンの確認
mise ls --prunable

# まとめて削除
mise prune -y
```

`mise prune` は `~/.local/state/mise/tracked-configs` に登録された全リポジトリの設定を参照し、いずれのリポジトリからも使われていないバージョンのみを削除します。

python の旧バージョンを削除すると、そのバージョンで作成した `.venv` や uv tool、mise の `pipx:` ツールの環境は Python 実体への symlink が切れて動かなくなります。`uv sync`、`uv tool install --reinstall <pkg>`、`mise install -f pipx:<tool>` で再作成してください。starship は `.zshrc` で init スクリプト内の絶対パスを PATH 解決形に書き換えているため、旧バージョンを削除してもプロンプトは壊れません。ただし、この書き換えより前の `.zshrc` で起動したシェルには絶対パスが残るので、一度 `exec zsh` で再初期化してください。

なお `mise upgrade` は `latest` のような動的バージョン指定の場合に旧バージョンの自動削除を行いますが、ピン留め運用（`uv = "0.10.6"` 等）では旧バージョンは削除されません。

## ローカル実行

`renovate` コマンドの `--platform=local` オプションでローカル環境から実行できます。設定の検証や更新チェックの確認に便利です。

### 基本的な使い方

```bash
# 設定の検証と検出結果の確認（extractのみ）
LOG_LEVEL=debug npx renovate --platform=local --dry-run=extract

# レジストリへの問い合わせまで実施（lookupまで）
LOG_LEVEL=debug npx renovate --platform=local --dry-run=lookup

# 全処理を実行（PRは作成されない、ローカルブランチが作られる）
LOG_LEVEL=debug npx renovate --platform=local --dry-run=full
```

### dryRunモード

| モード | 動作内容 |
| --- | --- |
| extract | 設定ファイルの解析とパッケージ検出のみ |
| lookup | extract + レジストリへの最新バージョン問い合わせ |
| full | lookup + ブランチ作成（PRは作成しない） |

### GitHubトークンの有無

- トークンなし: パブリックレジストリへの問い合わせは可能だが、GitHub API のレート制限に達しやすい
- トークンあり: `GITHUB_TOKEN` または `GITHUB_COM_TOKEN` を設定するとレート制限が緩和される

```bash
# トークンを指定して実行
GITHUB_COM_TOKEN=$(gh auth token) LOG_LEVEL=debug npx renovate --platform=local --dry-run=lookup
```

### 別プロジェクトでの活用

`--platform=local` はリポジトリに `renovate.json` がなくても実行できます。依存関係の更新状況を一時的に確認したい場合に使えます。

```bash
# 任意のプロジェクトディレクトリで実行
cd /path/to/project
LOG_LEVEL=debug npx renovate --platform=local --dry-run=lookup
```

## 参考

- [Renovate Docs](https://docs.renovatebot.com/)
- [Mend Developer Portal](https://developer.mend.io/) - GitHub App のダッシュボード、ログ確認
- [mise manager - Renovate Docs](https://docs.renovatebot.com/modules/manager/mise/)
- [Configuration Options - Renovate Docs](https://docs.renovatebot.com/configuration-options/)
