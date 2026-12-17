# dsh-agora — DeepSeek Harness 声网插件

[English](./README.md) | **简体中文**

`dsh-agora` 是由 AgoraIO-Community 维护的 DeepSeek Harness（DSH）社区插件。它可以帮你搭建 AI 语音助手，或为应用接入实时音视频通话、即时消息和云端录制。输入 `/agora` 并描述需求，声网技能就会引导你配置项目、完成鉴权并运行示例。

## 在 DSH Web 中快速开始

安装 [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) 后，在终端运行以下命令，将插件安装到 DSH Web 工作区。

```sh
dsh plugin --profile web add -w dsh-agora@latest
```

重启 DSH Web，打开新会话，输入 `/agora` 并选中 Agora 技能。试试下面的提示词。

> 帮我用国内声网做一个网页版 AI 语音助手。先检查项目和 Agora CLI 配置，再带我跑通第一个语音示例。

运行示例时，请使用对应项目的 App ID。国内项目可在[声网控制台](https://console.shengwang.cn)查看，海外项目可在 [Agora 控制台](https://console.agora.io)查看。

[查看技能截图和区域选择示例](https://github.com/deepseek-ai/deepseek-harness/discussions/15821) · [npm 安装包](https://www.npmjs.com/package/dsh-agora)

## 声网技能支持哪些功能？

| 功能 | 可以让 `/agora` 帮你做什么 |
|---|---|
| **对话式 AI**（ConvoAI） | 搭建能听懂语音并实时回答的 AI 语音助手 |
| **实时音视频**（RTC） | 接入音视频通话、直播和屏幕共享 |
| **云信令**（RTM） | 实现即时消息、在线状态和信令交互 |
| **云端录制** | 录制通话和直播 |
| **服务端鉴权** | 配置项目凭据，在服务端生成 Token |
| **服务端网关**（Server Gateway） | 在服务端协调多个声网产品 |
| **Agora CLI** | 检测已安装的 CLI，协助登录、创建项目和初始化示例 |

## 国内声网和海外 Agora 怎么选？

按项目 App ID 所属的控制台选择区域。你可以直接在提示词里写明“国内声网”或“海外 Agora”。如果你没有指定，技能在操作 CLI 前会依次检查 `.agora/project.json` 和当前登录会话，仍无法确定时再询问你。

如果使用 Agora CLI，按项目所在区域选择一条登录命令。

| 项目 | 登录命令 |
|---|---|
| 国内声网 | `agora login --source dsh --region cn` |
| 海外 Agora | `agora login --source dsh --region global` |

登录后，`agora project create <name>` 和 `agora init <name> --template <t>` 会沿用登录区域。新建项目并开通 RTM 时，如需选择中国大陆数据中心，单独指定 `--rtm-data-center CN`。

### 国内项目配置

| 产品 | 配置说明 |
|---|---|
| 对话式 AI | 在[声网控制台](https://console.shengwang.cn/product/ConversationAI?tab=Playground)开通服务。REST 接口使用 `api.agora.io/cn`，大模型和语音合成需要自备服务商凭据。 |
| 实时音视频 | 如需将连接限制在中国大陆，Web 端使用 `AgoraRTC.setArea({ areaCode: "CHINA" })`，Android 端使用 `AREA_CODE_CN`。技能也提供 `sd-rtn.com` 域名和云代理的配置说明。 |
| 云信令 | 如需限制连接区域，Web 端使用 `AgoraRTM.setArea({ areaCodes: ["CHINA"] })`，Android 端使用 `RtmAreaCode.CN`。客户端连接区域与 RTM 数据中心分别设置。 |
| 云端录制 | 使用 `api.sd-rtn.com`，将 `clientRequest.region` 设为 `"CN"`，并选择匹配的云存储区域。 |
| 服务端鉴权 | 国内外项目使用相同的 Token 生成算法。国内项目使用声网控制台中对应的 App ID 和 App Certificate。 |

## 常见问题

### 如何用 DeepSeek Harness 和声网开发 AI 语音助手？

选中 `/agora`，说明项目使用国内声网还是海外 Agora。如果前后端都用 Next.js，可以从 [Next.js 示例](https://github.com/AgoraIO-Conversational-AI/agent-quickstart-nextjs)开始。如果后端用 FastAPI，可以选择 [Python 示例](https://github.com/AgoraIO-Conversational-AI/agent-quickstart-python)。

> 帮我在本地跑通 Next.js 语音助手示例。先检查需要哪些凭据，再带我用麦克风提问，确认助手能听懂问题并用语音回答。

### 如何用 DeepSeek 和声网实现实时语音对话？

国内项目先在[声网控制台](https://console.shengwang.cn/product/ConversationAI?tab=Playground)开通对话式 AI。将 DeepSeek 的 API Key 和 Base URL 以及 MiniMax 的语音合成密钥配置在服务端，再让 `/agora` 修改示例中的接口地址和服务商配置。

> 帮我把语音助手切换到声网国内接口。用声网托管的 `fengming` 识别语音，让 DeepSeek 生成回复，再用 MiniMax 把回复读出来。

### 如何用 DeepSeek Harness 在网页里接入声网视频通话？

选中 `/agora`，说明项目使用的前端框架和通话场景。一对一视频通话时，双方使用不同的用户 ID 加入同一个声网 RTC 频道。

> 帮我在 Next.js 应用里用声网 RTC 实现一对一视频通话。在服务端为两个用户分别生成 Token，再带我用两台设备验证双方都能看到和听到对方。

### 必须安装 Agora CLI 吗？

Agora CLI 是可选的。技能会在 `PATH` 中检测已安装的 CLI。运行 `agora login --help` 可以检查当前版本是否支持上面登录命令中的 `--source dsh` 参数。

### 安装时报 `ERR_PNPM_ADDING_TO_ROOT` 怎么办？

运行 `dsh plugin --profile web add -w dsh-agora@latest`。其中 `-w` 告诉 pnpm 将插件安装到 DSH Web 工作区根目录。

### 插件里的声网技能来自哪里？

社区插件打包时会从 [AgoraIO/skills](https://github.com/AgoraIO/skills) 同步官方 `agora` 技能。`scripts/sync-deps.sh` 会将登录指引调整为使用 `--source dsh`，加入区域判断，并将 `assets/agora-cn/` 下的国内配置说明复制到各产品的 `cn.md` 文件中。

## 许可证

MIT
