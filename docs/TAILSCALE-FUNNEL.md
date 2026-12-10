# Tailscale Funnel 配置说明

## 为什么用 Tailscale Funnel

Gemini / Claude 网页端需要访问一个公网 HTTPS 地址，才能连接到你本机的 MCP 服务。常见的免费临时隧道存在以下问题：

- 随机子域名，重启后变化
- 匿名隧道有时长限制
- 免费线路限速，SSE 长连接容易被 429
- 浏览器警告页可能影响 OAuth 跳转

Tailscale Funnel 提供固定的 `https://<machine>.<tailnet>.ts.net` 地址，适合长期运行。

## 安装 Tailscale

```powershell
winget install --id Tailscale.Tailscale --exact
```

安装完成后打开 Tailscale 登录，确认：

```powershell
Get-Service Tailscale
tailscale status
```

Windows 上 Tailscale 安装位置：

```text
C:\Program Files\Tailscale\
```

服务名：`Tailscale`，启动类型：`Automatic`。

## 启用 Funnel

必须使用**管理员 PowerShell**：

```powershell
& "C:\Program Files\Tailscale\tailscale.exe" funnel --bg 8787
```

首次启用会打开浏览器，要求确认 Funnel 权限并生成 HTTPS 证书。

检查：

```powershell
& "C:\Program Files\Tailscale\tailscale.exe" funnel status
```

输出应类似：

```text
https://<machine>.<tailnet>.ts.net (Funnel on)
|-- / proxy http://127.0.0.1:8787
```

## 让 GemBridge 使用这个地址

GemBridge 的 `data/gateway.env` 需要包含：

```text
TASK_GATEWAY_PUBLIC_URL=https://<machine>.<tailnet>.ts.net
```

`scripts/start-gembridge.ps1` 会临时把 Tailscale 目录加入 PATH，GemBridge 初始化时会自动探测 Funnel 地址。如果自动探测失败，手动编辑 `data/gateway.env` 后重启网关。

## 关闭 Funnel

```powershell
& "C:\Program Files\Tailscale\tailscale.exe" funnel reset
```

注意：关闭 Funnel 后，Gemini/Claude 的 MCP 连接会立即失效；Tailscale 服务本身仍会继续运行。
