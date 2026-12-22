# dotfiles

MacOS用の初期セットアップを行います。

## ディレクトリ構造

```text
.
├── .zshrc                            # Zshメイン設定（インタラクティブシェル用）
├── .zshenv                           # Zsh環境設定（全シェルで読み込み）
├── .zprofile                         # Zshログインシェル設定
├── .vimrc                            # Vim設定
├── .gitconfig.managed                # Git設定（リポジトリ管理、includeで読み込み）
├── .mcp.json                         # MCPサーバー設定（プロジェクトスコープ）
├── .claudeignore                     # Claude Codeコンテキスト除外設定（プロジェクトスコープ）
├── Brewfile                          # Homebrewパッケージ定義
├── .wakatime.cfg.template            # WakaTime設定テンプレート
├── .ssh/                             # SSH設定
│   └── config_docker.template        # Docker用SSH設定テンプレート
├── .aws/                             # AWS CLI補助設定
│   ├── config                        # AWSプロファイル定義（transcryptで暗号化してコミット）
│   └── op-aws-credentials.sh         # credential_process用1Passwordヘルパー
├── .codex/                           # Codex CLI設定
│   ├── config.toml                   # ユーザーレベル設定（AGENTS.mdは~/.claude/CLAUDE.mdへのsymlink）
│   ├── lite.config.toml              # 軽量プロファイル（codex --profile lite、軽量モデル）
│   ├── quick.config.toml             # 高速レビュープロファイル（codex --profile quick）
│   ├── important.config.toml         # 重要レビュープロファイル（codex --profile important）
│   ├── app-server-daemon/            # codex app-server daemon設定
│   │   └── settings.json             # 自動更新の無効化（リモート実行ホストのみ初回コピーで配置）
│   └── skills/                       # Codex用スキル（auto-commit / suggest-branch は独立実装、cloudwatch-logs は Claude側 symlink に依存）
│       ├── auto-commit/              # コミットメッセージ自動生成
│       ├── suggest-branch/           # ブランチ名提案
│       └── cloudwatch-logs/          # CloudWatchログ取得（~/.claude/skills/cloudwatch-logs/cloudwatch_logs.py を呼び出す）
├── .gemini/                          # Antigravity CLI設定
│   └── config/
│       └── mcp_config.json           # MCPサーバー設定（config.json等の実行時状態は管理対象外）
├── .claude/                          # Claude Code設定
│   ├── CLAUDE.md                     # グローバル指示
│   ├── rules/                        # 条件付きルール（pathsフロントマターでスコープ）
│   │   ├── python.md                 # Pythonルール（*.py, pyproject.toml等）
│   │   ├── markdown.md               # Markdownルール（*.md, *.mdx）
│   │   └── design-decisions.md       # 設計判断記録方針（CLAUDE.md, docs/）
│   ├── settings.json                 # グローバル設定
│   ├── hooks/                        # フックスクリプト
│   │   └── suggest-effort.sh         # effortレベル提案（UserPromptSubmit）
│   ├── commands/                     # カスタムコマンド
│   │   ├── check-bg.md               # バックグラウンドタスク結果確認
│   │   ├── hunk-review.md            # Hunkライブセッション経由のdiffレビュー
│   │   ├── permalink.md              # パーマリンクコマンド
│   │   └── uv-init.md                # Pythonプロジェクト初期化
│   ├── skills/                       # カスタムスキル（symlink 表記の項目は mise run setup-skills 実行後に配置）
│   │   ├── catalog.json              # スキルメタデータ（単一の情報源）
│   │   ├── .markdownlint-cli2.jsonc  # markdownlint設定
│   │   ├── auto-commit/              # コミットメッセージ自動生成（symlink: rysk-tanaka/skills）
│   │   ├── await-ci/                 # CIチェック状態確認・完了待機（symlink: rysk-tanaka/skills）
│   │   ├── cloudwatch-logs/          # CloudWatchログ取得（symlink: rysk-tanaka/skills）
│   │   ├── drawio/                   # draw.io図表生成（symlink: rysk-tanaka/skills）
│   │   ├── drawio-aws/               # AWSアーキテクチャ図生成（symlink: rysk-tanaka/skills）
│   │   ├── pr/                       # プルリクエスト作成（symlink: rysk-tanaka/skills）
│   │   ├── resolve-review/           # PRレビュー指摘対応（symlink: rysk-tanaka/skills）
│   │   ├── suggest-branch/           # ブランチ名提案（symlink: rysk-tanaka/skills）
│   │   ├── empirical-prompt-tuning/  # mizchi/skillsから導入（gh skill install）
│   │   │   ├── SKILL.md              # スキル定義
│   │   │   └── SKILL-ja.md           # 日本語版
│   │   ├── claude-process/           # プロセス状況確認・クリーンアップ・監視
│   │   │   ├── SKILL.md              # スキル定義
│   │   │   ├── common.sh             # 共通関数
│   │   │   ├── check.sh              # プロセス状況確認スクリプト
│   │   │   ├── clean.sh              # プロセスクリーンアップスクリプト
│   │   │   └── monitor.sh            # プロセス監視スクリプト
│   │   ├── read-screen/              # cmuxペイン読み取り
│   │   │   ├── SKILL.md              # スキル定義
│   │   │   └── read-screen.sh        # ペイン読み取りスクリプト
│   │   ├── sync-brew/                # Brewfileアプリ追加
│   │   │   └── SKILL.md              # スキル定義
│   │   └── setup-workflows/          # GitHub Actionsワークフロー生成
│   │       └── SKILL.md              # スキル定義
├── .config/                          # 各種アプリケーション設定
│   ├── ccmanager/                    # ccmanagerセッション管理
│   │   └── config.json               # ccmanager設定
│   ├── cmux/                         # cmuxターミナル
│   │   └── cmux.json                 # cmux設定
│   ├── tmux/                         # tmux設定
│   │   ├── tmux.conf                 # tmux一般設定
│   │   └── zed-attach.sh             # Zedターミナル用アタッチスクリプト
│   ├── zed/                          # Zedエディタ
│   │   ├── keymap.json               # キーマップ設定
│   │   ├── settings.json             # 一般設定
│   │   └── tasks.json                # タスク定義（Markdown → PDF等）
│   ├── markdown-pdf-cli/             # Markdown→PDF変換CLI
│   │   └── markdown-pdf-cli.cjs      # vscode-markdown-pdfのCLIラッパー
│   ├── ghostty/                      # Ghosttyターミナル
│   │   └── config                    # Ghostty設定
│   ├── hunk/                         # Hunk diffビューア
│   │   └── config.toml               # Hunk表示設定
│   ├── starship.toml                 # Starshipプロンプト設定
│   ├── git/                          # Git補助設定
│   │   └── ignore                    # グローバル除外設定
│   └── mise/                         # ツールバージョン管理
│       ├── config.toml               # miseの設定
│       ├── shell-functions.sh        # カスタムシェル関数
│       └── tasks/                    # miseタスク
├── .github/                          # GitHub関連
│   ├── pull_request_template.md      # PRテンプレート
│   └── workflows/                    # GitHub Actions
│       ├── claude-code-review.yml    # PRの自動レビュー
│       ├── claude.yml                # @claudeメンション応答
│       ├── mise-install.yml          # mise install検証（Renovate PR安全弁）
│       └── renovate-translate.yml    # Renovate PRリリースノート翻訳
├── .pre-commit-config.yaml           # pre-commitフック設定
├── .gitattributes                    # transcrypt透過暗号化の対象パターン定義
├── .markdownlint-cli2.jsonc          # markdownlint設定
├── renovate.json                     # Renovate依存関係自動更新設定
├── macos/                            # macOS設定
│   └── dock-apps.txt                 # Dockに並べるアプリ（mise run setup-dock で適用）
├── launchd/                          # LaunchAgent定義
│   ├── com.rysk.codex-app-server-daemon.plist # Codex app-server daemonをログイン時に起動（リモート実行ホストのみ）
│   ├── com.rysk.gc-docker.plist      # Dockerの古いイメージ等を週次でprune
│   ├── com.rysk.gc-rust-targets.plist # 休眠Rustプロジェクトのtargetを週次で削除
│   ├── com.rysk.gc-uv-cache.plist    # uvキャッシュを日次でprune
│   ├── com.rysk.gh-token-env.plist   # GH_TOKENをGUIセッションへ注入
│   ├── com.rysk.runcat-claude-usage.plist # Claudeのプラン使用制限を定期採取
│   ├── com.rysk.runcat-codex-usage.plist # Codexのプラン使用制限を定期採取
│   ├── runcat-claude-usage.sh        # Claude用カスタムメトリクスJSON生成
│   └── runcat-codex-usage.sh         # Codex用カスタムメトリクスJSON生成
└── docs/                             # ドキュメント
    ├── ccmanager.md                  # ccmanager導入ガイド
    ├── claude-code.md                # Claude Code設定詳細
    ├── cmux.md                       # cmuxターミナルガイド
    ├── git-worktree-runner.md        # git-worktree-runner導入ガイド
    ├── jujutsu.md                    # Jujutsu (jj) 導入ガイド
    ├── mcp.md                        # MCP設定詳細
    └── renovate.md                   # Renovate依存関係自動更新設定
```

