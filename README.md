# GemBridge + Tailscale Funnel

**GemBridge** 是一个本地远程 MCP 服务器和异步任务网关：让 Gemini 网页端、Claude 网页端等云端 AI 通过 HTTPS 直接读写和运行你本机的代码仓库。

本仓库把 **GemBridge 上游源码**和一套 **Tailscale Funnel** 部署方式放在一起，让 GemBridge 拥有一个固定、稳定、无需自己申请域名的 HTTPS 入口。

> 这不是一个单一用途工具。GemBridge 的定位就是让云端 AI 客户端直接操作本地仓库；文件读写、命令执行、测试、后台任务、MCP Hub 等能力由权限模式决定。

## GemBridge 的作用

GemBridge 让云端 AI 网页端具备访问本地开发环境的能力：

- **原生远程 MCP（`/mcp`）**：Streamable HTTP，内置 OAuth 2.1（PKCE S256、动态客户端注册、2 分钟一次性配对码）和 Bearer 鉴权。
- **异步任务网关（`/v1/*`、`/jobs`）**：长任务提交、后台执行、状态查询，避免网页端 HTTP 超时。
- **本地控制台（`/ui`）**：仅限本机回环访问，用于管理工作区、权限、配对码、后台进程、文件快照和回滚。
- **本地 MCP Hub**：聚合并转发本机已有的 `stdio` MCP 服务，让网页端通过同一个 `/mcp` 入口调用。
- **文件快照与护栏**：修改前自动快照、支持 Diff/回滚；默认隔离 `.env`、`.ssh`、私钥、系统目录和本机控制端口，并对工具输出做脱敏。
- **多客户端协作**：内置记忆、协作板、建议性文件租约和多客户端交接能力。

## Tailscale Funnel 的作用

Gemini / Claude 网页端需要访问一个公网 HTTPS 地址，才能连接到你本机的 `/mcp`。Tailscale Funnel 把本机 `127.0.0.1:8787` 发布成固定地址：

```text
https://<machine>.<tailnet>.ts.net
```

它的特点：

- 固定域名，不随机变化
- 不需要公网 IP、路由器端口映射或自己的域名
- 自动 HTTPS 证书
- 没有免费临时隧道的随机域名、时限、限速和浏览器警告页问题

Tailscale 是独立产品，本仓库不包含 Tailscale 二进制，只提供安装和 Funnel 配置脚本。

## 快速开始

### 1. 安装 Tailscale

```powershell
.\scripts\install-tailscale.ps1
```

或手动：

```powershell
winget install --id Tailscale.Tailscale --exact
tailscale up
```

登录 Tailscale 后，用**管理员 PowerShell**启用 Funnel：

```powershell
.\scripts\enable-funnel.ps1
```

它会执行：

```powershell
& "C:\Program Files\Tailscale\tailscale.exe" funnel --bg 8787
```

并输出固定地址：

```text
https://<machine>.<tailnet>.ts.net
```

### 2. 启动 GemBridge

```powershell
.\scripts\start-gembridge.ps1 -Workspace "C:\path\to\your-project"
```

默认使用 **Power 模式**，与 GemBridge 上游默认行为一致。也可以指定：

```powershell
.\scripts\start-gembridge.ps1 -Workspace "C:\path\to\your-project" -Mode standard
.\scripts\start-gembridge.ps1 -Workspace "C:\path\to\your-project" -Mode readonly
```

等价的直接命令：

```powershell
uvx --from . gembridge up --home .\data --workspace "C:\path\to\your-project" --tunnel none
```

首次运行会在 `data/gateway.env` 生成 `TASK_GATEWAY_TOKEN`，并尝试从 Tailscale 读取固定域名写入 `TASK_GATEWAY_PUBLIC_URL`。

### 3. 连接 Gemini / Claude

打开本机控制台：

```text
http://127.0.0.1:8787/ui
```

生成一次性配对码（2 分钟有效）。然后在 Gemini 网页端：

