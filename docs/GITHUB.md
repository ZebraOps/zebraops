# 推送到 GitHub

GitLab 仍是主仓（CI、Runner、内网访问都在那边）。GitHub 是**对外镜像**：
多一个 remote，不改 `origin`，不重写历史。

## 一次性准备

1. **建 token**：GitHub → Settings → Developer settings → Personal access tokens →
   Fine-grained token，权限勾 `Administration: read/write`（建仓用）+ `Contents: read/write`（推送用）。
   作用于你打算放仓库的那个账号或组织。
2. **存 token**（不要贴进聊天、不要写进仓库）：
   ```bash
   printf '%s' '<token>' > ~/.github_token && chmod 600 ~/.github_token
   ```
3. **确认能连上**（家宽直连 github 不通，走本地 Clash）：
   ```bash
   curl -s -o /dev/null -w '%{http_code}\n' -x http://127.0.0.1:7897 https://api.github.com/
   ```

## 推送

```bash
export GITHUB_OWNER=<用户名或组织>      # 例如 zebra-ops 或 chenwenming
export GITHUB_TOKEN=$(cat ~/.github_token)
bash scripts/push-to-github.sh            # 全部 10 个仓
bash scripts/push-to-github.sh zebraalert # 只推一个
```

可调：`VISIBILITY=private|public`（默认 public）、`BRANCHES="main feat/x"`、`PROXY=...`。

## 每个仓会被设置成什么

| 仓 | GitHub 上的 About |
|---|---|
| zebra-agent | AI 原生智能运维平台：37 个 MCP 工具、RBAC、审计与写后回查 |
| zebraalert | 告警接入与响应：归一化、去重、抑制、路由、值班、事件聚合 |
| zebrajob | 薄调度内核：cron/interval、多步编排、审批与风险定档 |
| zebra-rbac | 统一权限服务：组织、角色、功能点、数据范围 |
| zebra-cicd | 发布与变更治理：流水线、K8s 工作负载、审计 |
| zebra-rag | 知识库与检索增强：文档入库、切片、混合检索 |
| zebra-gateway | 统一网关：路由、鉴权注入、限流与审计 |
| zebra-admin | 运维控制台前端：黑白灰设计体系、RBAC 驱动菜单 |
| zebra-web | 官网与系统文档（Cloudflare Workers 托管） |
| zebraops | 项目门面 + 一键演示栈：13 容器、零 API key、与开发栈完全隔离 |

## CI 在哪跑

> 仓库现在是 **private**：GitHub 的徽章图（`badge.svg`）走 camo 代理、拿不到私有仓权限，README 里放上去就是一张裂图。
> 所以徽章先撤了，等仓库转公开再加回来，一行：

```markdown
[![ci](https://github.com/ZebraOps/zebraops/actions/workflows/ci.yml/badge.svg)](https://github.com/ZebraOps/zebraops/actions/workflows/ci.yml)
```


**GitHub Actions 是唯一真正跑起来的 CI**（`.github/workflows/ci.yml`）：compose 服务清单精确断言、
端口必须绑回环、脚本语法、`demo/.synced-from` 存在性。每次 push 到 `main` 都会跑，实测 20 秒内出结果。

GitLab 侧的 `.gitlab-ci.yml` 保留着，但**当前没有可用 runner**：这个免费账号名下的 pipeline 每次都是
「0 job + failed」——不是配置写错（`ci/lint` 验证通过），是账号没有分配到共享 runner 的额度。
为了让每次 push 不再挂一串红色感叹号，这个项目的 `jobs_enabled` 已关闭：

```bash
# 恢复（等有 runner 或买了额度之后）
curl -X PUT -H "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  "https://gitlab.com/api/v4/projects/zebra-ops%2Fzebraops" \
  -d "jobs_enabled=true"
```

同理，`zebraweb` 等其他仓的 GitLab pipeline 也是 0 job 失败——看 CI 结果统一去 GitHub。

## 推送前已经清理过的

- **敏感信息**：全仓扫描无 `.env` / 私钥 / token 入库（`ZebraAdmin/.env` 是 Vite 前端配置，
  不含凭据；`ZebraDemo/demo/.env.demo.example` 是示例）。各仓 `.gitignore` 覆盖 `.env` / `node_modules` / `dist` / `__pycache__`。
- **LICENSE**：统一 **Apache-2.0**（`Copyright 2024-2026 Chen Wenming (ZebraOps)`），每个仓另带 `NOTICE`。
  选 Apache-2.0 而不是 MIT：它显式授予专利许可、要求保留 NOTICE，对外展示时更稳妥。
- **`ZebraDemo/demo/web/dist/` 是故意入库的**：预构建前端快照，让 `demo/up.sh` 不需要 npm。
  `.gitignore` 里有注释说明，别当垃圾删。

## 还没做的（按需）

- **CI**：GitHub Actions 还没配。要做的话最小集是每仓一条 `pytest` / `go test` / `tsc -b`。
- **单仓 monorepo**：现在是一仓一库。合并成 monorepo 需要重写历史（`git subtree`），
  且在 GitLab 还在用时会造成双份维护，暂不做。
