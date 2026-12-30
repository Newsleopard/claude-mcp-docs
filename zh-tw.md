# 電子豹 MCP Server 使用說明

[English](README.md)

電子豹（Newsleopard）是台灣的 EDM 與簡訊行銷平台。電子豹 MCP Server 把你的電子豹帳號連接到 Claude 與其他 MCP 用戶端，讓你用對話查看活動成效、準備電子報，以及寄送少量的交易信與簡訊。

**Server URL：** `https://mcp.newsleopard.com/mcp`

**本頁內容：** [事前準備](#prepare) · [可以做什麼](#features) · [寄送前的確認](#sending) · [設定方式](#setup) · [使用範例](#examples) · [使用限制](#limits) · [常見問題](#troubleshooting) · [資料與隱私](#privacy) · [需要協助](#support)

---

<a id="prepare"></a>

## 事前準備

- 可以登入[電子豹後台](https://app.newsleopard.com)的帳號。連接後操作的就是這個帳號的資料。
- 支援遠端 Server 與 OAuth 登入的 MCP 用戶端，例如 Claude。
- 只有要寄交易信與簡訊時才需要：帳號已開通 SureNotify（電子豹的交易訊息服務）且有可用額度。交易信另外需要在電子豹完成驗證的寄件網域。

---

<a id="features"></a>

## 可以做什麼

| 範圍 | 查詢 | 建立或變更 |
|---|---|---|
| 活動成效 | 開信、點擊、退信、退訂數據；各連結點擊數；2 到 5 個活動並排比較；已啟用追蹤時的 GA4 電商數據 | 匯出每位收件人的 CSV 明細 |
| 電子報活動 | 搜尋活動、查寄送狀態、讀取活動內容、寄送前檢查 | 建立草稿、修改草稿內容、暫停已排程但還沒開始寄的活動 |
| 名單群組 | 各群組的訂閱人數與開信率 | 建立空的名單群組 |
| 範本 | 電子豹範本庫與你自己的範本 | 把內容另存為範本 |
| 自動化 | – | 停止自動化腳本，或重新啟動已停止的腳本。需提供腳本編號，也就是後台網址中 `/automations/` 與下一個 `/` 之間的那一段。草稿請到電子豹後台發布 |
| 交易信與簡訊（SureNotify） | 投遞事件、簡訊專屬門號、Webhook 設定 | 每次寄給 1 到 10 位收件人 |
| 帳戶 | Email 與簡訊額度、已驗證的寄件人、過去開信最多的星期與時段 | – |

---

<a id="sending"></a>

## 寄送前的確認

查詢資料不會寄出任何東西。會寄出訊息的動作，都要先由你在電子豹的網頁上核准。

| 動作 | 流程 |
|---|---|
| 建立活動草稿 | 草稿存進你的電子豹帳號，不會寄出。 |
| 寄送活動 | 在表單確認內容後按「建立並寄送」，開啟確認頁登入並核准，再回表單按一次送出。 |
| 寄送交易信或簡訊 | Claude 先顯示預覽與確認連結。你在確認頁核准後，Claude 再送出第二次請求才會寄出。 |
| 重新啟動已停止的自動化腳本 | 先在確認頁核准。啟動後，系統會寄給符合觸發條件的聯絡人。 |
| 暫停已排程的活動或停止腳本 | 直接生效，不經過確認頁。暫停會取消已排定的寄送，要再寄必須重新編輯並排程。 |

確認頁的網域是 `auth.newsleopard.com`，請用連接時的同一個電子豹帳號登入。請在建立寄送預覽後 15 分鐘內完成核准與送出，每次核准只能用一次。核准後如果內容有變動，需要重新核准。

---

<a id="setup"></a>

## 設定方式

Server 使用 OAuth 2.1（授權碼流程、PKCE `S256`、動態用戶端註冊）。你是在電子豹自己的頁面登入，密碼不會交給 Claude。Server 不接受 API Key：只帶 `x-api-key` Header 而沒有 OAuth 權杖的請求會收到 `401 Unauthorized`。

以下步驟依 [Anthropic 的自訂 connector 說明](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp)撰寫，核對日期為 2026 年 12 月 30 日。Free、Pro、Max、Ultra、Team、Enterprise 方案都可以使用自訂 connector，Free 方案上限為 1 個。

### Claude 網頁版與桌面版：個人方案

1. 在 [Claude](https://claude.ai) 開啟 [**Customize** → **Connectors**](https://claude.ai/customize/connectors)。
2. 點 **+ Add** → **Add custom connector**。
3. 輸入 Server URL，點 **Continue**：

   ```text
   https://mcp.newsleopard.com/mcp
   ```

4. 確認名稱是 `Newsleopard`，保留自動偵測的 OAuth 登入設定，點 **Add**。Client ID、Client Secret 與額外的 Header 都留空。
5. 在 connector 清單找到 **Newsleopard**，點 **Connect**。
6. 用電子豹帳號登入，點**允許**。

### Claude 網頁版與桌面版：Team 與 Enterprise

1. **Owner 新增一次**：到 **Organization settings** → **Connectors** → **Add** → **Custom** → **Web**，輸入 `https://mcp.newsleopard.com/mcp`，點 **Continue**，保留自動偵測的 OAuth 設定，點 **Add**。
2. **每位成員各自連接**：到 **Customize** → **Connectors** 找到 **Newsleopard**，點 **Connect**，用電子豹帳號登入後點**允許**。

要在對話中使用，請點 **+** → **Connectors**，打開 **Newsleopard**。在網頁版新增的 connector，在 Claude Desktop 與 Claude 手機 App 也能使用。

### Claude Code

1. 在終端機執行：

   ```bash
   claude mcp add --transport http newsleopard https://mcp.newsleopard.com/mcp
   ```

2. 啟動 `claude`，輸入 `/mcp`。
3. 選 `newsleopard`，再選 **Authenticate**。
4. 在瀏覽器登入電子豹，點**允許**。

### ChatGPT

方案需求與步驟請看[在 ChatGPT 使用電子豹](https://www.newsleopard.com/zh/chatgpt/)。

### 其他 MCP 用戶端（例如 Cursor）

把 Server URL 加到用戶端的 MCP 設定檔，例如 `.cursor/mcp.json` 或 `~/.cursor/mcp.json`。不要加 `x-api-key` Header。

```json
{
  "mcpServers": {
    "newsleopard": {
      "url": "https://mcp.newsleopard.com/mcp"
    }
  }
}
```

Server 接受 `https://` 與本機（`http://localhost`、`http://127.0.0.1`）的回呼網址，不接受 `cursor://` 這類自訂 scheme，會回傳 `400 invalid_redirect_uri`。如果你的用戶端註冊的是自訂 scheme，請改用下面的設定。它需要 [Node.js](https://nodejs.org/)，並透過 `http://localhost` 完成登入：

```json
{
  "mcpServers": {
    "newsleopard": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "https://mcp.newsleopard.com/mcp"]
    }
  }
}
```

---

<a id="examples"></a>

## 使用範例

實際呼叫的工具會依你的問法略有不同。

### 1. 查看近期活動成效

**你可以說：**「列出我最近的電子報成效，再比較點擊率最高的兩封。」

**Claude 會做的事：** 呼叫 `get_recent_campaigns_summary` 取得最近 10 個已完成的活動，再用 `compare_campaigns` 比較你指定的兩個。

**你會看到：** 每個活動的寄送日期、到達數、開信率與點擊率，接著是到達、開啟、點擊、退信與退訂數的比較。帳號沒有已完成的活動時，Claude 會直接告訴你。

### 2. 建立電子報草稿，先不寄出

**你可以說：**「幫我寫一封春季特賣電子報，名單我會在表單裡選，先不要寄。」

**Claude 會做的事：** 呼叫 `get_verified_senders` 確認可用的寄件人，寫好信件後呼叫 `draft_campaign`。

**你會看到：** 草稿存進你的電子豹帳號，還沒有選名單。在支援互動介面的用戶端，還會出現含信件預覽、主旨、寄件人與名單的表單。請在表單選好名單，再按「儲存草稿」把名單存進草稿，或依[寄送前的確認](#sending)進行寄送。要改內容就直接告訴 Claude，例如「把按鈕改成深綠色」。這會清除草稿裡已存的名單，改完要重新選。用戶端沒有顯示表單時，請到[電子豹後台](https://app.newsleopard.com)開啟草稿並選名單。

### 3. 用簡訊寄出貨通知

**你可以說：**「傳簡訊給 09xx-xxx-xxx：您的訂單 A123 已出貨。」（請換成真實的手機號碼）

**Claude 會做的事：** 呼叫 `send_sms` 建立預覽。你核准後，再呼叫一次 `send_sms` 寄出。

**你會看到：** 收件人、簡訊內容與確認連結。你在確認頁登入並核准之前，不會寄出任何東西。核准後請回來告訴 Claude 已經核准。寄送會使用簡訊額度。

### 4. 查交易信有沒有送達

**你可以說：**「昨天寄給 alex@example.com 的收據有送到嗎？」

**Claude 會做的事：** 用收件人與日期範圍呼叫 `get_transactional_email_events`。

**你會看到：** 這位收件人的事件紀錄，例如已接受、已投遞、已開信、已點擊或退信。

---

<a id="limits"></a>

## 使用限制

- **收件人數：** 交易信與簡訊每次 1 到 10 位。大量或自動化寄送請用電子報活動，或使用[電子豹 API](https://newsleopard.com/api/v1/)。
- **簡訊長度：** 代入變數後最多 268 字。台灣門號只接受手機號碼。
- **簡訊中的連結：** 台灣簡訊內的網址，網域必須事先通過審核。寄送前請先聯絡客服。
- **附件：** 交易信不支援附件，請改放連結。
- **投遞事件：** 每次查詢最多涵蓋 30 天、回傳 50 筆。
- **敏感內容：** 請不要用這個 connector 寄送或儲存密碼、一次性驗證碼、信用卡號、身分證字號或健康資料。驗證碼請由你自己的系統透過 API 寄送。
- **聯絡人：** 無法匯入、修改或刪除個別聯絡人，請到[電子豹後台](https://app.newsleopard.com)操作。

---

<a id="troubleshooting"></a>

## 常見問題

### 看不到「Add custom connector」

Team 與 Enterprise 方案要先由 Owner 到 **Organization settings** → **Connectors** 新增。Free 方案則可能已達 1 個自訂 connector 的上限。

### 無法登入，或出現 401

1. 確認網址是 `https://mcp.newsleopard.com/mcp`。舊設定檔如果還有 `/sse` 網址或 `x-api-key` Header，請更換網址並移除 Header。
2. 到 **Customize** → **Connectors** 中斷 **Newsleopard**，再點一次 **Connect**。
3. 在跳出的同一個瀏覽器視窗完成登入，並點**允許**。
4. 如果出現「Unknown client」，請移除這個 connector 後重新新增。

### Claude 沒有使用電子豹的工具

確認該對話的 **+** → **Connectors** 已打開 **Newsleopard**，並在訊息中提到「電子豹」。

### 已經核准，但沒有寄出

在網頁上核准並不會直接寄出。

- **活動：** 回到活動表單，按「2. 已完成網頁確認，立即送出」。只告訴 Claude 已經核准，活動不會寄出。
- **交易信、簡訊或自動化腳本：** 回到對話，告訴 Claude 已經核准。

如果建立預覽後已經超過 15 分鐘，請重新開始，取得新的確認連結。

### 結果顯示投遞結果未明

連線在得知結果前就逾時了，訊息可能已經寄出。重寄可能讓同一個人收到兩次，也會重複扣額度。

1. 先到電子豹查看活動或投遞事件。
2. 查不到事件，或事件無法對應到這次寄送時，請不要重寄。沒有事件不代表沒有寄出。
3. 不要對全部收件人重寄。只有某位收件人的退信或退件（bounce）事件屬於這次寄送時，才針對那一位重新建立預覽並核准。已接受（accept）或重試中（retry）不是最終結果，訊息仍可能送達。

無法判斷時，請[聯絡客服](#support)。

### 無法使用交易信或簡訊

帳號需要開通 SureNotify 且有可用額度，交易信還需要已驗證的寄件網域。只有 EDM 方案並不夠。不確定帳號開通了哪些產品，請[聯絡客服](#support)。

### 沒有已驗證的寄件人

請到[電子豹後台](https://app.newsleopard.com)新增並驗證寄件地址或網域，再試一次。

---

<a id="privacy"></a>

## 資料與隱私

- Server 只會讀取與變更你登入的那個電子豹帳號的資料。
- 請求使用 HTTPS 傳輸。
- 要停止連接，請在用戶端的 connector 設定中斷或移除 **Newsleopard**。
- 蒐集哪些資料、如何使用、保存多久，請看[隱私權政策](https://mcp.newsleopard.com/legal/privacy-policy)；另請參閱[使用條款](https://mcp.newsleopard.com/legal/terms-of-use)。

---

<a id="support"></a>

## 需要協助

- **客服信箱：** <service@newsleopard.tw>
- **聯絡頁與服務時間：** <https://www.newsleopard.com/zh/contact/>
- **說明中心：** <https://newsleopard.gitbook.io/help-center>
- **官網：** <https://www.newsleopard.com/zh/>

回報問題時，請附上使用的用戶端、發生時間與錯誤文字。請不要傳送密碼或存取權杖。
