> 🇹🇼 [繁體中文版](https://github.com/Newsleopard/claude-mcp-docs/blob/main/zh-tw.md)

# Newsleopard MCP Server Documentation

## Server Description

Newsleopard (電子豹) is Taiwan's leading email marketing and SMS automation platform, serving 15,000+ businesses with 30-40% market share in Taiwan's email marketing industry. The platform processes billions of emails annually with 99%+ deliverability.

The Newsleopard MCP Server connects your Newsleopard account to Claude, enabling you to manage email campaigns, view reports, analyze performance, and automate email marketing — all using natural language.

**Server URL:** `https://mcp.newsleopard.com/mcp`

---

## Features

### Campaign Management

- Create, draft, and send email campaigns with interactive forms
- Edit campaign content (text, sections, or full HTML)
- Pause running campaigns
- Pre-flight validation before sending

### Analytics & Reporting

- View campaign performance metrics (open rates, click rates, bounce rates)
- Get AI-powered analysis with optimization recommendations
- Compare multiple campaigns side-by-side
- Track per-link click breakdown and e-commerce revenue data
- Export detailed per-recipient CSV reports

### Contact Management

- View and manage subscriber lists/groups
- Create new contact groups
- See open rate rankings across groups

### Templates & Automation

- Browse and use official and custom email templates
- Save new templates for reuse
- Start and stop automation workflows

### Account Management

- Check sending quota and account balance
- View verified sender addresses
- Get optimal send time recommendations based on historical data

---

## Usage Examples

Once connected, you can ask Claude in natural language. Here are three end-to-end examples covering different capabilities:

### 1. Analyze recent campaign performance

**You ask:** "Show me my 10 most recent campaigns and tell me which performed best."

**What Claude does:** Calls `get_recent_campaigns_summary` to list campaigns with open/click/bounce rates, then `compare_campaigns` to highlight the top performers.

**You see:** A ranked list with key metrics, plus an interactive comparison widget that lets you drill into any campaign's per-link clicks and e-commerce revenue.

### 2. Create a Black Friday promotional email

**You ask:** "Help me draft a Black Friday newsletter for my VIP subscribers."

**What Claude does:** Calls `get_verified_senders` to confirm which sender address to use, `get_top_lists` to locate your VIP list, runs `preflight_check_campaign` to validate readiness, then opens `draft_campaign` — an interactive form where you fill in subject, sender, and body.

**You see:** An in-chat form; after you review and submit, a draft campaign is created in your Newsleopard account ready for final review before sending.

### 3. Find the optimal send time

**You ask:** "What day and time should I send my newsletter for the best engagement?"

**What Claude does:** Calls `get_best_send_time` which analyzes your subscribers' historical open behavior.

**You see:** A heatmap showing the best send windows (day-of-week × hour-of-day) based on your actual audience — typically identifies a 2-3 hour peak window specific to your list.

---

## Setup Instructions

> **Authentication:** The Newsleopard MCP Server (`https://mcp.newsleopard.com/mcp`) uses **OAuth 2.1** authorization (Authorization Code + PKCE `S256`, with Dynamic Client Registration) exclusively. `x-api-key` headers are not accepted on MCP endpoints (`401 Unauthorized`).

### Claude.ai (Web)

> **Plan availability:** Anthropic supports up to 1 custom connector on the **Free** plan, as well as **Pro, Max, Team, and Enterprise** plans (see [Anthropic's Custom Connectors documentation](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp) for current plan limits). On **Team and Enterprise** plans, an Organization Owner must register the connector before members can connect.

#### Individual Plans (Free, Pro, Max)

1. Go to [Claude.ai](https://claude.ai), sign in, and open **Customize** → **Connectors**
2. Click **+** (**Add**) → **Add custom connector**
3. Enter the name `Newsleopard` and the Remote MCP server URL:

   ```text
   https://mcp.newsleopard.com/mcp
   ```

4. Click **Continue**, keep the automatically detected OAuth settings (Dynamic Client Registration — leave custom OAuth client credentials and request headers blank), and click **Add**
5. In **Customize** → **Connectors**, locate **Newsleopard** and click **Connect**
6. Sign in with your Newsleopard credentials in the browser and click **Allow** to authorize — the connector status changes to **Connected**

#### Team & Enterprise Plans

1. **Organization Owner / Primary Owner:** Open **Organization settings** → **Connectors** → **Add** → hover **Custom** → select **Web**, enter `https://mcp.newsleopard.com/mcp`, click **Continue**, keep user OAuth sign-in with automatic OAuth client registration (no fixed request headers), and click **Add**
2. **Team members:** Go to **Customize** → **Connectors**, locate **Newsleopard**, click **Connect**, sign in with your Newsleopard account, and click **Allow** to authorize

After connecting:

- Ensure the connector is enabled in your chat via the **+** menu → **Connectors** (and toggle individual tools in **Customize** → **Connectors** as needed)
- Connectors sync automatically to Claude iOS and Android apps with no extra mobile setup

### Claude Desktop

> **Plan availability:** Same as Claude.ai — **Free** (up to 1 custom connector), **Pro, Max, Team, and Enterprise** ([Anthropic documentation](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp)).

Claude Desktop uses the same built-in OAuth 2.1 Connectors flow as Claude.ai — no local bridge or config file editing required:

- **Individual plans (Free, Pro, Max):** Open Claude Desktop → **Customize** → **Connectors** → **+** (**Add**) → **Add custom connector**, enter `https://mcp.newsleopard.com/mcp`, click **Continue** → **Add**, then click **Connect** to sign in to Newsleopard in your browser and click **Allow**.
- **Team & Enterprise plans:** Have an Organization Owner add `https://mcp.newsleopard.com/mcp` in **Organization settings** → **Connectors** (**Add** → **Custom** → **Web** → **Continue** → **Add**), then open **Customize** → **Connectors** in Claude Desktop and click **Connect** to sign in and click **Allow**.

Connectors added via the UI sync across Claude.ai, Claude Desktop, and mobile devices.

### Claude Code (CLI)

1. Run the following command in your terminal (outside an active Claude Code session):

   ```bash
   claude mcp add --transport http newsleopard https://mcp.newsleopard.com/mcp
   ```

2. Launch `claude` and run `/mcp` in the prompt
3. Select `newsleopard` (shown as needing authentication) and choose **Authenticate** from the menu
4. Complete the Newsleopard sign-in in your browser and click **Allow** — Claude Code will confirm the connection and load the tools

### Other MCP Clients (e.g., Cursor)

Configure the remote HTTP MCP server URL without any `x-api-key` header (for example in `.cursor/mcp.json` or `~/.cursor/mcp.json`):

```json
{
  "mcpServers": {
    "newsleopard": {
      "url": "https://mcp.newsleopard.com/mcp"
    }
  }
}
```

> **OAuth 2.1 callback requirement:** Newsleopard's Dynamic Client Registration (`POST /oauth/register`, PKCE `S256`) accepts `https://` and loopback (`http://localhost`, `http://127.0.0.1`) callback URLs, and rejects custom URI schemes such as `cursor://` with `400 invalid_redirect_uri`. If your client version registers a `cursor://` callback URI instead of a local loopback callback, replace the `newsleopard` entry above with the following stdio bridge config (requires [Node.js](https://nodejs.org/), with **no** `x-api-key` header) so the client launches `mcp-remote` and completes OAuth 2.1 over `http://localhost`:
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

## Legal & Support

- **Privacy Policy:** <https://mcp.newsleopard.com/legal/privacy-policy>
- **Terms of Use:** <https://mcp.newsleopard.com/legal/terms-of-use>
- **Support:** <service@newsleopard.com>
- **Website:** <https://www.newsleopard.com>
