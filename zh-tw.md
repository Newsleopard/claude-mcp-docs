> [English](.)

# 電子豹 × Claude AI — 連接設定指南

將你的電子豹帳號連接到 Claude AI，就能用自然語言管理 EDM 活動、查看報表、分析成效。不需要寫程式，直接用中文對話就能操作。

---

## 什麼是 MCP 整合？

MCP（Model Context Protocol）是 Anthropic 推出的開放協定，讓 Claude AI 能夠直接存取外部服務。

連接電子豹之後，你可以在 Claude 的對話中直接：

- 查看最近 EDM 活動的開信率、點擊率
- 建立新的電子報活動
- 分析活動成效並取得 AI 優化建議
- 比較多次活動表現
- 管理名單群組、查詢帳戶額度

所有操作都透過你的電子豹帳號授權，Claude 不會儲存你的對話內容。

---

## 事前準備

- **Claude 帳號**：**Free** 方案可新增 1 個自訂 connector；**Pro、Max、Team、Enterprise** 方案皆支援（Team／Enterprise 需先由組織 Owner 新增，方案配額以 [Anthropic 官方說明](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp) 為準）
- **電子豹帳號**：請準備可登入電子豹後台的帳號

---

## 設定方式

> **授權方式說明：** 電子豹 MCP Server（`https://mcp.newsleopard.com/mcp`）採用 **OAuth 2.1** 瀏覽器授權機制（PKCE `S256` 與動態用戶端註冊 Dynamic Client Registration），**不接受 `x-api-key` Header**（帶入會回傳 `401 Unauthorized`）。

### Claude.ai（網頁版）— 推薦

這是最簡單的連接方式，完全不需要安裝任何軟體。

#### 個人方案（Free、Pro、Max）

