# Hostless 免费 Xray 节点 — VLESS + WS + TLS

和 Cloady 版的区别：Hostless 不用固定端口，它在运行时给一个 `PORT`
环境变量，应用必须监听这个端口。所以这里不用写死的 `config.json`，
`entrypoint.sh` 会在启动时用 `$PORT` 和 `$UUID` 现场生成配置。

UUID 就是节点密码，别发给别人、别提交到公开仓库。
用 Hostless 后台的环境变量传 UUID，不要写进文件里。

## 文件
- `Dockerfile` — 下载 Xray，启动入口脚本
- `entrypoint.sh` — 用 `$PORT` / `$UUID` 生成配置并启动 Xray，WS 路径 `/ws`

## 部署
1. 打开 https://hostless.cloud ，用 Google 注册，不绑卡。
2. 在 GitHub 新建仓库（例如 `hostless-xray`），把 `Dockerfile` + `entrypoint.sh`
   两个文件推上去。
3. Hostless 里新建 Project → Create New App，选这个仓库，Build 选 Docker。
4. 在 App 的 Environment Variables 里加一个变量：
   名字 `UUID`，值是你自己生成的 UUID。
   生成方法（电脑终端，一行）：`python3 -c "import uuid; print(uuid.uuid4())"`
5. 部署，等状态 Running，记下 Hostless 给你的域名，例如 `xxx.hostless.app`。
   对外是 443 + TLS，容器内不要再开 TLS。
6. 拼节点链接（把两处换成你的值）：

```
vless://你的UUID@你的域名:443?encryption=none&security=tls&sni=你的域名&fp=chrome&type=ws&host=你的域名&path=%2Fws#hostless
```

导入 SubStore / Surge，先测连通，再小流量测速。

## 限额与红线（官网免费档）
- 全账号共享 0.5 vCPU / 1GB 内存 / 512MB 存储；免费应用永不休眠、不绑卡、没有到期时间。
- 流量上限官网没写，部署页 / 账单里看到多少算多少，别当无限流量用。
- 出口是机房 IP，不是家宽；别用它登录支付、银行等敏感账号。
- 地区在部署时确认，截图里出现过欧洲节点，别默认是美国。

## 风险
Hostless 的健康检查要能连上应用端口。Xray 只在 `/ws` 上接 WS，
普通 HTTP 访问不会返回 200，如果部署后状态一直不健康，先看 Logs，
再决定要不要换方案。
