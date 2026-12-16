# dsh-agora

Build a voice AI agent, add video calls, or set up live chat with Agora in DeepSeek Harness (DSH). This community plugin adds the `/agora` skill to guide you through setup, authentication, and sample code.

这个 DeepSeek Harness 插件支持国内声网和海外 Agora。你可以用它开发 AI 语音助手、实时音视频通话（RTC）和即时消息（RTM）应用。

The bundled Skill comes from [AgoraIO/skills](https://github.com/AgoraIO/skills). During packaging, the plugin adapts the CLI login instructions to use `--source dsh`.

## Prerequisites

- DeepSeek Harness (DSH) installed and running
- An [Agora](https://console.agora.io) account (for tokens/App ID when you build a real app)

## DSH Web quickstart · 快速开始

```sh
dsh plugin --profile web add -w dsh-agora@latest
```

Restart DSH Web and type `/agora` in a new session. Select the skill and try this prompt.

> Help me build a browser-based voice assistant with Agora. Check my project and CLI setup, then walk me through the first voice example.

重启 DSH Web，在新会话里输入 `/agora`，选中技能后试试下面的提示词。

> 帮我用声网做一个网页版 AI 语音助手。先检查项目和 Agora CLI 配置，再带我跑通第一个语音示例。

[查看技能截图和区域选择示例](https://github.com/deepseek-ai/deepseek-harness/discussions/15821) · [npm](https://www.npmjs.com/package/dsh-agora)

## What the skill covers

| Area | What you can do |
|---|---|
| **Voice AI agents** (ConvoAI) | Build voice agents / voicebots |
| **RTC** | Video & voice calls, live streaming, screen sharing |
| **RTM** | Chat, presence, signaling |
| **Cloud Recording** | Record calls and streams |
| **Server** | Generate tokens & App IDs server-side |
| **Server Gateway** | Cross-product server coordination |
| **Agora CLI** | CLI acceleration (auto-detected if installed) |

## Shengwang support

The same `agora` skill covers the Shengwang region (`console.shengwang.cn`). At release time, the plugin injects a **region gate** at the top of each product reference — the model confirms China vs global first — and ships a per-product CN difference map (`cn.md`) that the model loads only when the user targets mainland China:

| Product | CN delta |
|---|---|
| RTC | CN region (`setArea({ areaCode: "CHINA" })` / `AREA_CODE_CN`) + `sd-rtn.com` + cloud proxy |
| RTM | CN region (`setArea({ areaCodes: ["CHINA"] })` / `RtmAreaCode.CN`) + CN data center |
| Cloud Recording | `api.sd-rtn.com` + `clientRequest.region="CN"` + mainland storage |
| Server (token) | token algorithm unchanged; CN REST domain + credential menu path |
| Agora CLI | Select China at login with `agora login --source dsh --region cn`. Run `agora project create <name>` or `agora init <name> --template <t>` without a region flag. For RTM, set `--rtm-data-center CN` separately. |
| ConvoAI | English quickstart skeleton + `api.agora.io/cn` endpoint + BYOK vendors (`fengming` ASR, `deepseek`/`minimax` LLM/TTS) |

The build adds a region gate and CN maps to the bundled `agora` Skill.

## Using the skill

Describe what you want in natural language — e.g. *"set up a voice AI agent with Agora"* or *"build an RTC video call app"*. The skill routes to the official quickstarts and guides you through setup, including auth and token flows.

Login attribution requires an Agora CLI version that supports `agora login --source`. Run `agora login --help` to check the installed version.

## FAQ

**Where does the bundled Skill come from?** The release build syncs the `agora` Skill from AgoraIO/skills and adapts the login source in `scripts/sync-deps.sh`. The Shengwang differences in `assets/agora-cn/` become per-product `cn.md` maps in the package.

**Do I need the Agora CLI installed?** No. It's optional; if it's on your `PATH`, the skill uses it for faster workflows.

## License

MIT
