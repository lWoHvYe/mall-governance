# mall-governance —— 中心治理仓

> **定位**：AI-2A 试点（AI Runtime v2 / mall-ai 拆仓）的治理载体。**2027-01-02 试点六阶段完成**，协作规则集经 D8 升格为"待验证基线"草案（[ADR-0002](adr/0002-pilot-baseline-codification.md)）；本仓现为该基线的规则正文 + 封存证据档案。人类 = Governance Owner；制度化生效门见 ADR-0002（第二项目验证或 human 明示定稿）。
> **生效依据**：[AI 2A 试点方案](pilots/ai-2a/ai-2a-pilot-plan.md) §2/§4 P-0，human 2027-01-01 批准（D-7a/b），记录见其 §10。

## 内容红线（权威稿 L1.8，机械 guard 见 `scripts/check.sh`）

本仓**只放规则与指针**：

- 不存契约本体副本（proto/OpenAPI/事件 Schema/生成代码一律不放，guard 拦截）；
- 不建执行台账（协调信息写各仓 PR/Issue，见权威稿 L1.3“产物放哪”）；
- 不成为额外审批中枢（契约权威仍在各域 owner 仓：C-A/C-B → mall-ai，C-C → gin-kratos-gorm）；
- 某域权威不属于任一服务仓时按 D7 另立契约仓，不由本仓代收。

## 目录

| 路径 | 内容 |
|---|---|
| `AGENTS.md` | 治理仓 Agent 规则：只记录、不写正文；人类门、append-only、subagent 与收尾检查 |
| `governance/ai-2a-workspace-collaboration.md` | 工作区协作规则 **live 文档**（pilot，human 2027-01-01 批准为权威版本）：任务路由、跨仓 brief、并发协调、subagent 政策、易变事实入档纪律 |
| `governance/polyrepo-governance-design-overview.md` | 多仓治理唯一权威稿（L0/L1/L2/L3，2027-01-01 自 gin-kratos-gorm 迁入） |
| `governance/ownership-matrix.md` | 跨域所有权矩阵（**仅指针**，指向各域 owner 仓的权威资产） |
| `adr/` | 跨仓 ADR（独立起册，编号从 0001 起，不回链各仓内部 ADR 序列） |
| `pilots/ai-2a/` | AI 2A 试点顶层方案（已批准）与试点记录（§10 append-only） |
| `scripts/check.sh` | 机械 guard：禁契约副本目录/文件、仓内相对链接检查。本地手跑；尚未挂入远端必需检查（2027-01-01 核对三仓 main 无 branch protection/rulesets） |

## 变更程序

- **目标形态（启用分支保护后）**：变更走 PR + 人类批准；分支保护 + 必需审查；Agent 不得自批。
- **当前形态（2027-01-01）**：远端 `origin` 已建立并推送；分支保护/必需审查尚未启用（2027-01-01 核对三仓 main 均无 protection/rulesets），落账仍以“人类在会话中的明确批准 + commit message 记录批准来源”为审批留痕；同等禁止 Agent 自批、禁止夹带未批准条款。
- 引用本仓规则的项目/仓按**锁定的 commit SHA**引用（L1.8 可锁定分发）；更新走独立同步 PR，各仓按本仓规则吸收。

## 与相邻仓的关系

- `../gin-kratos-gorm`：业务主仓 + gateway/admin BFF；治理经验来源仓，`docs/HISTORICAL.md` 登记其迁出文件的指针。
- `../mall-ai`（已建立）：ai 服务与 ai 域契约/canonical 的 owner 仓；阶段/Release 状态、契约版本与下一闸以 mall-ai `specs/README.md`、各 change 的 Release record 与 [pilot](pilots/ai-2a/ai-2a-pilot-plan.md) §10 为准（本 README 不维护阶段快照）。