1. 前往 [Claude.ai](https://claude.ai) 並登入，開啟 **Customize** → **Connectors**
2. 點擊 **+**（**Add**） → **Add custom connector**
3. 名稱填入 `電子豹`（或 `Newsleopard`），並在遠端 MCP Server URL 欄位輸入：

   ```text
   https://mcp.newsleopard.com/mcp
   ```

4. 點擊 **Continue**，保留自動偵測的 OAuth 設定（電子豹支援自動動態註冊，無須填寫自訂 OAuth Client ID／Secret 或額外 Request Headers），再點擊 **Add**
5. 回到 **Customize** → **Connectors**，找到剛新增的電子豹連接器並點擊 **Connect**
6. 跳轉至電子豹登入頁後，輸入你的電子豹帳號密碼並點擊**允許**授權，連接器狀態即會顯示為 **Connected**

#### 團隊與企業方案（Team、Enterprise）

1. **組織管理員（Owner／Primary Owner）**：前往 **Organization settings** → **Connectors** → **Add** → 指向 **Custom** 並選擇 **Web**，貼上 `https://mcp.newsleopard.com/mcp` 後按 **Continue**，維持每位使用者各自 OAuth 登入與自動註冊設定（請勿填入固定 Request Headers），最後點擊 **Add**
2. **團隊成員**：開啟 **Customize** → **Connectors**，找到組織已新增的電子豹連接器，點擊 **Connect**，登入電子豹帳號並點擊**允許**即可完成授權

連接完成後：

- 在對話輸入框點擊 **+**（或輸入 `/`）→ **Connectors** 即可確認工具已啟用，也可在 **Customize** → **Connectors** 開關個別工具
- 連接器會自動同步到 Claude iOS 和 Android App，手機端不需要額外設定

### Claude Desktop（桌面版）

桌面版同樣透過內建的 OAuth 2.1 Connectors 連接，無須安裝本機轉接工具或手動編輯設定檔：

- **個人方案（Free、Pro、Max）**：開啟 Claude Desktop → **Customize** → **Connectors** → **+**（**Add**） → **Add custom connector**，輸入 `https://mcp.newsleopard.com/mcp`，依序點擊 **Continue** → **Add**，再於連接器旁點擊 **Connect**，透過瀏覽器登入電子豹並點擊**允許**。
- **團隊與企業方案（Team、Enterprise）**：先由組織 Owner 於 **Organization settings** → **Connectors**（**Add** → **Custom** → **Web** → **Continue** → **Add**）完成新增；成員再於 Claude Desktop 開啟 **Customize** → **Connectors** 點擊 **Connect**，登入電子豹並點擊**允許**。

透過 Connectors UI 新增的連接器會自動同步到 Claude.ai 和手機 App。

### Claude Code（CLI）

1. 在終端機（Claude Code 互動視窗外）執行以下指令新增遠端 HTTP MCP Server：

   ```bash
   claude mcp add --transport http newsleopard https://mcp.newsleopard.com/mcp
   ```

2. 啟動 `claude` 進入互動介面，輸入 `/mcp`
3. 在選單中選取 `newsleopard`（未授權時會標示需要登入），並選擇 **Authenticate**
4. 系統會開啟瀏覽器前往電子豹登入頁，登入並點擊**允許**後回到終端機，即可完成連線並載入工具

### 其他 MCP Client（例如 Cursor）

於 `.cursor/mcp.json`（或全域 `~/.cursor/mcp.json`）設定遠端 MCP Server URL，請勿加入 `x-api-key` Header：

```json
{
  "mcpServers": {
    "newsleopard": {
      "url": "https://mcp.newsleopard.com/mcp"
    }
  }
}
```

> **OAuth 2.1 回呼網址說明：** 電子豹的動態用戶端註冊（`POST /oauth/register`，PKCE `S256`）僅接受 `https://` 與本機 loopback（`http://localhost`、`http://127.0.0.1`）回呼網址；若用戶端版本送出自訂 URI scheme（例如 `cursor://...`），伺服器會回傳 `400 invalid_redirect_uri`。遇到此情況時，請將上方設定檔中的 `newsleopard` 項目改為以下 stdio 轉接設定（需安裝 [Node.js](https://nodejs.org/)，且**不要**加 `x-api-key` Header），由用戶端啟動 `mcp-remote` 並透過 `http://localhost` 完成 OAuth 2.1 授權：
>
> ```json
> {
>   "mcpServers": {
>     "newsleopard": {
>       "command": "npx",
>       "args": ["-y", "mcp-remote", "https://mcp.newsleopard.com/mcp"]
>     }
>   }
> }
> ```

---

## 你可以做什麼？

連接完成後，直接在 Claude 對話中用中文下指令即可。以下是幾個常見的使用範例：

### 查看活動表現

```text
顯示我最近的 EDM 活動表現
```

Claude 會列出最近 10 次活動的名稱、寄送日期、收件人數、開信率、點擊率、退信率、退訂數，幫你快速掌握整體表現。

### 建立新活動

```text
幫我建立一封新的電子報，寄給 VIP 客戶，主題是春季特賣
```

Claude 會先確認可用的寄件人地址和名單群組，然後開啟互動式表單讓你填寫活動細節（寄件人、收件群組、主旨、內容）。

### 分析活動成效

```text
分析上一次活動的成效，給我優化建議
```

Claude 會取得最新活動的詳細數據，進行深度分析（對比業界平均、評估點擊率、退信率），並給出具體的優化建議，包括主旨行改善、最佳寄送時間、內容優化、名單清理等。

### 比較多次活動

```text
比較最近 3 次活動的表現
```

Claude 會產生並排比較表，顯示各項指標的差異、趨勢變化，並指出哪次活動表現最好及原因。

### 查詢帳戶額度與最佳寄送時間

```text
我這個月還能寄多少封信？最佳寄送時間是什麼時候？
```

Claude 會查詢你的帳戶餘額和寄送額度，同時根據歷史開信數據推薦最佳寄送時段。

---

## 可用功能一覽

### 活動管理

- 建立新的 EDM 活動（含互動式表單）
- 編輯活動內容（文字修改、區塊替換、完整 HTML）
- 暫停進行中的活動
- 寄送前預檢（驗證寄件人、名單、內容是否就緒）

### 報表分析

- 查看活動成效指標（開信率、點擊率、退信率）
- AI 深度分析，附帶優化建議
- 多活動並排比較
- 每個連結的點擊明細
- GA4 電商營收數據
- 匯出每位收件人的詳細 CSV 報表

### 名單管理

- 查看所有名單群組與訂閱人數
- 建立新的名單群組
- 依開信率排名的群組清單

### 範本與自動化

- 瀏覽官方範本和自訂範本
- 儲存新範本供日後使用
- 啟動或停止自動化流程

### 帳戶管理

- 查詢寄送額度與帳戶餘額
- 查看已驗證的寄件人地址
- 取得基於歷史數據的最佳寄送時間建議

---

## 常見問題

### 沒有看到新增 Custom Connector 的按鈕

- **Team／Enterprise 方案**：一般成員無法自行新增自訂連接器，請先由組織 **Owner** 或 **Primary Owner** 至 **Organization settings** → **Connectors** 新增 `https://mcp.newsleopard.com/mcp`，成員再到 **Customize** → **Connectors** 點擊 **Connect**。
- **Free 方案**：Anthropic 目前允許 Free 方案新增 1 個自訂 connector；若已達上限，請先移除既有的自訂 connector 或升級方案（詳見 [Anthropic 官方說明](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp)）。

### 連接時出現 401 錯誤

- **請確認已完成 OAuth 2.1 授權**：請確認已在瀏覽器登入電子豹帳號並點擊「允許」授權；若授權已過期，請在 **Customize** → **Connectors** 中斷連接後重新點擊 **Connect** 授權。
- **請勿傳送 `x-api-key` Header**：`https://mcp.newsleopard.com/mcp` 僅接受 OAuth 2.1 授權憑證，不接受後台產生的 `x-api-key`。若舊版設定檔中仍帶有 `x-api-key` Header（或指向舊的 `/sse` 路徑），請移除並改用上方 `https://mcp.newsleopard.com/mcp` 的 OAuth 2.1 連線方式。

### Claude Desktop 看不到電子豹工具

1. 開啟 **Customize** → **Connectors**，確認電子豹連接器狀態顯示為 **Connected**（Team／Enterprise 成員若未看到連接器，請先請組織 Owner 至 **Organization settings** → **Connectors** 新增）
2. 在對話輸入框點擊 **+**（或輸入 `/`）→ **Connectors**，確認電子豹工具已啟用
3. 若狀態異常或授權失效，在 **Customize** → **Connectors** 中斷連接後重新按 **Connect** 完成電子豹 OAuth 2.1 授權，再完全關閉並重新開啟 Claude Desktop

### 回應速度比較慢

MCP 伺服器透過網路連接電子豹 API。第一次請求可能需要 2-3 秒（伺服器暖機），後續請求會比較快。

---

## 隱私權與資料安全

- 僅傳送操作所需的最少資料（如活動 ID、名單 ID）
- **不儲存任何對話內容**
- 全程使用 HTTPS 加密傳輸（TLS 1.2+）
- **MCP Server 隱私權政策：** <https://mcp.newsleopard.com/legal/privacy-policy>
- **MCP Server 使用條款：** <https://mcp.newsleopard.com/legal/terms-of-use>
- 電子豹公司隱私權政策：<https://www.newsleopard.com/legal/privacy-policy/>

---

## 需要協助？

- **客服信箱：** <service@newsleopard.com>
- **電子豹官網：** <https://www.newsleopard.com>
- **API 文件：** <https://newsleopard.com/api/v1/>
