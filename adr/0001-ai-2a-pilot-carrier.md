# ADR-0001：AI Runtime v2 载体 —— mall-ai 独立仓 + mall-governance 中心仓（2A 试点）

- **状态**：Accepted（human 2027-01-01 会话内批准；本地过渡形态留痕，见仓 README“变更程序”）
- **决策输入**：human 指示——AI 模块重做按 B 方案执行；增设中心治理仓构成完整 2A；本 ADR 记录批准结果，方案正文权威见下，不复述条款。
- **权威正文**：`pilots/ai-2a/ai-2a-pilot-plan.md`（Approved，§10 记录裁决与执行）；治理条款：`governance/polyrepo-governance-design-overview.md`。

## Context

AI Runtime v2 需要在不污染业务主仓（gin-kratos-gorm，Constitution v9）的前提下重做 ai 服务，同时组织需要路径 2A（同团队跨仓联调）的第一例真实任务证据。权威稿 L1.3/L1.5/L2.2 要求：契约草稿 Single-Writer 落 owner 仓、契约权威与治理载体分离、Agent 写边界按仓收窄。

## Decision

1. **三仓形态**（并列目录 `ai-2a/{gin-kratos-gorm, mall-ai, mall-governance}`，非 git 容器）：
   - `mall-ai`：ai 服务 + ai 域 canonical + `contracts/ai/` 契约域（C-A/C-B 权威）；
   - `gin-kratos-gorm`：业务主仓，ai 域转契约消费方；C-C 权威不变；
   - `mall-governance`：治理载体，仅规则与指针（L1.8 红线，机械 guard 就位）。
2. **托管**：两新仓本地先行使用，后续推远程；分支保护/必需审查在远程就位时配置。过渡期审批留痕 = 人类会话批准 + commit message。
3. **角色**：Contract DRI=human；ai 域草稿 Orchestrator（唯一写入者）=lead agent；Service Code Owner / Release Owner / 基线 Owner=human（按各仓宪法）。
4. **顺序**：P-0（本仓，已执行）→ P-1（api/ 独立 Go module + 首 tag）→ P0（行为等价搬迁第一圈）→ P1+（v2 阶段 1–6，SPEC-0040 起于 mall-ai specs/）。
5. **证据边界**：非生产试点；依赖线上事实源的环节记 N/A 或 dev/UAT 模拟（试点方案 §1）。

## Consequences

- 批准范围仅“载体与协作路径”（D-7a/b/d）；**不等于**批准提案 §12 决定 1–6（AI v2 行为变更仍逐项裁决、逐项走各自 SPEC/ADR）。
- 双仓 CI 时差、统一 mall.v1 切分、前端 TS 生成链、中心仓双源漂移四项风险照试点方案 §8 跟踪。
- 本试点的出口清单与证据行记录于试点方案 §10.2（append-only）；结束产出一页总结，不另建台账。