## セットアップ

手順は認証の要否で2つのフェーズに分けています。フェーズ1はGitHubとApp Storeへのサインインだけで完了し、日常の開発環境が揃います。フェーズ2は1Password・SSH鍵・各サービスのアカウントを使う設定で、必要になった時点で個別に実施できます。ただしフェーズ1でコミット署名が必須になるため、コミットする前にフェーズ2の手順1・2を実施してください。

### 前提条件

- macOS（Apple Silicon）
- ユーザー名が `rysk` であること（`launchd/` 配下の plist や `.claude/settings.json` は `/Users/rysk` の絶対パスを前提としています。別ユーザーで使う場合は手順「Claude Code Skills のセットアップ」の注記を参照）

### フェーズ1: 基本環境

1. Xcode Command Line Tools・Rosetta 2・Homebrew のインストール

    Rosetta 2 は手順5の `mise install` で入る awscli が必要とします（Apple Silicon の新規環境には未インストール）。

    ```bash
    xcode-select --install
    softwareupdate --install-rosetta --agree-to-license
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
    ```

    インストーラが案内する `~/.zprofile` への追記は、手順4で本リポジトリの `.zprofile`（`brew shellenv` を含む）に置き換わるため省略できます。

2. リポジトリをクローン

    ```bash
    git clone https://github.com/rysk-tanaka/dotfiles.git ~/Repositories/rysk/dotfiles
    cd ~/Repositories/rysk/dotfiles
    ```

