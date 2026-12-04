# Changelog

本仓库的所有重要变更记录于此。格式参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本遵循[语义化版本](https://semver.org/lang/zh-CN/)。

## [Unreleased]

## [1.1.0] - 2026-12-04

### Added
- `demo-slow` 慢端点（容器网络内 5133）：给编排的步骤重试与指数退避做真实超时实验，不占宿主机端口
- `scripts/sync-demo.sh`：`demo/` 与 ZebraDemo 的同步脚本，支持 `--check` 只校验不写入

### Fixed
- 9 处 GitHub 仓库链接 404 —— `zebraalert` / `zebrajob` / `zebraweb` 三个仓名少了连字符
- 官网地址改为 `zops.org.cn` / `/docs`（站点已迁到 Cloudflare Workers 静态资源，不再经隧道指本机 dev server）
- 演示栈容器数口径 12 → **13**（遗漏 `demo-slow`）；README 中英两版、`docs/GITHUB.md`、`docs/glossary.md` 同步
- 能力数字与 `zebra-agent/docs/CAPABILITY-PLAN.md` 基线对齐：257 接口 / 241 动作 / 46 工具 / 129 写操作 / 122 验证规则，并标注快照日期
- README 验收章节自相矛盾（「13 段」vs「16 项断言」）→ 统一为 13 段；断开的三反引号代码围栏
- `LICENSE` 附录与 `NOTICE` 的著作权人由 `Zebra`（非法律主体）改为 `Chen Wenming (ZebraOps)`

### Changed
- `docs/commercial/pricing.md` → `docs/internal/pricing.md`：内部报价区间不随公开仓库发布
- `docs/commercial/services.md` 顶部加「非对外报价承诺」声明
- CI 断言从「服务数 ≥ 12」改为精确断言 13 个常驻服务且必须含 `demo-slow`

## [1.0.0] - 2026-11-30

### Added
- 首个开源版本：项目门面 + 一键演示栈
- 一条命令起 12 容器演示栈（桩模型，无需 key）——此处为 1.0.0 时的口径，1.1.0 起为 13 个
- 种子数据与端到端验收脚本
- 全平台文档索引（架构/运维/AI/规划）

> 1.0.0 之前的历史变更见 git 提交记录与 tags。
