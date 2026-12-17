# dsh-agora — Agora Plugin for DeepSeek Harness

**English** | [简体中文](./README-zh-CN.md)

`dsh-agora` is a community plugin for DeepSeek Harness (DSH) that adds the `/agora` skill. Describe what you want to build, and the skill guides you through setup, authentication, and sample code for voice AI agents, video calls, live chat, and cloud recording.

## DSH Web quickstart

With [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) installed, run this command in your terminal to install the plugin for DSH Web.

```sh
dsh plugin --profile web add -w dsh-agora@latest
```

Restart DSH Web, open a new session, type `/agora`, and select the Agora skill. Try this prompt.

> Help me build a browser-based voice assistant with Agora. Check my project and CLI setup, then walk me through the first voice example.

To run the example, use the App ID from your project in the [Agora Console](https://console.agora.io) or the [Shengwang Console](https://console.shengwang.cn) for mainland China.

[Skill screenshot and region selection walkthrough (in Chinese)](https://github.com/deepseek-ai/deepseek-harness/discussions/15821) · [npm package](https://www.npmjs.com/package/dsh-agora)

## What the skill covers

| Area | What you can do |
|---|---|
| **Conversational AI** (ConvoAI) | Build voice assistants that listen and respond in real time |
| **RTC** | Video & voice calls, live streaming, screen sharing |
| **RTM** | Chat, presence, signaling |
| **Cloud Recording** | Record calls and streams |
| **Server** | Configure project credentials and generate tokens on your server |
| **Server Gateway** | Cross-product server coordination |
| **Agora CLI** | Sign in, create a project, and initialize a sample app |

## How do I choose between Agora and Shengwang?

Use **Agora** for global projects and **Shengwang** for mainland China. Tell `/agora` which region to use. If you omit the region for a CLI task, the skill checks `.agora/project.json` and then your current login session. It asks if the region is still unknown.

If you use the Agora CLI, choose the login command for your project.

| Project | Login command |
|---|---|
| Agora (global) | `agora login --source dsh --region global` |
| Shengwang (mainland China) | `agora login --source dsh --region cn` |

After login, `agora project create <name>` and `agora init <name> --template <t>` use the selected region. To choose the mainland China RTM data center when enabling RTM, set `--rtm-data-center CN` separately.

### Shengwang support

| Product | Mainland China configuration |
|---|---|
| RTC | To restrict connections to mainland China, use `AgoraRTC.setArea({ areaCode: "CHINA" })` on the web or `AREA_CODE_CN` on Android. The skill also covers `sd-rtn.com` and cloud proxy settings. |
| RTM | Use `AgoraRTM.setArea({ areaCodes: ["CHINA"] })` on the web or `RtmAreaCode.CN` on Android to restrict connections independently of the RTM data center. |
| Cloud Recording | Use `api.sd-rtn.com`, set `clientRequest.region` to `"CN"`, and choose a matching storage region. |
| Server | Use the same token algorithm with the App ID and App Certificate from your Shengwang project. |
| ConvoAI | Enable the service in the [Shengwang Console](https://console.shengwang.cn/product/ConversationAI?tab=Playground). Use `api.agora.io/cn` and supply your own LLM and text-to-speech provider credentials. |

## FAQ

### How do I build a voice AI agent in DeepSeek Harness?

Select `/agora` and ask for the Conversational AI quickstart for your stack, such as Next.js or Python. Ask the skill to check which credentials you need for speech recognition, the language model, and speech synthesis before you run the example.

### How do I add video calls to a web app?

Select `/agora` and describe your framework and the call flow. For example, try this prompt.

> Add a one-to-one video call to my web app with Agora RTC. Show me how to generate a token on the server, join a channel, and test with two browser windows.

### Do I need the Agora CLI?

The CLI is optional. The skill detects it on your `PATH`. Run `agora login --help` to check whether your version supports the `--source dsh` option used above.

### Why does installation fail with `ERR_PNPM_ADDING_TO_ROOT`?

pnpm can block an install at the workspace root. Run `dsh plugin --profile web add -w dsh-agora@latest` to target the DSH Web workspace root explicitly.

### Where does the Agora skill come from?

The community plugin bundles the official `agora` skill from [AgoraIO/skills](https://github.com/AgoraIO/skills). During packaging, `scripts/sync-deps.sh` adapts the login instructions to use `--source dsh`, adds region checks, and copies the Shengwang guides from `assets/agora-cn/` into each product's `cn.md`.

## License

MIT
