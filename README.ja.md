# test-story.nvim

テストファイルを「コード」ではなく「仕様の物語」として読むための Neovim プラグインです。

`test-story.nvim` は spec ファイルを tree-sitter で静的解析し、
`describe` / `context` / `it` の階層をフローティングウィンドウにアウトライン表示します。
セットアップやモック、アサーションをスクロールで追いかけることなく、
「このクラスは結局なにを保証しているのか」だけを一望できます。

```
       ╭────────────── Test Story ──────────────╮
       │ spec/services/user_service_spec.rb     │
       │                                        │
       │ ▾ UserService  (5)                     │
       │   ▾ #create  (4)                       │
       │     ▾ with valid attributes  (2)       │
       │       • creates a user                 │
       │       • sends a confirmation email     │
       │     ▾ with invalid attributes  (2)     │
       │       • is_expected.not_to be_valid    │
       │       ○ is not implemented yet         │
       │   ▾ #destroy  (1)                      │
       │     • removes the user                 │
       ╰────────────────────────────────────────╯
```

## 特徴

- **静的解析のみ。テストは実行しません。** どのブランチでも、テスト環境が
  整っていないマシンでも動きます。
- **RSpec と Vitest/Jest に標準対応。** Ruby (`describe`, `context`, `feature`,
  `it`, `specify`, `scenario` など) と JavaScript/TypeScript (`describe`, `it`,
  `test`, `bench` など。`.skip` / `.todo` / `.only` も認識します)。
- **スキップされたケースが目立つ。** `xit` / `it.skip` / `test.todo` は専用の
  アイコンとハイライトで表示され、「まだ守られていない約束」が埋もれません。
- **ソースへジャンプ。** 行の上で `<CR>` を押すと、対応する `describe` / `it` に
  カーソルが移動します。
- **パーサは差し替え可能。** `filetypes` と `parse(bufnr)` を持つテーブルを
  登録するだけなので、新しいフレームワーク対応は Lua 100 行程度です。

## 必要環境

- Neovim >= 0.10
- 解析したい言語の tree-sitter パーサ
  (`:TSInstall ruby typescript javascript tsx`)

## インストール

[lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "kozo002/test-story.nvim",
  cmd = { "TestStory", "TestStoryToggle" },
  keys = {
    { "<leader>ts", "<cmd>TestStoryToggle<cr>", desc = "Test story" },
  },
  opts = {},
}
```

`setup()` の呼び出しは任意です。`runtimepath` に入っていればデフォルト設定で動作します。

## 使い方

| コマンド           | 説明                                       |
| ------------------ | ------------------------------------------ |
| `:TestStory`       | 現在のバッファのストーリーを開く           |
| `:TestStoryToggle` | 開く / 開いていれば閉じる                  |
| `:TestStoryClose`  | ストーリーウィンドウを閉じる               |

ストーリーウィンドウ内のキー:

| キー           | 動作                                   |
| -------------- | -------------------------------------- |
| `<CR>`, `o`    | カーソル行に対応するソース位置へジャンプ |
| `R`            | ソースを再解析して再描画               |
| `q`, `<Esc>`   | 閉じる                                 |

## 設定

デフォルト値:

```lua
require("test-story").setup({
  window = {
    width = 0.6,          -- `columns` に対する比率。1 より大きい場合は絶対値
    height = 0.7,         -- `lines` に対する比率。1 より大きい場合は絶対値
    min_width = 40,
    max_width = 120,
    border = "rounded",
    title = " Test Story ",
    title_pos = "center",
    winblend = 0,
  },
  icons = {
    group = "▾",
    example = "•",
    pending = "○",
  },
  indent = "  ",
  show_source_path = true,
  auto_close_on_jump = true,
  keymaps = {
    close = { "q", "<Esc>" },
    jump = { "<CR>", "o" },
    refresh = { "R" },
  },
})
```

ハイライトグループは英語版 README の一覧を参照してください。いずれも
`default = true` で定義しているため、カラースキーム側の定義が優先されます。

## パーサの追加

```lua
require("test-story.parsers").register({
  name = "gotest",
  filetypes = { "go" },
  parse = function(bufnr)
    local node = require("test-story.core.node")
    -- ソース範囲付きのフラットなノード列を集めて…
    local nodes = {}
    -- …あとはコアが包含関係で入れ子にします。
    return node.build_tree(nodes)
  end,
})
```

登録したパーサは組み込みより優先されるため、`rspec` や `jest` の差し替えにも使えます。

## 既知の制限

- 動的に生成されるケース (`describe.each([...])(...)`、`it "#{name}"`、
  ループ内で `it` を呼ぶパターン) は、展開されずソースに書かれたまま表示されます。
- 文字列補間を含むタイトルは補間の記法のまま表示されます (`"returns #{expected}"`)。
- 解析対象は現在のバッファのみで、プロジェクト全体のインデックスはまだありません。

## 開発

```sh
make test          # .tests/ に plenary と nvim-treesitter を取得してテスト実行
make lint          # luacheck
make format        # stylua
```

## ライセンス

[MIT](LICENSE)
