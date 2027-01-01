# 跨域所有权矩阵（仅指针）

> 本矩阵只登记“权威资产在哪个仓的哪个位置、归谁”，**不复制任何本体**（L1.8 红线）。路径均相对于指针所列仓根；仓本地布局为 `ai-2a/<repo>` 并列目录（试点方案 §2）。状态列标注尚未落地的条目。
> 更新纪律：所有权/基线变更走本仓 PR + 人类批准；权威资产本身的变更在 owner 仓按各仓宪法执行，矩阵随之更新指针。

## 角色（human 2026-12-31 / 2027-01-01 指定）

| 角色 | 承担者 | 范围 |
|---|---|---|
| Governance Owner（D8 升格前实操形态） | human | 本仓全部变更批准 |
| Contract DRI | human | 全部契约域语义裁决（C-A/C-B/C-C） |
| ai 域契约草稿 Orchestrator（唯一写入者） | lead agent（本会话，L1 主控） | mall-ai `contracts/ai/` 草稿维护权；不含语义批准、合入审批、放量权 |
| Service Code Owner / Release Owner | human（各仓分别按本仓宪法执行） | 各仓代码合入与 Release |
| 兼容基线 Owner | human | 各契约域基线更新独立评审（D4；首例见试点方案 §4 “P0 附带 D4 实战”） |

## 契约域

| ID | 契约域 | 机器接口权威（owner 仓） | 行为权威（canonical） | 消费方 | 状态 |
|---|---|---|---|---|---|
| C-A | AIService gRPC（实测 16 RPC，Chat server-stream） | mall-ai `contracts/ai/api/proto/mall/ai/v1/ai.proto`（当前草稿 `d708b7a4` @ `p0-ca-aiservice-draft`；Q1-B1 `AICampaignDraft`/`AIPromotionRuleDraft` + Q2 `mall.ai.v1` + Q3 本地 Empty；无业务 proto 依赖；旧草稿 `2c6fcf0f` INVALIDATED） | mall-ai `specs/`（待迁） | gin-kratos-gorm gateway/admin（dev 分支 `p0-ca-draft-integration` @ `725718f` 重绑 B1 草稿） | **Q1–Q3 已裁决**；草稿待正式契约 PR 合入 mall-ai main 并发 `contracts/ai/v1.0.0`；消费方契约层联调已通过，真实 AI 服务待步骤 4 迁入 mall-ai |
| C-B | SSE 事件契约 v2 / 中性契约词汇表 | mall-ai `contracts/ai/` | mall-ai `specs/`（提案 D1/D2） | gin-kratos-gorm BFF + frontend | planned（v2 阶段 2，首个增量契约谈判） |
| C-C | 业务 gRPC（catalog/order/cart/aftersales/promotion/inventory 聚合读口） | gin-kratos-gorm `api/`（独立 Go module `github.com/lWoHvYe/gin-kratos-gorm/api`；`p1-api-module-split` 已合入 main，本地 tag `api/v1.0.0` @ `aba23a2`；远程推送待做） | gin-kratos-gorm `specs/` | mall-ai | **P-1 已合入并打本地 tag**（行为等价，记录见试点方案 §10.2/§10.3/§10.8） |
| C-D | NATS 事件 `shop.catalog.product.changed.v1` | gin-kratos-gorm `internal/platform/events`（事件权威不迁） | gin-kratos-gorm | mall-ai 侧 consumer（订阅方迁） | active |

## 兼容基线（D4）

| 基线 | 位置 | Owner | 更新规则 |
|---|---|---|---|
| proto 破坏性对比基线（现统一） | gin-kratos-gorm `api/proto/mall/v1/mall.proto.baseline.json` | human | 独立评审留痕，禁随功能 PR 自改；C-A 切出后的基线移除走独立 PR（P0 D4 实战） |
| C-A 域新基线 | mall-ai `contracts/ai/`（随首个正式契约版本建立） | human | 同上 |

## 长期权威分布（防第二事实源）

- ai 域 canonical spec / ADR 历史：见上表；gin-kratos-gorm `specs/README.md` 对已迁条目留“权威已迁至 mall-ai”指针行，不保留正文副本（试点方案 §5）。
- gin-kratos-gorm 仓内文件 ownership（并行实施细节）：该仓 `docs/ownership.md`，属 L2 层，不入本矩阵。
- 各仓自身开发规则：各自 Constitution/AGENTS（gin-kratos-gorm = Constitution v9 / AGENTS v7.2）。
