# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

- Lint Python code: `mise run lint` or `mise run lint -- <paths>` (paths optional, defaults to current directory)
- Lint Markdown: `mdlint .` (shell function, auto-detects git root config)
- Setup project symlinks: `mise run setup-links` (creates symlinks, then run `prek install` for git hooks)
- Remove project symlinks: `mise run cleanup-links` (removes symlinks from current repo)
- Remove specific link globally: `mise run cleanup-link <name>` (removes from all registered repos)
- Install Homebrew packages: `brew bundle` (installs packages and fonts defined in `Brewfile`)
- Install tools: `mise install` (installs all tools defined in `.config/mise/config.toml`)
- Sync tools after Renovate: `mise run sync-tools` (runs `mise install`, lists prunable versions and prunes them after a `y/N` confirmation, warns when pruned python versions require recreating `.venv` / uv tool environments, then checks Codex CLI version lag and whether the configured model is still in the catalog; `--yes` skips the prune prompt)
- Prune uv cache: `mise run gc-uv-cache` (runs `uv cache prune`, skipping quietly while a `uvx` MCP server holds the cache lock; scheduled daily via `launchd/com.rysk.gc-uv-cache.plist` since uv has no automatic GC)
- Prune Docker: `mise run gc-docker` (prunes old containers, images, and builder cache via OrbStack, skipping quietly while OrbStack is stopped; scheduled weekly via `launchd/com.rysk.gc-docker.plist`; volumes are never pruned)
- Prune Rust targets: `mise run gc-rust-targets` (deletes `target/` of projects not built for 30+ days via cargo-clean-all, `--dry-run` to preview; scheduled weekly via `launchd/com.rysk.gc-rust-targets.plist`)
- Setup WakaTime: `mise run setup-wakatime` (generates `~/.wakatime.cfg` from 1Password)
- Install fonts: `mise run setup-fonts` or `bash .config/mise/tasks/setup-fonts` (installs Bizin Gothic NF from GitHub Releases)
- Scan Brewfile: `mise run scan-brew` (shows diff between installed packages and Brewfile)
- Setup Claude token: `mise run setup-claude-token` (sets `CLAUDE_CODE_OAUTH_TOKEN` secret on current GitHub repo)
- Setup review label: `mise run setup-review-label` (creates `claude-review` label on current GitHub repo)
- Suggest branch name: `mise run suggest-branch` (analyzes work and suggests branch names)
- Setup skills symlinks: `mise run setup-skills` (clones `rysk-tanaka/skills` if missing and creates per-skill symlinks under `.claude/skills/`, then restores external skills: catalog.json `source` が `owner/repo` は `gh skill install`、`gist:<id>` は `gh api gists/<id>` で復元). dotfiles 初回 clone 直後に必須。未実行だと `/auto-commit` `/pr` `/resolve-review` 等の参照先 script や skill-creator 等の外部 skill 実体が無く失敗する
- Setup Markdown PDF CLI: `mise run setup-markdown-pdf` (clones and builds `yzane/vscode-markdown-pdf` into `~/.cache/markdown-pdf-cli/`; rerun to update. The `mdpdf` shell function runs the CLI wrapper `.config/markdown-pdf-cli/markdown-pdf-cli.cjs`, which shims the `vscode` module so the unmodified extension bundle runs headless. Zed の「Markdown → PDF」タスクからも呼ばれる)
- Upgrade Claude Code: `mise run upgrade-claude` (upgrades to latest GitHub Release, bypassing aqua registry lag)
- Update Claude Code plugins: `mise run upgrade-plugins` (runs `claude plugin marketplace update` to force `git pull` and reports version diff; works around session-start auto-sync only doing `git fetch` per anthropics/claude-code#41885)

Note: Python files are auto-linted via PostToolUse hook after Edit/Write. Manual lint is only needed for final verification.

## Architecture Overview

This is a dotfiles repository that manages macOS configuration files through symlinks. The architecture consists of:

1. Configuration Storage: All dotfiles are stored in this repository under their respective paths. Codex CLI 関連は `.codex/` 配下（`config.toml`, `skills/`）。`~/.codex/AGENTS.md` は `~/.claude/CLAUDE.md` へのシンボリックリンクで共通化。ただし `config.toml` のみ symlink ではなく初回コピー（統合版 ChatGPT アプリが `~/.codex/config.toml` に機械状態を書き込むため）。ベース設定を変更する際は repo と `~/.codex/config.toml` の両方に反映する。`codex app-server daemon` の設定 `app-server-daemon/settings.json` は、`codex --remote` で接続される側のホストだけに配置する。daemon が tmp 書き込み + rename で保存して symlink を実ファイルに置き換えるため、初回コピーで配置する。自動更新は無効化しており、brew の codex と daemon のバージョンは手動で揃える。`~/.agents/skills` は `.agents/skills/` への symlink で、Zed・Delta など Claude Code 以外のエージェントが読む個人用 skill を置く。Claude Code の `.claude/skills/` とは別管理。`~/.agents/.skill-lock.json` は skills CLI の機械状態のため追跡しない
2. Symlink Management: Manual creation of symlinks from the repository to their expected system locations. `~/.claude/{CLAUDE.md,commands,rules,scripts,skills}` is symlinked to `.claude/*` here, so global Claude Code state lives in this repo. Note: `.claude/skills/` itself contains a mix of real directories (env-dependent first-party skills), per-skill symlinks to `rysk-tanaka/skills` (publishable skills), and gitignored bodies of external skills restored from upstream via `gh skill install` — all set up by `mise run setup-skills`
3. Tool Management: mise handles installation and version management of development tools. Versions are pinned in `.config/mise/config.toml` and updated via Renovate (`renovate.json`). Exception: `node` (lts) is not tracked by Renovate. `claude-code` (aqua backend, pinned) is tracked, and `mise run upgrade-claude` bumps it manually between Renovate runs. Renovate PR release notes are automatically summarized in Japanese via `renovate-translate.yml`
4. Project Integration: The `setup-links` task allows other projects to inherit coding standards and configurations
5. Documentation: Detailed guides are in `docs/` (claude-code, mcp, renovate, etc.)
6. Terminal Integration: Zed editor terminals use tmux for session persistence. `.config/tmux/zed-attach.sh` assigns each Zed terminal tab to a unique tmux window via lock files, preserving scrollback across editor restarts

## Claude Code Rules

Located in `.claude/rules/` with `paths` frontmatter for file-pattern scoping.

- `python.md` - Python type hints, error handling, pytest, Pydantic V2 conventions (applies to `**/*.py`, `**/pyproject.toml`, `**/requirements*.txt`)
- `markdown.md` - No colons before lists, no bold, code block language specs, Mermaid placeholder rules (applies to `**/*.md`, `**/*.mdx`)
- `design-decisions.md` - Design decision recording priorities: deterministic tools > tests > CLAUDE.md > code comments (applies to `**/CLAUDE.md`, `**/AGENTS.md`, `**/docs/**`)

## Claude Code Custom Skills

Located in `.claude/skills/`. `~/.claude/skills` はこのディレクトリへの symlink (`~/.claude/{CLAUDE.md,commands,rules,scripts}` も同様)。**user スコープと project スコープが同一パスに解決される** ため、`gh skill install --scope user` でも dotfiles に書き込まれる。catalog.json への追記もセットで必要。

公開可能な skill 群 (現状 8 個: auto-commit, await-ci, pr, resolve-review, suggest-branch, drawio, drawio-aws, cloudwatch-logs) は `rysk-tanaka/skills` リポジトリで canonical 管理。`mise run setup-skills` が `~/Repositories/rysk/skills/skills/<name>` を `.claude/skills/<name>` に per-skill symlink で配置し、`.gitignore` の `.claude/skills/*` で symlink 側を ignore しつつ環境依存 skill を `!` で再 include する設計のため dotfiles からは tracked にならない。日常編集は skills repo 側で行い、公開は `gh skill publish --tag vX.Y.Z`。skills repo の SKILL.md は `${CLAUDE_SKILL_DIR}` で portable 化済み。setup-skills は初回 clone のみ実行し、更新は手動で `git -C ~/Repositories/rysk/skills pull && mise run setup-skills` する (path はデフォルト値で、`SKILLS_REPO_DIR` で上書きした場合はそのパスに読み替え。前者で skills repo の最新変更取得、後者で追加・削除・リネームされた skill の symlink を反映。skills repo は日常編集対象のため自動 pull は避ける)。dotfiles 残留 skill (claude-process, sync-brew, read-screen, setup-workflows) は実体ディレクトリのまま管理 (source 無し = 環境依存の自作 skill)。

現在定義されている skill 一覧とメタデータは `.claude/skills/catalog.json` が単一の情報源 (兼 外部 skill の復元マニフェスト)。skill を追加・更新する際は catalog.json も必ず更新する。外部 skill (`anthropics/skills` の skill-creator、`mizchi/skills` の empirical-prompt-tuning 等) は実体を vendoring せず `.gitignore` で除外し、catalog.json の `source` が `owner/repo` 形式のエントリを `mise run setup-skills` が `gh skill install <source> <name> --agent claude-code --dir .claude/skills` で復元する (実体が既に在れば skip する冪等動作。更新は手動 `gh skill update` に委ねる)。gist 由来の skill (`apple-container` 等) は `gh skill install` が gist 非対応のため `source` を `gist:<id>` 形式にし、setup-skills が `gh api gists/<id>` で全ファイルを復元する (truncated な gist や SKILL.md 欠落は skip。更新は `.claude/skills/<name>` を削除してから setup-skills を再実行する。SKILL.md 存在時は skip されるため rerun だけでは更新されない)。owner/repo 経路は既定で最新追従、特定バージョンに固定したい場合のみ catalog.json エントリに `"pin": "<tag/commit-sha>"` を足すと `--pin` で固定される (gist 経路は常に最新取得で pin 非対応)。更新は手動 `gh skill update` (frontmatter の `metadata.github-*` で追従)。新規導入時は `gh skill install ... --scope user` で dotfiles に書き込んでから catalog.json に登録すればよい。markdownlint がエラーを出す外部 skill や symlink 経由の skill (skills repo 側で独立に lint されるため重複させない) は `.claude/skills/.markdownlint-cli2.jsonc` の `ignores` に追記する (root の `.markdownlint-cli2.jsonc` は他リポジトリへの symlink 元なので汚さない)。

shell script を含む skill の権限管理は `.claude/settings.json` `permissions.allow` の絶対パスエントリが actual gate (実体)。SKILL.md `allowed-tools` は claude-code#14956 のバグで Bash permission を granular に grant せず、現状は intent 表明 + ドキュメントの役割。書き分けは以下。

- `.claude/settings.json` `permissions.allow` → colon format で絶対パス: `Bash(bash /Users/rysk/.claude/skills/<name>/<script>:*)`。2つ目のアカウント (`~/.claude-sub`、README の「Claude Code の2つ目のアカウント」) でも許可が効くよう、同じエントリを `/Users/rysk/.claude-sub/skills/` のパスでも登録する
- SKILL.md `allowed-tools` → space-delimited string で広い command 名 pattern: `Bash(bash *) BashOutput` (`${CLAUDE_SKILL_DIR}` は body のみで pre-render され frontmatter では literal 比較になるため、path 付き pattern にしても意味がない)

settings.json での `~` 展開も効かないため絶対パスが必須。`Read` permissions では `//` prefix が正しい format (例: `Read(//Users/rysk/.cache/**)`)、typo ではない。

Skills that also run as mise tasks (auto-commit, suggest-branch) use the collect.sh pattern: a shell script pre-collects git data as JSON, which is passed to the LLM in a single API call via `<git-data>` tags. The SKILL.md includes a fallback to run collect.sh when data is not provided in the prompt.

Dual-mode skills (resolve-review) support foreground (default) and background (`--bg` flag) execution. Foreground mode runs synchronously and processes results immediately. Background mode uses a two-phase pattern: the launch phase starts the shell script with `run_in_background` and returns immediately, while the result processing phase triggers automatically when a background task completion system-reminder is detected (or when the user explicitly requests results). Background mode allows multiple skills to run concurrently.

## Claude Code Commands

Located in `.claude/commands/`. Lightweight prompts that don't need a full skill directory. Invoked via `/command-name`.

- `check-bg` - バックグラウンドタスク結果確認
- `hunk-review` - Hunk ライブセッション経由の diff レビュー（`hunk skill path` で同梱 skill を読み込み）
- `permalink` - GitHub パーマリンク生成
- `uv-init` - uv で Python プロジェクト初期化

## Shell Functions

カスタムシェル関数は `.config/mise/shell-functions.sh` に集約。`mdlint`（markdownlint-cli2 ラッパー）, `mermaidlint`（Mermaid 構文チェック）, `build_lambda`（Docker 用 SSH 設定切替付き Lambda ビルド）, `teleport`（SSH Host Alias 環境向け `claude --teleport` ラッパー）, `codex_remote`（別ホストの `codex app-server daemon` へ SSH ソケット転送で接続する `codex --remote` ラッパー）, `mdpdf`（Markdown → PDF/HTML/PNG/JPEG 変換。`mise run setup-markdown-pdf` で事前ビルド必須）等。追加・編集はこのファイルで行う。

## Pull Request Guidelines

PR template is at `.github/pull_request_template.md`. Key conventions are as follows.

- Title: concise Japanese (technical terms in English are OK)
- Body: ですます調, sections: 変更の概要 / 主な変更点 / 変更の背景 / 補足
- Add `claude-review` label to request Claude Code Action review

## Project Integration

When running `mise run setup-links` in other projects, the following are symlinked:

- `.pre-commit-config.yaml` - Pre-commit hooks (prek/pre-commit 共用)
- `.markdownlint-cli2.jsonc` - Markdown lint config
- `.mcp.json` - MCP server settings (GitHub MCP requires `GH_MCP_TOKEN` env var, set via `.zshenv`)
- `.claudeignore` - Claude Code context exclusion (caches, build artifacts, etc. to reduce file tree snapshot tokens)

Symlinks are tracked in `~/.config/mise/linked-repos/` for bulk management.

## Claude Code Hooks

Located in `.claude/hooks/`, configured in `.claude/settings.json` under `hooks`.

- SessionStart (`check-plugin-updates.sh`) - Detects outdated plugin marketplaces by comparing HEAD to local upstream ref, then fires a detached `git fetch` so the next session has fresh state. Needed because session-start auto-sync is broken (anthropics/claude-code#41885) and `DISABLE_AUTOUPDATER=1` turns it off entirely. 1-session lag on first detection, zero startup latency. Skips non-git marketplaces (e.g. `claude-plugins-official` uses GCS).
- UserPromptSubmit (`suggest-effort.sh`) - Analyzes prompt complexity via keyword scoring and suggests effort level adjustments. Outputs plain text to stdout (not JSON, to avoid claude-code#17550). Must complete in < 100ms.
- PostToolUse - Auto-lints Python files after Edit/Write (inline command in settings.json)
- Stop - cmux claude-hook でセッション完了を通知（cmux 以外のターミナルでは静かにスキップ）
- Notification - cmux claude-hook で idle_prompt/auth_success/elicitation_dialog を通知（cmux 以外のターミナルでは静かにスキップ）

## Permission Boundaries

The following operations are blocked in `.claude/settings.json` deny rules.

- `git add -A`, `git add --all`, `git add .` - always stage specific files instead
- `rm -rf` - destructive removal blocked
- Reading `.env*`, `~/.aws/credentials`, `~/.gnupg/**`, `~/.ssh/**` - sensitive files blocked

## GitHub Workflows

- `claude-code-review.yml` - `claude-review` ラベル付きPRでClaude Code Reviewを実行（PR作成・更新・ラベル付与・ドラフト解除・reopenで発火）
- `claude.yml` - Issue/PRコメント・PRレビュー・Issue作成で `@claude` メンションすると汎用Claude Codeが応答
- `mise-install.yml` - `.config/mise/config.toml` 変更PRで `mise install` を実行（Renovate automergeの安全弁、Rulesetで必須チェック化）
- `renovate-translate.yml` - Renovate BotのPRリリースノートを日本語に要約してコメント投稿

Note: ワークフロー内の `actions/checkout@v6`, `actions/setup-node@v6` は正しいバージョン。v6 は 2025年にリリース済み（知識カットオフによる誤検知に注意）。

## Code Style

- Shell scripts: Bash, use shellcheck for validation
- Python: Python 3.12 with type hints, format with ruff, type-check with mypy/ty/pyright
- Commit messages: Follow conventional commits (feat, fix, docs, chore)
- Pre-commit hooks: `end-of-file-fixer` and `trailing-whitespace` run automatically on commit
