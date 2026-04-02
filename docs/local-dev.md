# 本地开发与 Cloudflare/Resend 调试

这个项目现在带了一套 Windows 本地调试脚本，分成两种模式：

- `local` 模式：Worker 代码在本机执行，D1/R2 走本地模拟，适合日常开发。
- `remote` 模式：使用 `wrangler dev --remote`，代码跑在 Cloudflare 预览环境，绑定连接真实远端资源，适合调真实 Cloudflare 行为。

## 1. 初始化本地配置

首次使用先生成 `.dev.vars`：

```bat
scripts\configure-local-dev.cmd
```

如果你只想快速写入默认值：

```bat
scripts\configure-local-dev.cmd --defaults
```

默认会写入这些本地调试值：

- `MAIL_DOMAIN=freemail.local.test`
- `ADMIN_NAME=admin`
- `ADMIN_PASSWORD=freemail-admin-2026`
- `GUEST_PASSWORD=freemail-guest-2026`
- `SESSION_EXPIRE_DAYS=7`
- `RESEND_API_KEY=` 空

## 2. 一键启动和停止

启动本地模式：

```bat
scripts\start-local-dev.cmd
```

启动远程模式：

```bat
scripts\start-remote-dev.cmd
```

停止本地或远程调试窗口：

```bat
scripts\stop-local-dev.cmd
```

默认端口是 `8788`，也可以传自定义端口：

```bat
scripts\start-local-dev.cmd 8790
scripts\stop-local-dev.cmd 8790
```

## 3. 真实 Resend 调试

如果你要在本地页面里测试真实发信：

1. 在 Resend 后台先验证你自己的发信域名或子域名。
2. 把 `.dev.vars` 里的 `MAIL_DOMAIN` 改成这个已验证域名。
3. 把 `.dev.vars` 里的 `RESEND_API_KEY` 改成真实的 `re_...` key。
4. 重新启动本地服务。

建议用单独的发信子域名，例如 `mail.example.com`，不要直接用根域名做开发测试。

## 4. 真实 Cloudflare 调试

如果你要调真实 D1/R2/Email 绑定，有两种方式：

### 方式 A：本地代码 + 远端绑定

适合大多数调试场景。前提：

1. 你已经 `wrangler login`
2. `wrangler.toml` 里的 D1/R2 绑定已经改成你自己的资源

然后直接运行：

```bat
scripts\start-remote-dev.cmd
```

### 方式 B：临时预览环境

`wrangler dev --remote` 会把代码上传到 Cloudflare 的临时预览环境执行。这个模式更接近真实运行环境，但每次改动上传会更慢。

## 5. 本地收件调试

真实 Email Routing 不会把外部邮件直接投到你的 localhost，所以本地开发时推荐用项目自带的 `/receive` 调试入口模拟收件。

发送一封测试邮件到本地环境：

```bat
scripts\test-inbound-email.cmd
```

也可以自定义端口、收件箱和验证码：

```bat
scripts\test-inbound-email.cmd 8788 demo@freemail.local.test 654321
```

这个脚本会：

1. 调 `POST /receive` 注入一封测试邮件
2. 用管理员账号登录
3. 再查对应邮箱的收件列表，确认邮件已经入库

## 6. 关于真实收件

如果你要接收真实外部邮件，最终还是要把 Worker 部署到 Cloudflare，并在 Email Routing 里把目标地址绑定到你的 Worker。

本地模式主要解决的是：

- 页面开发
- API 调试
- D1/R2 逻辑验证
- Resend 发信验证
- 通过 `/receive` 模拟入站邮件

## 7. 推荐工作流

### 日常开发

```bat
scripts\configure-local-dev.cmd
scripts\start-local-dev.cmd
scripts\test-inbound-email.cmd
```

### 调真实资源

```bat
wrangler login
scripts\start-remote-dev.cmd
```

### 结束调试

```bat
scripts\stop-local-dev.cmd
```
