# Newsleopard MCP Server Documentation

[繁體中文版](zh-tw.md)

Newsleopard (電子豹) is an email marketing and SMS platform based in Taiwan. The Newsleopard MCP Server connects your Newsleopard account to Claude and other MCP clients, so you can review campaign results, prepare email campaigns, and send small batches of transactional email and SMS by asking in plain language.

**Server URL:** `https://mcp.newsleopard.com/mcp`

**On this page:** [Requirements](#requirements) · [What you can do](#what-you-can-do) · [How sending works](#how-sending-works) · [Setup](#setup) · [Usage examples](#usage-examples) · [Limits](#limits) · [Troubleshooting](#troubleshooting) · [Data and privacy](#data-and-privacy) · [Support](#support)

---

## Requirements

- A Newsleopard account you can sign in to at [app.newsleopard.com](https://app.newsleopard.com). The connector works with the data in that account.
- An MCP client that supports remote servers with OAuth sign-in, such as Claude.
- For transactional email and SMS only: SureNotify, Newsleopard's transactional messaging product, active on the account with available credits. Transactional email also needs a sending domain you have verified in Newsleopard.

---

## What you can do

| Area | Read | Create or change |
|---|---|---|
| Campaign results | Open, click, bounce, and unsubscribe figures; per-link clicks; side-by-side comparison of 2 to 5 campaigns; GA4 e-commerce data when tracking is enabled | Export per-recipient CSV files |
| Campaigns | Find campaigns; check sending status; read campaign content; run pre-send checks | Draft a campaign; edit draft content; pause a scheduled campaign before it starts sending |
| Contact lists | Subscriber counts and open rates per list | Create an empty list |
| Templates | Newsleopard's template gallery and your own templates | Save content as a template |
| Automation | – | Stop an automation workflow, or restart one that was stopped. You provide its ID, which is the part between `/automations/` and the next `/` in the workflow's address in the dashboard. Publish a draft workflow in the dashboard |
| Transactional email and SMS (SureNotify) | Delivery events; dedicated SMS numbers; webhook settings | Send to 1 to 10 recipients per request |
| Account | Email and SMS credits; verified senders; the day and hour your past emails were opened most | – |

---

## How sending works

Reading data never sends anything. Actions that deliver messages need your approval on a Newsleopard web page.

| Action | What happens |
|---|---|
| Draft a campaign | The draft is saved to your Newsleopard account. Nothing is sent. |
| Send a campaign | You review the form, choose **Create & Send**, open the confirmation page, sign in, and approve. Then you confirm once more in the form. |
| Send transactional email or SMS | Claude shows a preview and a confirmation link. After you approve on that page, Claude makes a second request to send. |
| Restart a stopped automation workflow | You approve on the confirmation page first. Once restarted, the workflow sends to contacts who meet its trigger conditions. |
| Pause a scheduled campaign or stop a workflow | Takes effect without the confirmation page. Pausing cancels the scheduled send. To send the campaign later, edit and schedule it again. |

The confirmation page is on `auth.newsleopard.com`. Sign in with the same Newsleopard account that you connected. Approve and send within 15 minutes after the preview is created. Each approval works for one send. If the content changes after you approve, you need to approve again.

---

## Setup

The server uses OAuth 2.1 (authorization code with PKCE `S256` and Dynamic Client Registration). You sign in on Newsleopard's own page, and your password is not shared with Claude. API keys are not accepted: a request with an `x-api-key` header and no OAuth token returns `401 Unauthorized`.

Steps below follow [Anthropic's custom connector guide](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp), checked on 30 December 2026. Custom connectors are available on Free, Pro, Max, Ultra, Team, and Enterprise plans. Free plans can add one.

### Claude (web and desktop): individual plans

1. In [Claude](https://claude.ai), open [**Customize** → **Connectors**](https://claude.ai/customize/connectors).
2. Click **+ Add** → **Add custom connector**.
3. Enter the server URL and click **Continue**:

   ```text
   https://mcp.newsleopard.com/mcp
   ```

4. Check that the name is `Newsleopard`, keep the detected OAuth sign-in settings, and click **Add**. Leave the client ID, client secret, and extra headers empty.
5. Find **Newsleopard** in the connector list and click **Connect**.
6. Sign in with your Newsleopard account and click **Allow**.

### Claude (web and desktop): Team and Enterprise

1. **An Owner adds the connector once.** Go to **Organization settings** → **Connectors** → **Add** → **Custom** → **Web**, enter `https://mcp.newsleopard.com/mcp`, click **Continue**, keep the detected OAuth settings, and click **Add**.
2. **Each member connects.** Go to **Customize** → **Connectors**, find **Newsleopard**, click **Connect**, sign in with a Newsleopard account, and click **Allow**.

To use the connector in a chat, click **+** → **Connectors** and turn on **Newsleopard**. A connector added on the web is also available in Claude Desktop and the Claude mobile apps.

### Claude Code

1. In your terminal, run:

   ```bash
   claude mcp add --transport http newsleopard https://mcp.newsleopard.com/mcp
   ```

2. Start `claude` and enter `/mcp`.
3. Select `newsleopard`, then **Authenticate**.
4. Sign in to Newsleopard in the browser and click **Allow**.

### ChatGPT

See [Connect Newsleopard in ChatGPT](https://www.newsleopard.com/en/chatgpt/) for current plan requirements and steps.

### Other MCP clients (for example, Cursor)

Add the server URL to the client's MCP configuration, such as `.cursor/mcp.json` or `~/.cursor/mcp.json`. Do not add an `x-api-key` header.

```json
{
  "mcpServers": {
    "newsleopard": {
      "url": "https://mcp.newsleopard.com/mcp"
    }
  }
}
```

The server accepts `https://` and loopback (`http://localhost`, `http://127.0.0.1`) callback URLs. It rejects custom schemes such as `cursor://` with `400 invalid_redirect_uri`. If your client registers a custom scheme, use this configuration instead. It needs [Node.js](https://nodejs.org/) and completes sign-in over `http://localhost`:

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

## Usage examples

The tools Claude calls can differ slightly from the ones listed here, depending on how you ask.

### 1. Review recent campaign results

**You ask:** "Show me how my recent email campaigns performed, then compare the two with the highest click rates."

**What Claude does:** Calls `get_recent_campaigns_summary` for your 10 most recent completed campaigns, then `compare_campaigns` for the two you asked about.

**You see:** Each campaign's send date, delivered count, open rate, and click rate, followed by a comparison of delivered, opened, clicked, bounced, and unsubscribed counts. If the account has no completed campaigns, Claude tells you so.

### 2. Draft an email campaign without sending it

**You ask:** "Draft a spring sale newsletter. I'll choose the list in the form. Don't send it yet."

**What Claude does:** Calls `get_verified_senders` to find sender addresses you can use, writes the email, then calls `draft_campaign`.

**You see:** A draft saved in your Newsleopard account with no list selected and, in clients that support interactive tools, a form with the email preview, subject, sender, and lists. Select a list in the form, then choose **Save as Draft** to keep it in the draft, or start the approval steps in [How sending works](#how-sending-works). To change the content, ask Claude, for example, "Change the button color to dark green." This clears the list saved in the draft, so select it again afterward. In clients that do not show the form, open the draft in the [Newsleopard dashboard](https://app.newsleopard.com).

### 3. Send a shipping notice by SMS

**You ask:** "Text 09xx-xxx-xxx: Your order A123 has shipped." (Use a real mobile number.)

**What Claude does:** Calls `send_sms` to create a preview. After you approve, it calls `send_sms` again to send.

**You see:** The recipient, message text, and a confirmation link. Nothing is sent until you sign in on that page and approve. Then tell Claude that you approved it. Sending uses SMS credits.

### 4. Check whether a transactional email arrived

**You ask:** "Was the receipt we sent to alex@example.com yesterday delivered?"

**What Claude does:** Calls `get_transactional_email_events` with the recipient and date range.

**You see:** The recorded events for that recipient, such as accepted, delivered, opened, clicked, or bounced.

---

## Limits

- **Recipients:** transactional email and SMS accept 1 to 10 recipients per request. For larger or automated sends, use a campaign or the [Newsleopard API](https://newsleopard.com/api/v1/).
- **SMS length:** up to 268 characters after variables are filled in. For Taiwan, only mobile numbers are accepted.
- **Links in SMS:** in Taiwan, the domain must be approved in advance. Contact support before you send.
- **Attachments:** not supported in transactional email. Link to the file instead.
- **Delivery events:** each query covers up to 30 days and returns up to 50 events.
- **Sensitive content:** do not use this connector to send or store passwords, one-time verification codes, payment card numbers, government ID numbers, or health information. Send verification codes from your own system through the API.
- **Contacts:** the connector cannot import, edit, or delete individual contacts. Use the [Newsleopard dashboard](https://app.newsleopard.com).

---

## Troubleshooting

### "Add custom connector" is missing

On Team and Enterprise plans, an Owner must add the connector first in **Organization settings** → **Connectors**. On the Free plan, you may have reached the limit of one custom connector.

### Sign-in fails, or requests return 401

1. Check that the URL is exactly `https://mcp.newsleopard.com/mcp`. If an older configuration still has an `/sse` address or an `x-api-key` header, replace the address and remove the header.
2. In **Customize** → **Connectors**, disconnect **Newsleopard** and click **Connect** again.
3. Finish the sign-in in the same browser window that opened, and click **Allow**.
4. If you see "Unknown client", remove the connector and add it again.

### Claude does not use Newsleopard tools

Check that **Newsleopard** is turned on under **+** → **Connectors** in that chat, then mention Newsleopard in your request.

### You approved a send, but nothing was sent

Approving on the web page does not send by itself.

- **Campaign:** go back to the campaign form and choose **2. Web Confirmation Completed — Send Now**. Telling Claude that you approved it does not send a campaign.
- **Transactional email, SMS, or automation workflow:** go back to the chat and tell Claude that you approved it.

If more than 15 minutes have passed since the preview was created, start again to get a new confirmation link.

### The result says delivery is uncertain

The connection timed out before the result was known, so the message may already have been sent. Sending again can deliver it twice and use credits twice.

1. Check the campaign or the delivery events in Newsleopard.
2. If there are no events, or you cannot match them to this request, do not send again. Missing events do not prove that nothing was sent.
3. Never resend to all recipients. Send again only to a recipient whose bounce event belongs to this message. Accepted and retry events are not final, so the message can still arrive. Sending again needs a new preview and approval.

If you cannot tell what happened, contact [support](#support).

### Transactional email or SMS is not available

SureNotify must be active on the account with available credits, and transactional email needs a verified sending domain. An active email marketing plan alone is not enough. Contact [support](#support) if you are unsure which products your account has.

### No verified senders

Add and verify a sender address or domain in the [Newsleopard dashboard](https://app.newsleopard.com), then ask again.

---

## Data and privacy

- The server reads and changes data only in the Newsleopard account you signed in with.
- Requests use HTTPS.
- To disconnect, remove or disconnect **Newsleopard** in your client's connector settings.
- See the [Privacy Policy](https://mcp.newsleopard.com/legal/privacy-policy) for what is collected, how it is used, and how long it is kept, and the [Terms of Use](https://mcp.newsleopard.com/legal/terms-of-use).

---

## Support

- **Email:** <service@newsleopard.tw>
- **Contact page and hours:** <https://www.newsleopard.com/en/contact/>
- **Help center (Traditional Chinese):** <https://newsleopard.gitbook.io/help-center>
- **Website:** <https://www.newsleopard.com/en/>

When you report a problem, include the client you use, the time it happened, and the error text. Do not send passwords or access tokens.