1. 打开 `https://gemini.google.com`
2. 设置 → Connectors / Gemini 应用开发者模式
3. 添加自定义 MCP 应用
4. URL 填：
   ```text
   https://<machine>.<tailnet>.ts.net/mcp
   ```
5. 输入配对码，完成授权

Claude 网页端同理：

```text
Settings → Connectors → Add → Custom → Web
```

### 4. 开始使用

在对话中输入 `@` 选择自定义应用，然后直接让模型操作本地仓库，例如：

```text
先调用 workspace_spec 了解当前项目结构
```

```text
读取 src 目录的核心模块，解释它们之间的关系
```

```text
运行测试并修复失败项
```

具体能做什么取决于当前权限模式。

## 权限模式

| 模式 | 启动参数 | 能力 |
|---|---|---|
| **Power**（默认） | 不传参数 | 完整文件读写、批量检索、快照回滚、终端命令、后台进程、受保护的 `git push` |
| **Standard** | `--standard` | 工作区读写 + 白名单测试/构建命令，无自由终端 |
| **Read-only** | `--read-only` | 只读文件、搜索、大纲、只读 Git；无写入、无 shell |

本仓库的 `start-gembridge.ps1` 默认用 Power；如果你只需要只读分析，显式加 `-Mode readonly`。

## 目录结构

```text
.
├── README.md                 # 本文件：GemBridge 的作用与 Tailscale 接入
├── README.upstream.md        # GemBridge 上游英文 README
├── README_zh.md              # GemBridge 上游中文 README
├── LICENSE                   # MIT（GemBridge 上游）
├── THIRD_PARTY_NOTICES.md
├── gateway/                  # GemBridge 核心源码
├── native/                   # 可选 native 组件
├── templates/                # GemBridge 模板
├── tests/                    # GemBridge 测试
├── init.py
├── verify.py
├── pyproject.toml
├── requirements.txt
├── config/
│   └── gateway.env.example
├── docs/
│   └── TAILSCALE-FUNNEL.md
└── scripts/
    ├── install-tailscale.ps1
    ├── enable-funnel.ps1
    ├── start-gembridge.ps1
    ├── start-gembridge.cmd
    ├── stop-gembridge.ps1
    └── check-status.ps1
```

## 上游与归属

- **GemBridge**：<https://github.com/mingzi206-gh/GemBridge>  
  本仓库基于上游 `v0.9.5`（commit `d92a70d`）源码，MIT License。上游 README 保留在 [README.upstream.md](README.upstream.md)，中文说明保留在 [README_zh.md](README_zh.md)。
- **Tailscale**：<https://tailscale.com/>  
  独立产品，个人版可免费使用；本仓库只提供安装和 Funnel 配置脚本，不包含 Tailscale 二进制。
- **Gemini / Claude**：分别遵循 Google 与 Anthropic 的服务条款。本仓库只使用它们在网页端提供的自定义 MCP 连接能力。

本项目与 GemBridge、Tailscale、Google、Anthropic 均无隶属或背书关系。

## 安全说明

- `data/` 包含 `gateway.env`、OAuth 数据库、任务数据库和日志，**绝不能提交到 Git**。
- `TASK_GATEWAY_TOKEN` 只保存在本机；疑似泄露时执行：
  ```powershell
  uvx --from . gembridge rotate-token --home .\data
  ```
- Tailscale Funnel 是公网入口，但 OAuth 授权仍需要配对码；不要把配对码发给别人。
- 使用 Power 模式时，确保你信任当前工作区和接入的客户端。

## 停止

```powershell
.\scripts\stop-gembridge.ps1
```

或：

```powershell
uvx --from . gembridge stop --home .\data
```

如要关闭公网入口：

```powershell
& "C:\Program Files\Tailscale\tailscale.exe" funnel reset
```

## License

GemBridge 上游源码使用 MIT License，见 [LICENSE](LICENSE)。本仓库新增的部署文档和脚本同样使用 MIT License。Tailscale、Gemini、Claude 等第三方组件遵循各自许可证，见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