3. Homebrewパッケージのインストール

    Brewfileに定義されたパッケージとフォントをインストールします。Mac App Store 専用のアプリ（`mas` の項目）も含むため、事前に App Store へサインインしておきます。未サインインの場合は `mas` の項目だけが失敗します。

    ```bash
    brew bundle
    ```

    新規環境では、Homebrew の補完ディレクトリにグループ書き込み権限が付いているため、zsh 起動時に `zsh compinit: insecure directories` の警告が出ます。`compaudit` で対象が `/opt/homebrew/share` 配下だけであることを確認し、権限を外します。

    ```bash
    compaudit
    chmod go-w /opt/homebrew/share
    chmod -R go-w /opt/homebrew/share/zsh
    ```

4. シンボリックリンクの作成

    設定ファイルを適切な場所にシンボリックリンクします。AWS 関連の設定は、`.aws/config` が transcrypt で暗号化されており、`.aws/op-aws-credentials.sh` も 1Password を前提とするため、フェーズ2で配置します。

    ディレクトリの作成

    ```bash
    mkdir -p ~/.agents
    mkdir -p ~/.codex
    mkdir -p ~/.gemini/config
    mkdir -p ~/.claude
    mkdir -p ~/.config/ccmanager
    mkdir -p ~/.config/cmux
    mkdir -p ~/.config/ghostty
    mkdir -p ~/.config/git
    mkdir -p ~/.config/hunk
    mkdir -p ~/.config/tmux
    mkdir -p ~/.config/zed
    mkdir -p ~/Library/LaunchAgents
    ```

    設定ファイルのリンク

    ```bash
    # codex の config.toml は symlink にしない（統合版 ChatGPT アプリが機械状態を書き込むため）
    # 初回のみコピーで seed し、以後の意図的な変更は repo と ~/.codex/config.toml の両方に反映する
    cp -n ~/Repositories/rysk/dotfiles/.codex/config.toml ~/.codex/config.toml
    ln -sf ~/Repositories/rysk/dotfiles/.codex/lite.config.toml ~/.codex/lite.config.toml
    ln -sf ~/Repositories/rysk/dotfiles/.codex/quick.config.toml ~/.codex/quick.config.toml
    ln -sf ~/Repositories/rysk/dotfiles/.codex/important.config.toml ~/.codex/important.config.toml
    ln -sf ~/Repositories/rysk/dotfiles/.codex/skills ~/.codex/skills
    ln -sf ~/Repositories/rysk/dotfiles/.agents/skills ~/.agents/skills
    ln -sf ~/.claude/CLAUDE.md ~/.codex/AGENTS.md
    ln -sf ~/Repositories/rysk/dotfiles/.gemini/config/mcp_config.json ~/.gemini/config/mcp_config.json
    ln -sf ~/Repositories/rysk/dotfiles/.claude/settings.json ~/.claude/settings.json
    ln -sf ~/Repositories/rysk/dotfiles/.claude/CLAUDE.md ~/.claude/CLAUDE.md
    ln -sf ~/Repositories/rysk/dotfiles/.claude/commands ~/.claude/commands
    ln -sf ~/Repositories/rysk/dotfiles/.claude/rules ~/.claude/rules
    ln -sf ~/Repositories/rysk/dotfiles/.claude/scripts ~/.claude/scripts
    ln -sf ~/Repositories/rysk/dotfiles/.claude/skills ~/.claude/skills
    ln -sf ~/Repositories/rysk/dotfiles/.config/ccmanager/config.json ~/.config/ccmanager/config.json
    ln -sf ~/Repositories/rysk/dotfiles/.config/cmux/cmux.json ~/.config/cmux/cmux.json
    ln -sf ~/Repositories/rysk/dotfiles/.config/ghostty/config ~/.config/ghostty/config
    ln -sf ~/Repositories/rysk/dotfiles/.config/git/ignore ~/.config/git/ignore
    ln -sf ~/Repositories/rysk/dotfiles/.config/hunk/config.toml ~/.config/hunk/config.toml
    ln -sf ~/Repositories/rysk/dotfiles/.config/mise ~/.config/mise
    ln -sf ~/Repositories/rysk/dotfiles/.config/tmux/tmux.conf ~/.config/tmux/tmux.conf
    ln -sf ~/Repositories/rysk/dotfiles/.config/tmux/zed-attach.sh ~/.config/tmux/zed-attach.sh
    ln -sf ~/Repositories/rysk/dotfiles/.config/zed/keymap.json ~/.config/zed/keymap.json
    ln -sf ~/Repositories/rysk/dotfiles/.config/zed/settings.json ~/.config/zed/settings.json
    ln -sf ~/Repositories/rysk/dotfiles/.config/zed/tasks.json ~/.config/zed/tasks.json
    ln -sf ~/Repositories/rysk/dotfiles/.config/starship.toml ~/.config/starship.toml
    ln -sf ~/Repositories/rysk/dotfiles/.gitconfig.managed ~/.gitconfig.managed
    git config --global include.path ~/.gitconfig.managed
    ln -sf ~/Repositories/rysk/dotfiles/.vimrc ~/.vimrc
    ln -sf ~/Repositories/rysk/dotfiles/.zshrc ~/.zshrc
    ln -sf ~/Repositories/rysk/dotfiles/.zshenv ~/.zshenv
    ln -sf ~/Repositories/rysk/dotfiles/.zprofile ~/.zprofile
    ```

    `~/.config/mise`、`~/.claude/skills`、`~/.agents/skills` はディレクトリ単位の symlink のため、リンク先に実ディレクトリが既に存在すると、その中に入れ子の symlink が作られます。事前に存在しないことを確認してください。

    定期GCのLaunchAgent

    uvキャッシュの定期prune

    uvにはキャッシュの自動GCが無いため、毎日3時に `uv cache prune` を実行します（手動実行は `mise run gc-uv-cache`）。日次スケジュールの理由やロック競合時の挙動は plist 内のコメントを参照してください。

    ```bash
    ln -sf ~/Repositories/rysk/dotfiles/launchd/com.rysk.gc-uv-cache.plist ~/Library/LaunchAgents/
    launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.rysk.gc-uv-cache.plist
    ```

    Docker・Rust targetの定期GC

    Dockerの古いコンテナ・イメージ・builderキャッシュのpruneと、休眠Rustプロジェクトの `target/` 削除を毎週日曜に実行します（手動実行は `mise run gc-docker` / `mise run gc-rust-targets`）。volumeを対象外とした理由などの設計判断は各plist内のコメントを参照してください。

    ```bash
    ln -sf ~/Repositories/rysk/dotfiles/launchd/com.rysk.gc-docker.plist ~/Library/LaunchAgents/
    ln -sf ~/Repositories/rysk/dotfiles/launchd/com.rysk.gc-rust-targets.plist ~/Library/LaunchAgents/
    launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.rysk.gc-docker.plist
    launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.rysk.gc-rust-targets.plist
    ```

    リンク後はターミナルを開き直し、以降の手順は新しいシェルで実行します。

