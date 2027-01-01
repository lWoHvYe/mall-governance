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
| C-A | AIService gRPC（实测 16 RPC，Chat server-stream） | mall-ai `contracts/ai/api/proto/mall/ai/v1/ai.proto`（**最新正式版 v1.2.0**，tag `contracts/ai/v1.2.0` @ `febda8c`，SPEC-0043 Q6=B additive 增 optional `admin`/`context`；历史初始版 v1.0.0 @ `9718b4e`，Stage 1 Release head `d443b0b`；Q1-B1 AI 域草案消息；无业务 proto 依赖） | mall-ai `specs/`（SPEC-0006..0011、0032、0038、0040 已迁入；`ai-runtime` canonical v0 = SPEC-0040；canonical inventory 在 mall-ai specs/README；SPEC-0007 v1.4.0 已合入 SPEC-0043 AI-SS-01..06；SPEC-0006 v1.3.0 已合入 SPEC-0044 AI-GD-01..06；SPEC-0006 v1.4.0 已合入 SPEC-0045 AI-HV-01..06） | gin-kratos-gorm gateway/admin（go.mod 当前 require `contracts/ai v1.1.0`；C-A v1.2.0 为 optional additive，gin 无必须跟进，v1.2.0 由 mall-ai 服务自身锁定消费） | **Stage 1–3 Released（本地/非生产）**：阶段 1 `AI-RUNTIME-V2-01-R1`（SPEC-0040，Release head mall-ai `d443b0b`/gin `19c82d91`）；阶段 2 `AI-STREAM-V2-01-R1`（SPEC-0041，C-B `v1.1.0`）；阶段 3 `AI-SESSION-V2-01-R1`（SPEC-0043，C-A `v1.2.0`，session scope 键迁移）；阶段 3.5 `AI-GUARDRAILS-01-R1`（SPEC-0044，护栏默认开启，C-A/C-B 零改动；pilot §10.27）已 Release；阶段 4 `AI-HITL-V2-01-R1`（SPEC-0045，模型驱动 HITL：C-A 零改动 + C-B additive tag `contracts/ai/v1.3.0`@bd23e3b，主模块 require 维持 v1.2.0（Go 包不变）；pilot §10.28）已 Release；镜像构建/真实 live 仍未验证 |
| C-B | SSE 事件契约 v2 / 中性词汇表 | mall-ai `contracts/ai/`（**released v1.1.0** @ tag，2027-01-01；`cb/` schema+wire-mapping+7 scenarios） | mall-ai `specs/`（SPEC-0007 `AI-ST-01..03` §4.3；consumer 家族 gin SPEC-0021 §5.1 `SSE2-AC-01..12`） | gin-kratos-gorm BFF + frontend（已随 `AI-STREAM-V2-01-R1` 锁正式版） | **`AI-STREAM-V2-01-R1` 已 Release（2027-01-01）**：首个 L-A 真跨仓试点完成，纯 additive（C-A 仅新增 optional `payload_json`，Q7 授权）；观察结果见 pilot §10.22 |
| C-C | 业务 gRPC（catalog/order/cart/aftersales/promotion/inventory 聚合读口） | gin-kratos-gorm `api/`（独立 Go module；历史 tag `api/v1.0.0` @ `aba23a2` 为 D4 前内容；**当前 module path `github.com/lWoHvYe/gin-kratos-gorm/api/v2`，tag `api/v2.0.0` @ `08cc99d` 已推远端**，移除旧 AIService 后按 semver major） | gin-kratos-gorm `specs/`（AIService 已不属于 C-C；旧 AI 域 canonical 已迁 mall-ai） | mall-ai（go.mod 锁 gin `api/v2 v2.0.0`；无 replace） | **D4 已按 semver major 发布并推送**：gin main `8465348` 去 replace；Stage 1 Release 时 mall-ai main `d443b0b` 已消费 `api/v2 v2.0.0`；`api/v1.0.0` 保留为历史 tag |
| C-D | NATS 事件 `shop.catalog.product.changed.v1` | gin-kratos-gorm `internal/platform/events`（事件权威不迁） | gin-kratos-gorm | mall-ai 侧 consumer（订阅方迁） | active |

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
