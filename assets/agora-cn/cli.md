# 国内 CLI 差异映射（region == cn 时使用）

> 本文件是英文 reference 的 CN 差异对照，不是独立教程。region == cn 时，走英文 route，
> 进入对应英文 ref 前按本文件替换 CN 差异点。命令面细节见同目录英文 `README.md`。

## 中国区登录和建项目（Agora CLI v0.2.13）

先运行 `agora login --source dsh --region cn` 选择中国区。需要手动打开浏览器时，在登录命令末尾加上 `--no-browser`。

登录成功后，以下命令沿用登录时选择的区域，按需选择一条执行。

- 创建项目用 `agora project create <name>`。
- 从模板初始化应用用 `agora init <name> --template <t>`。

新建项目并启用 RTM 时，可单独用 `--rtm-data-center CN` 指定 RTM 数据中心。客户端连接区域由 SDK 的 area code 控制。