5. GitHub 認証と開発ツールのインストール

    `mise install` は多くのツールを GitHub Releases から取得するため、未認証の GitHub API の制限（1時間あたり60回）を1回の実行で使い切ります。先に gh でログインし、トークンを渡してから実行します。

    ```bash
    mise install aqua:cli/cli
    gh auth login
    export MISE_GITHUB_TOKEN="$(gh auth token)"
    mise install
    ```

    これにより、config.toml に定義されている以下のツールがインストールされます。

    - 1password-cli, awscli, aws-vault, delta, eza, go, jq, node, rust
    - 各種ユーティリティのnpmパッケージ
    - Python 3.12、ripgrep、Starship、Terraformなど

    `.zshenv` はシェル起動時に `gh auth token` から `MISE_GITHUB_TOKEN` を設定しますが、`gh auth login` より前に起動したこのシェルには反映されていないため、手動で `export` します。新しいシェルでは自動で設定されます。`GITHUB_TOKEN` は gh 自身のトークン解決（`gh auth switch`）を上書きしてしまうため使いません。

    GH_TOKEN の注入（cmux 用）

    cmux の PR サイドバーが認証付きで GitHub API をポーリングできるよう、ログイン時に `GH_TOKEN` を GUI セッションへ注入します。詳細は [docs/cmux.md](./docs/cmux.md) を参照してください。

    ```bash
    ln -sf ~/Repositories/rysk/dotfiles/launchd/com.rysk.gh-token-env.plist ~/Library/LaunchAgents/
    launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.rysk.gh-token-env.plist
    ```

