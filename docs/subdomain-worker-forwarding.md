# 多级子域名邮箱 + Cloudflare Worker 转发

本文说明当前项目如何支持随机生成多级子域名邮箱，以及 Cloudflare 侧需要怎样接入，才能把收件转发到指定邮箱。

## 当前项目已经具备的能力

- Worker 已经支持 Cloudflare Email Worker `email()` 入口收信。
- 收到邮件后会自动写入 D1 `mailboxes` 和 `messages`。
- 支持两种转发方式：
  - 全局规则转发：环境变量 `FORWARD_RULES`
  - 单邮箱转发：`mailboxes.forward_to`

## 预定义子域池配置

现在项目支持用环境变量限制“允许生成的收信域名”。

基础域名：

```bash
MAIL_DOMAIN="tpaimr.xyz"
```

预定义子域池：

```bash
MAIL_SUBDOMAIN_POOL="m1,m2,alpha,beta.mail"
```

最终前端和 API 可选域名会变成：

```text
tpaimr.xyz
m1.tpaimr.xyz
m2.tpaimr.xyz
alpha.tpaimr.xyz
beta.mail.tpaimr.xyz
```

如果 `MAIL_SUBDOMAIN_POOL` 里本身就写完整域名，例如：

```bash
MAIL_SUBDOMAIN_POOL="m1.tpaimr.xyz,beta.mail.tpaimr.xyz"
```

项目也会直接使用这些完整域名。

项目里和这条链路直接相关的文件：

- `src/server.js`
- `src/email/forwarder.js`
- `src/api/mailboxes.js`
- `src/api/mailboxSettings.js`
- `src/db/mailboxes.js`

## 这次新增的能力

现在 `/api/generate` 和 `/api/create` 支持两个新参数：

- `subdomainLevels`
  - 子域层级数
  - 范围 `0-4`
- `subdomainLength`
  - 每一级随机标签长度
  - 范围 `3-16`

示例：

```http
GET /api/generate?length=8&domainIndex=0&subdomainLevels=2&subdomainLength=5
```

可能生成：

```text
abc123xy@k9m2p.t7dqx.example.com
```

自定义本地部分也支持：

```json
POST /api/create
{
  "local": "login",
  "domainIndex": 0,
  "subdomainLevels": 2,
  "subdomainLength": 5
}
```

可能生成：

```text
login@k9m2p.t7dqx.example.com
```

## Cloudflare 侧必须满足的条件

代码生成多级子域名地址只是第一步，真正能不能收到邮件，取决于 Cloudflare 侧是否把这些地址路由到了当前 Worker。

你至少需要确认这几件事：

1. 基础域名已经在 Cloudflare Email Routing 中启用收信。
2. 目标域名的 MX 记录已经按 Cloudflare 要求生效。
3. Email Worker 的路由规则能够覆盖你生成出来的地址。
4. 如果你要接收的是 `a.b.example.com` 这种地址，Cloudflare 侧的匹配范围必须覆盖这些子域名。

## 推荐接法

推荐只维护一个基础域名，例如：

```text
example.com
```

业务上随机生成：

```text
user@x1.y2.example.com
user@a9k3.demo.example.com
```

然后让 Cloudflare 的 Email Routing / Email Worker 统一把这些收件地址打到当前 Worker，在 Worker 里：

1. 读取收件地址
2. 自动创建对应邮箱记录
3. 查询 `mailboxes.forward_to`
4. 调用 `message.forward(target)`

## 转发策略建议

建议优先使用单邮箱转发，不要只依赖 `FORWARD_RULES`。

原因：

- 多级子域名天然更像“动态实例邮箱”
- 每个地址单独绑定 `forward_to` 更容易管理
- 后期可以扩展为“一个随机邮箱只绑定一个目标邮箱”

## 建议的数据约束

如果你后面要把它做成正式功能，建议再补两条约束：

1. 给 `mailboxes.forward_to` 增加设置入口校验
   - 防止转发到非法邮箱
2. 给多级子域名邮箱增加过期清理
   - 可以复用现有 `expires_at`

## 建议的下一步

如果要继续做完整，我建议再补三项：

1. 给邮箱列表加一个“转发目标”筛选和展示。
2. 给生成区增加“生成后立即绑定转发邮箱”。
3. 加一个清理任务，删除长期不用的随机多级子域名邮箱。
