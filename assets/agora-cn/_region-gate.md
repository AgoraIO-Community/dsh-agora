## ⚠️ Region Gate — 先确认区域，再动手

本模块同时覆盖**国内（声网 `console.shengwang.cn`）**与**海外（Agora `console.agora.io`）**两套部署；端点、鉴权与配置在两边不同。

**状态字段（每次 actionable 回复前核对）：**

```yaml
region_gate:
  region: unknown   # cn | global | unknown
```

优先沿用用户在本次任务中明确选择的区域，直到用户更改选择。对于 CLI，若用户尚未选择，依次读取项目的 `.agora/project.json` 和已有登录会话的有效区域。只有两者都无法确定时才询问。

- `region == unknown` → 以下动作 **blocked**，只问一次「面向国内（声网）还是海外（Agora）？」，等待答复后再继续：
  - 发起登录或建项目
  - 选端点 / base URL
  - 选账号体系 / 控制台
  - 决定 vendor / 默认管线 / managed·BYOK（如适用）
- `region == cn` → 走本文件英文 route，但进入每个英文 reference 前先查 [`cn.md`](cn.md)（国内差异映射表）。
- `region == global` → 走本文件英文正文；忽略 `cn.md`。

> 核对时机：每次 actionable 回复前先核对 `region`；`unknown` 时只能提问，不得继续选端点 / 选 vendor / 给配置。
