# Claude Code Starter Kit

給使用 Claude Code 開發的專案模板。包含版本控制規則、機敏資料保護 Hook、以及標準化的專案結構。

## 快速開始

### 方法 A：GitHub Template（推薦）

1. 在 GitHub 上點擊 **Use this template** → **Create a new repository**
2. Clone 到本地後開始開發

### 方法 B：手動複製

```bash
# 複製到新專案
cp -r claude-starter my-new-project
cd my-new-project
git init
git add -A
git commit -m "init: from claude-starter template"
```

## 內含什麼

```
claude-starter/
├── .claude/
│   ├── settings.json          # Hook 設定（進 git，團隊共享）
│   └── hooks/
│       └── protect-env.sh     # .env 存取攔截腳本
├── .gitignore                 # 標準排除規則
├── CLAUDE.md                  # Claude Code 專案指令模板
├── CHANGELOG.md               # 版本變更紀錄模板
└── README.md                  # 本文件（開新專案後請替換）
```

## 使用後檢核表

開新專案後，按順序完成以下設定：

### 必做

- [ ] 替換 `README.md` 為你的專案說明
- [ ] 編輯 `CLAUDE.md`：填入專案名稱、結構、慣例
- [ ] 建立 `.env` 並填入機敏資料（API keys 等）
- [ ] 確認 `jq` 已安裝（Hook 需要）：`which jq || brew install jq`

### 建議

- [ ] 設定 GitHub remote：`git remote add origin <url>`
- [ ] 首次 push：`git push -u origin master`
- [ ] 根據專案需求在 `.claude/hooks/` 增加更多 Hook

## 版本規則

格式：**X.YY**

| 欄位 | 意義 |
|------|------|
| X | 正式版版序（0 = 開發中） |
| YY | 流水序（01, 02, 03...） |

每次與 Claude 討論並修改程式碼後：

1. 遞增 YY → 更新 `CHANGELOG.md`
2. commit + push
3. 保留最近 3 個分支，清理更舊的

## Hook 機制

### .env 保護（內建）

`protect-env.sh` 會在 Claude Code 的每次工具呼叫前自動執行，攔截以下情境：

| 工具 | 攔截條件 |
|------|---------|
| Read / Edit / Write | 檔案路徑為 `.env` 或 `.env.*` |
| Bash | 指令中含 `cat .env`、`source .env` 等 |
| Grep / Glob | 搜尋路徑指向 `.env` |

### 新增自訂 Hook

1. 在 `.claude/hooks/` 建立新腳本（需 `chmod +x`）
2. 在 `.claude/settings.json` 的 `PreToolUse` 陣列中新增項目
3. 腳本從 stdin 讀取 JSON，輸出 deny/allow 決策

```json
{
  "matcher": "Bash",
  "hooks": [
    {
      "type": "command",
      "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/your-hook.sh",
      "timeout": 10
    }
  ]
}
```

## 授權

MIT — 自由使用、修改、分享。
