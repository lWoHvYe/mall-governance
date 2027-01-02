# 跨域所有权矩阵（仅指针）

> 本矩阵只登记“权威资产在哪个仓的哪个位置、归谁”，**不复制任何本体**（L1.8 红线）。路径均相对于指针所列仓根；仓本地布局为 `ai-2a/<repo>` 并列目录（试点方案 §2）。本矩阵只维护稳定的权威位置与责任关系；版本、发布状态、commit SHA 与当前会话身份不在矩阵维护，见各 owner 仓的记录。
> 更新纪律：所有权/基线变更走本仓 PR + 人类批准；权威资产本身的变更在 owner 仓按各仓宪法执行，矩阵随之更新指针。

## 角色（human 2026-12-31 / 2027-01-01 指定）

| 角色 | 承担者 | 范围 |
|---|---|---|
| Governance Owner（D8 升格前实操形态） | human | 本仓全部变更批准 |
| Contract DRI | human | 全部契约域语义裁决（C-A/C-B/C-C） |
| ai 域契约草稿 Orchestrator（唯一写入者） | 按每次任务授权/brief 指定（不在本矩阵固化） | mall-ai `contracts/ai/` 草稿维护权；不含语义批准、合入审批、放量权 |
| Service Code Owner / Release Owner | human（各仓分别按本仓宪法执行） | 各仓代码合入与 Release |
| 兼容基线 Owner | human | 各契约域基线更新独立评审（D4；首例见试点方案 §4 “P0 附带 D4 实战”） |

## 契约域

| ID | 契约域 | 机器接口权威（owner 仓） | 行为权威（canonical） | 消费方 | 备注 |
|---|---|---|---|---|---|
| C-A | AIService gRPC（实测 16 RPC，Chat server-stream） | mall-ai `contracts/ai/api/proto/mall/ai/v1/ai.proto`（AI 域契约权威；版本/绑定/正式 tag 以 `contracts/ai/cb/BINDING.md` 与 git tag 为准；Q1-B1 AI 域草案消息；无业务 proto 依赖） | mall-ai `specs/`（ai 域 canonical；canonical inventory 在 mall-ai `specs/README.md`） | gin-kratos-gorm gateway/admin（消费 `contracts/ai` 正式版本；当前锁版见 gin `go.mod`） | 归属指针；Release/阶段记录见 mall-ai `specs/README.md` 与 mall-governance pilot §10 |
| C-B | SSE 事件契约 v2 / 中性词汇表 | mall-ai `contracts/ai/`（`cb/` schema+wire-mapping+scenarios；版本/绑定/正式 tag 以 `contracts/ai/cb/BINDING.md` 与 git tag 为准） | mall-ai `specs/`（SPEC-0007 `AI-ST-01..03` §4.3；consumer 家族 gin SPEC-0021 §5.1 `SSE2-AC-01..12`） | gin-kratos-gorm BFF + frontend（消费 `contracts/ai` 正式版本；锁版见 `go.mod`） | 归属指针；Release/阶段记录见 mall-ai `specs/README.md` 与 pilot §10 |
| C-C | 业务 gRPC（catalog/order/cart/aftersales/promotion/inventory 聚合读口） | gin-kratos-gorm `api/`（独立 Go module，module path `github.com/lWoHvYe/gin-kratos-gorm/api/v2`；版本以 git tag 为准） | gin-kratos-gorm `specs/`（业务 canonical；AI 域 canonical 已迁 mall-ai） | mall-ai（go.mod 锁 gin `api/v2` 正式版本；无 replace） | 归属指针；历史 AIService 切出见 pilot §10 与 gin `api/` 记录 |
| C-D | NATS 事件 `shop.catalog.product.changed.v1` | gin-kratos-gorm `internal/platform/events`（事件权威不迁） | gin-kratos-gorm | mall-ai 侧 consumer（订阅方迁） | 归属指针 |

## 兼容基线（D4）

| 基线 | 位置 | Owner | 更新规则 |
|---|---|---|---|
| proto 破坏性对比基线（现统一） | gin-kratos-gorm `api/proto/mall/v1/mall.proto.baseline.json` | human | 独立评审留痕，禁随功能 PR 自改；C-A 切出后的基线移除走独立 PR（P0 D4 实战） |
| C-A 域新基线 | mall-ai `contracts/ai/`（随首个正式契约版本建立） | human | 同上 |

## 长期权威分布（防第二事实源）

- **工作区协作规则（live，pilot）**：本仓 `governance/ai-2a-workspace-collaboration.md`（2027-01-01 human 批准为权威版本）；根目录 `AGENTS.md` 与各仓 AGENTS §0.x 是派生摘要，冲突以 live 文档为准。
- ai 域 canonical spec / ADR 历史：见上表；gin-kratos-gorm `specs/README.md` 对已迁条目留“权威已迁至 mall-ai”指针行，不保留正文副本（试点方案 §5）。
- gin-kratos-gorm 仓内文件路径 ownership（非静态角色）：该仓 `docs/ownership.md`，属 L2 层，不入本矩阵。
- 各仓自身开发规则：各自 Constitution/AGENTS，**版本以各仓文件头为准**（本矩阵不锁版本号，避免 bump 连锁过时）。