6. Claude Code Skills のセットアップ

    公開可能な skill 群は別リポジトリ [`rysk-tanaka/skills`](https://github.com/rysk-tanaka/skills) で canonical 管理されており、dotfiles 側では symlink として配置します。`.claude/skills/` 配下の publishable skill ディレクトリ (auto-commit, pr, resolve-review 等) は `.gitignore` 済みのため、初回 clone 直後はファイルが存在しません。以下を実行して symlink を作成します。

    ```bash
    mise run setup-skills
    ```

    動作

    1. `~/Repositories/rysk/skills` が無ければ `https://github.com/rysk-tanaka/skills.git` から `git clone` (`SKILLS_REPO_URL` 環境変数で URL 上書き可)
    2. `~/Repositories/rysk/skills/skills/<name>/` を列挙し、`dotfiles/.claude/skills/<name>` への symlink を作成

    このステップを飛ばすと `/auto-commit` `/pr` `/resolve-review` などの Claude Code skill、`mise run auto-commit` / `mise run suggest-branch` (`.claude/skills/{auto-commit,suggest-branch}/collect.sh` を呼ぶ)、Codex の `cloudwatch-logs` (`~/.claude/skills/cloudwatch-logs/cloudwatch_logs.py` を参照) が失敗します。

    第三者がこの dotfiles を fork して利用する場合、`.claude/settings.json` の `permissions.allow` 絶対パス (`/Users/rysk/.claude/skills/...` 形式) を各自の HOME パスに書き換えてください。claude-code#14956 の制約で `~` 展開が効かないため、絶対パス指定が必須です。`launchd/` 配下の plist の `ProgramArguments` / `PATH` も同様に絶対パスなので、各自の HOME パスに書き換えてください (launchd は環境変数を展開しません)。

7. Homebrew未提供フォントのインストール

    Bizin Gothic NF（Ghostty/Zedで使用）をGitHub Releasesからインストールします。

    ```bash
    mise run setup-fonts
    ```

    mise未インストール時は直接実行も可能です。

    ```bash
    bash ~/Repositories/rysk/dotfiles/.config/mise/tasks/setup-fonts
    ```

8. git-worktree-runnerのインストール

    複数のAIエージェントが異なるブランチで並行作業する場合に便利なツールです。

    ```bash
    git clone https://github.com/coderabbitai/git-worktree-runner.git ~/Repositories/external/git-worktree-runner
    ```

    詳細は [git-worktree-runner](./docs/git-worktree-runner.md) を参照してください。

9. Dock・メニューバー等の macOS 設定

    Dock のアプリの並びと表示設定、メニューバー、スクロール方向などを適用します。

    ```bash
    mise run setup-dock
    mise run setup-macos
    ```

    - `setup-dock` は Dock を全消去してから `macos/dock-apps.txt` の順に並べ直します。未インストールのアプリはスキップします。並びを変える場合は、このファイルを編集して再実行します。あわせて Downloads フォルダの追加（区切り線の右）、Dock のサイズ（64）と自動非表示オフ、ホットコーナー（右下 = 画面をロック）も設定するため、既存のホットコーナー設定は上書きされます
    - `setup-macos` は `defaults` で設定を書き込みます。対象は、旧環境の値のうち新規インストール直後の既定値と異なるものだけです
    - ナチュラルなスクロールの変更は、再ログインするまで完全には反映されない場合があります

    以下は `defaults` で制御できない、または管理しないため、必要に応じて手動で設定します。

    - Control Center のモジュール（Wi-Fi、サウンドなど）のメニューバー表示。`NSStatusItem VisibleCC *` を書き換えても反映されないことを確認済みです。既定の表示（入力メニュー・Wi-Fi・Control Center・時計）で旧環境と同等になります
    - メニューバーのサードパーティ製アイコンとログイン項目。各アプリの設定で「ログイン時に起動」を有効にします
    - ウィジェット

### フェーズ2: アカウント連携

1. 1Password のセットアップ

    1Password アプリにサインインし、設定の「開発者」で「1Password CLI と連携」を有効化します。以降の手順で使う `op` コマンドがアプリ経由で認証されるようになります。

    ```bash
    op signin
    ```

2. Git のユーザー情報とコミット署名

    `.gitconfig.managed` は `commit.gpgsign = true`（SSH 署名）を有効にしており、ユーザー情報と署名鍵は `~/.gitconfig.local` から読み込みます。このファイルが無いとコミットが失敗するため、作成します。

    ```ini
    [user]
        name = <名前>
        email = <メールアドレス>
        signingkey = <署名に使うSSH公開鍵（ssh-ed25519 ...）>
    [gpg "ssh"]
        program = /Applications/1Password.app/Contents/MacOS/op-ssh-sign
    ```

    1Password の SSH 鍵アイテムにある「コミット署名を設定」から、同等の内容を生成できます。

3. 暗号化ファイルの復号（transcrypt）と AWS 設定

    `.aws/config` のように公開できないファイルはtranscryptで透過暗号化してコミットしています。フェーズ1で `mise install` 済みの1Password CLI（`op`）を使い、1Passwordに保存したパスワードで復号を有効化します。

    transcrypt はカレントディレクトリの git リポジトリに対して動作するため、リポジトリに移動してから実行します。

    ```bash
    cd ~/Repositories/rysk/dotfiles
    transcrypt -c aes-256-cbc --set-openssl-path=/usr/bin/openssl -p "$(op read 'op://Personal/dotfiles-transcrypt/password')" --yes
    ```

    `--set-openssl-path` は macOS 標準の LibreSSL を使う指定です。Homebrew の OpenSSL 3 は transcrypt が使う鍵導出方式（`EVP_BytesToKey`）を非推奨として扱い、`git status` のたびに警告を stderr へ出すため、警告を出さない LibreSSL を明示しています。transcrypt は `-md MD5` を明示指定しているため、どちらの実装でも暗号文はバイト一致します。

    注意点として、このリポジトリはprekのpre-commitフックが既に`.git/hooks/pre-commit`を使用しているため、transcryptの平文コミット防止フックは`.git/hooks/pre-commit-crypt`に保存されるだけで自動では有効化されません。暗号化自体はclean/smudgeフィルタが行うため、このフックが無くても暗号化には影響ありません。また、上記のtranscrypt実行時に`filter.crypt.required true`が自動設定されるため、フィルタが動作しない状態でのコミットはgit自体が失敗させます。手動での`git config`設定は不要です。

    復号後、AWS 関連の設定をリンクします。

    ```bash
    mkdir -p ~/.aws
    ln -sf ~/Repositories/rysk/dotfiles/.aws/config ~/.aws/config
    ln -sf ~/Repositories/rysk/dotfiles/.aws/op-aws-credentials.sh ~/.aws/op-aws-credentials.sh
    ```

4. Docker SSH設定の生成

    `build_lambda`関数で使用するDocker用SSH設定を生成します：

    ```bash
    # 新規環境では ~/.ssh が存在しないため作成する
    mkdir -p ~/.ssh && chmod 700 ~/.ssh

    # GitHubのホストキーを登録（セキュアなホスト検証のため）
    ssh-keyscan github.com >> ~/.ssh/known_hosts_docker

    # テンプレートから生成（使用するSSHキー名に置き換える）
    sed 's/{{SSH_KEY_FILE}}/id_ed25519/g' ~/Repositories/rysk/dotfiles/.ssh/config_docker.template > ~/.ssh/config_docker
    ```

    注意

    - `id_ed25519`の部分は、実際に使用しているSSHキーのファイル名に置き換えてください（例: `git01`, `id_rsa`など）
    - この設定では `StrictHostKeyChecking yes` を使用しており、MITM攻撃からの保護を提供します

5. RunCat Neoのカスタムメトリクス（任意）

    Claude Code と Codex にログインした後に実施します。

    ClaudeとCodexのプラン使用制限を定期的に `~/.runcat/claude-usage.json` と `~/.runcat/codex-usage.json` へ書き出し、RunCat Neoのメニューバーに表示します。実行間隔はそれぞれの plist の `StartInterval` で定義しています。JSONの更新はスクリプト側の責務で、RunCat Neo自体はファイルを監視するだけです。

    Claude側は現在のセッションと週間の制限を表示します。取得元はClaude Codeの `/usage` コマンドと同じ非公開APIで、認証にはKeychainの `Claude Code-credentials`（Claude Codeのログイン情報）を使います。

    Codex側は週間の制限とモデル別の枠、レートリミットのリセット権の残数を表示します。取得には `codex app-server` のJSON-RPC（`account/rateLimits/read`）を使うため、認証はcodex本体が `~/.codex/auth.json` で解決します。スクリプトはアクセストークンを扱いません。

    どちらも取得に失敗した場合は直近1時間以内に取得した値を再利用し、それも無い場合はメニューバーが `---` 表示に縮退します。ログアウトした直後も、キャッシュが残っている間は最後に取得した値を表示します。

    ```bash
    ln -sf ~/Repositories/rysk/dotfiles/launchd/com.rysk.runcat-claude-usage.plist ~/Library/LaunchAgents/
    ln -sf ~/Repositories/rysk/dotfiles/launchd/com.rysk.runcat-codex-usage.plist ~/Library/LaunchAgents/
    launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.rysk.runcat-claude-usage.plist
    launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.rysk.runcat-codex-usage.plist
    ```

    登録後、RunCat Neoの Settings > Metrics > Custom Metrics で「Add Custom Metrics Source」を選びます。ドット始まりのディレクトリはファイル選択ダイアログから辿れないため、`Cmd + Shift + G` で `~/.runcat/claude-usage.json` と `~/.runcat/codex-usage.json` のパスをそれぞれ直接入力します。

6. WakaTime設定の生成

    1PasswordからAPIキーを取得してWakaTime設定ファイルを生成します。

    ```bash
    mise run setup-wakatime
    ```

    前提条件

    - 1Password CLIがインストール済み（`mise install`で自動インストール）
    - 1Passwordの「work」vaultに「WakaTime」アイテムが登録済み
    - `op signin`で1Passwordに認証済み

    Claude Code用のWakaTimeプラグインの導入手順は [docs/claude-code.md](./docs/claude-code.md) を参照してください。Zed用のWakaTimeプラグインは、Zed内の Extensions パネルから「wakatime」を検索してインストールします。

7. Codex のリモート実行ホスト（任意）

    daemon の設定と LaunchAgent の登録は、別の Mac から `codex --remote` で接続される側のホストだけで実施します。接続する側の端末で使うのは、最後の `codex_remote` だけです。

    `codex app-server daemon` を常駐させ、Unix ソケットで待ち受けます。daemon の設定ファイルは、daemon が tmp 書き込み + rename で保存して symlink を実ファイルに置き換えるため、symlink にせず初回だけコピーします。自動更新は無効化しているため、brew の codex と daemon のバージョンは手動で揃えます。

    daemon は再起動を跨いで常駐しないため、LaunchAgent でログイン時に起動します。SSH 接続から起動した daemon が動いている場合は、先に止めてから登録します。

    ```bash
    mkdir -p ~/.codex/app-server-daemon
    cp -n ~/Repositories/rysk/dotfiles/.codex/app-server-daemon/settings.json ~/.codex/app-server-daemon/settings.json
    codex app-server daemon stop
    ln -sf ~/Repositories/rysk/dotfiles/launchd/com.rysk.codex-app-server-daemon.plist ~/Library/LaunchAgents/
    launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.rysk.codex-app-server-daemon.plist
    ```

    ホストではコミットに署名しないため、`~/.gitconfig.local` に以下を追記します。署名すると、エージェントがコミットするたびに 1Password の承認がホストのデスクトップに出て、作業が止まります。main には PR の squash merge で取り込み、GitHub の署名を付けます。手動で署名したいときは `git commit -S` を使います。

    ```ini
    [commit]
        gpgsign = false
    ```

    接続する側の端末では `codex_remote` で接続します。詳細は「カスタムシェル関数」の [codex_remote](#codex_remote) を参照してください。

    ```bash
    codex_remote <host>
    ```

    codex を更新するときは、両方の端末で `brew upgrade --cask codex` を実行してから、ホスト側で `codex app-server daemon update` を実行します。

8. LM Studio のトークン（LM Studio を動かすホストのみ）

    skills は LM Studio のトークンを `LM_API_TOKEN_COMMAND` で取得し、`.config/mise/config.toml` では `op read` を使います。LM Studio を動かすホストで SSH 経由や無人で使うと、`op` のロック解除がホストのデスクトップに出て止まるため、このホストだけトークンをファイルから読みます。

    切り替えはファイルの有無ではなく、git 管理外の `config.local.toml` で行います。他の端末にトークンのファイルが置かれても、ロック解除なしでは読めないようにするためです。

    トークンのファイルは、接続する側の端末から1回だけ送ります。承認はその端末に出ます。

    ```bash
    op read 'op://work/LM Studio m6m/credential' | ssh <host> 'umask 077; mkdir -p ~/.config/lm-studio && cat > ~/.config/lm-studio/token'
    ```

    ホストで `~/.config/mise/config.local.toml` を作成します。

    ```toml
    [env]
    LM_API_TOKEN_COMMAND = "cat ~/.config/lm-studio/token"
    ```

9. Claude Code の2つ目のアカウント（任意）

    `CLAUDE_CONFIG_DIR` で設定ディレクトリを分け、起動コマンドでアカウントを使い分けます。ログイン情報はディレクトリごとに保存されるため、切り替えのたびにログインし直す必要はありません。

    共通の設定をリンクします。

    ```bash
    mkdir -p ~/.claude-sub
    for f in settings.json CLAUDE.md commands rules scripts skills; do
      ln -sfn ~/Repositories/rysk/dotfiles/.claude/"$f" ~/.claude-sub/"$f"
    done
    ```

    git 管理外の `~/.config/mise/config.local.toml` にエイリアスを追記します。

    ```toml
    [shell_alias]
    claude-sub = 'CLAUDE_CONFIG_DIR="$HOME/.claude-sub" claude'
    ```

    新しいシェルで `claude-sub` を起動してログインします。使用中のアカウントはステータスラインの先頭に `[personal]` または `[sub]` と表示されます。

    注意

    - mise の `[env]` には `CLAUDE_CONFIG_DIR` を設定しないでください。shim 経由の起動でエイリアスの指定が上書きされます
    - エイリアスは対話シェルでのみ有効です。mise タスクでは `CLAUDE_CONFIG_DIR="$HOME/.claude-sub" mise run auto-commit` のように指定します
    - セッション履歴、プラグイン、ユーザースコープの MCP サーバーはアカウントごとに分かれます
    - スキルのスクリプトを `.claude/settings.json` の `permissions.allow` に追加するときは、`/Users/rysk/.claude/skills/` と `/Users/rysk/.claude-sub/skills/` の両方を登録します

### プロジェクト用セットアップ

各プロジェクトリポジトリ内で以下のコマンドを実行すると、コーディング規約とGitHub設定をリンクします：

```bash
mise run setup-links
```

これは以下のシンボリックリンクを作成します。

- .pre-commit-config.yaml
- .markdownlint-cli2.jsonc
- .mcp.json
- .claudeignore

リンクを解除する場合は以下を実行します。

```bash
mise run cleanup-links
```

## 開発コマンド

miseで定義されているコマンドを利用できます：

### コード整形

Pythonコードのリントとフォーマットを実行します。

```bash
# 全体を対象
mise run lint

# 特定のパスに限定
mise run lint -- src/
mise run lint -- src/main.py utils.py
```

このコマンドは以下の処理を順番に実行します。

1. `ruff format` - Pythonコードを自動フォーマット
2. `ruff check` - コードスタイルとエラーチェック
3. `mypy` - 静的型チェック（mypy）
4. `ty check` - 静的型チェック（ty）
5. `pyright` - 静的型チェック（pyright）

## カスタムシェル関数

`.config/mise/shell-functions.sh`に定義されたシェル関数が自動的に読み込まれます。

### mdlint

markdownlint-cli2のラッパーコマンド。どのサブディレクトリから実行しても、gitルートの設定ファイルが自動的に適用されます。

```bash
# サブディレクトリから実行可能
cd path/to/deep/subdirectory
mdlint README.md --fix

# カレントディレクトリ以下すべてをチェック
mdlint .
```

動作

1. gitルートを検出
2. 実行ファイルのパスをgitルートからの相対パスに変換
3. gitルートに移動して markdownlint-cli2 を実行
4. gitルートの `.markdownlint-cli2.jsonc` が自動適用される

### mermaidlint

md-mermaid-lintのラッパーコマンド。Markdown内のMermaid図表の構文をチェックします。

```bash
# カレントディレクトリ配下すべてをチェック（引数なし）
mermaidlint

# docsディレクトリ配下すべてをチェック
mermaidlint docs

# 特定ファイルをチェック
mermaidlint README.md

# 複数指定
mermaidlint docs rspress README.md
```

動作

1. 引数なしの場合、カレントディレクトリ配下の全.mdファイルを検証
2. ディレクトリを指定した場合、`**/*.md`を自動付与
3. ファイルを指定した場合、そのファイルを検証
4. 複数のパス・ファイルを同時指定可能

### build_lambda

Docker環境でLambdaビルドスクリプトを実行する際に、1Password SSH agentを有効にしたままビルドできるようにするラッパーコマンド。

```bash
# 任意のLambdaビルドスクリプトを実行
build_lambda ./lambdas/my_function/build_lambda.sh
build_lambda ./path/to/build_lambda.sh
```

前提条件

- `~/.ssh/config_docker` ファイルが必要（Linux互換のSSH設定）
- `~/.ssh/known_hosts_docker` ファイルが必要（GitHubホストキーの登録）

セットアップ手順のフェーズ2「Docker SSH設定の生成」を参照してください。

動作

1. 現在の `~/.ssh/config` をバックアップ
2. Docker用のLinux互換SSH設定 (`~/.ssh/config_docker`) に切り替え
3. ビルドスクリプトを実行
4. 完了後はエラー時も含めて自動的に元のSSH設定に復元

なぜ必要か

- macOS の `~/.ssh/config` には `UseKeychain` や `IdentityAgent` などのmacOS専用オプションが含まれることがある
- これらのオプションはLinux Dockerコンテナ内では認識されずエラーになる
- この関数により、ホストではmacOS設定を、Docker内ではLinux互換設定を使い分けられる

セキュリティ

- Docker用SSH設定では `StrictHostKeyChecking yes` を使用し、MITM攻撃から保護
- `known_hosts_docker` でGitHubのホストキーを事前登録することで、安全なホスト検証を実現

### teleport

SSH Host Alias環境でClaude Code teleportを実行するためのラッパーコマンド。リモートURLを一時的に標準形式に変換し、完了後に元に戻します。

```bash
# Claude Code teleportを実行
teleport session_xxxxx
```

背景

SSH configでカスタムホスト名（`github.com-{custom-host}`など）を使用している場合、`claude --teleport`がリポジトリを認識できません。

動作

1. 現在のorigin URLを保存
2. SSH Host Aliasを標準形式（`github.com`）に変換
3. `claude --teleport`を実行
4. 完了後はエラー時も含めて自動的に元のURLに復元

注意点

- 実際のSSH接続は引き続きSSH configの設定（SSH Host Alias）を使用
- URLの変換は一時的で、通常のgit操作には影響なし
- gitリポジトリ内でのみ実行可能

### codex_remote

別ホストで常駐している `codex app-server daemon` に、手元の Codex TUI を接続します。ホスト側のセットアップはフェーズ2「Codex のリモート実行ホスト」を参照してください。

```bash
# m6m に接続（ホスト省略時は m6m）
codex_remote

# 接続先を指定し、codex の引数を渡す
codex_remote <host> --model <model>
```

動作

1. daemon の Unix ソケットを SSH で手元の `~/.codex/remote-<host>-<PID>.sock` へ転送
2. `-C` の指定が無く、カレントディレクトリと同じパスが接続先にあれば、`-C <カレントディレクトリ>` を付ける。無ければ daemon の作業ディレクトリであるホームで始まる
3. `codex --remote unix://...` で接続
4. codex の終了時に転送を閉じ、手元のソケットを削除

注意点

- 接続先のホームディレクトリが手元と同じパスであることを前提にしています
- 転送用のソケットはシェルごとに別のパスにするため、複数のターミナルから同じホストへ同時に接続できます

## Python環境の管理

このプロジェクトでは以下のツールでPython環境を管理しています

- mise: グローバルなPython環境（Python 3.12）
- uv: プロジェクト固有の仮想環境

### 使い分け

- システム全体で使用するツール → miseでインストール
- プロジェクト固有の依存関係 → uvで仮想環境を作成

```bash
# プロジェクトで仮想環境を作成
uv venv
source .venv/bin/activate
```

## 関連ドキュメント

- [Claude Code設定](./docs/claude-code.md) - Claude Code固有の設定とカスタムコマンド
- [cmux](./docs/cmux.md) - AIコーディングエージェント向けターミナル
- [git-worktree-runner](./docs/git-worktree-runner.md) - git worktree操作ツールの導入と使い方
- [MCP設定](./docs/mcp.md) - MCPサーバーの設定
- [ccmanager](./docs/ccmanager.md) - AIアシスタントセッション管理ツール
- [Jujutsu](./docs/jujutsu.md) - Jujutsu (jj) バージョン管理システム
- [Renovate](./docs/renovate.md) - 依存関係の自動更新設定
