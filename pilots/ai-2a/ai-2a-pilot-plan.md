# AI Runtime v2 —— 独立仓 2A 试点顶层方案

> **状态**：Approved（2027-01-01 human 裁决 §7 D-7a/b/d；决定 7 已批，提案 §12 决定 1–6 仍逐项独立裁决。批准与 P-0 执行记录见 §10）。本文件即权威稿 L1.3 所说“人类批准一次的跨仓顶层方案/骨架方向”，不逐条进入 SDD、不定义 AC；批准生效范围为“载体与协作路径”，AI v2 各行为变更仍按提案 §8/§12 走各自 SPEC/ADR。
> **决策输入**：human 2027-01-01 指示——AI 模块重做（gin-kratos-gorm 仓 `docs/proposals/ai-runtime-v2-design.md` rev 0.4→0.5）按 B 方案执行：新 AI 服务落独立仓，作为本组织第一例路径 2A（同团队跨仓联调）真实验证；并确认三仓形态：**增设中心治理仓，契约权威、执行闭环与治理载体分离，才构成完整 2A**。
> **权威依据**：[polyrepo-governance-design-overview.md](../../governance/polyrepo-governance-design-overview.md) L1.3/L1.5/L2.2；本方案不改其条款，只是首个应用。
> **阅读提示（迁入中心仓后追加）**：本文件现居 mall-governance `pilots/ai-2a/`。正文为批准原稿，其中“本仓”除 §2 表 mall-governance 行与 P-0 “本仓即其预备载体”指中心仓外，均指 gin-kratos-gorm；指向 gin-kratos-gorm 仓内文件的链接已改为跨仓文本指针。裁决与执行记录只追加于 §7 注记与 §10。
> **双目标**：(a) 完成 AI Runtime v2；(b) 产出 2A 机制的真实任务端到端证据，供未来新项目群继承。两目标缺一不可，验收时分别报告。

## 1. 范围与证据声明（先说清能验证什么、不能验证什么）

- **同团队**：两仓均由 human + 同一组 Agent 控制，走 2A 而非 2B；不引入 SLA、InnerSource 谈判等 2B 机制。
- **非生产**：本仓定位为流程验证载体，不部署生产。依赖“线上在跑版本事实源”（D1 未关闭）的环节——生产放量组合核验、Draft Snapshot 生产门禁、金丝雀切流——记 **N/A 或以 dev/UAT 模拟**，试点结论按权威稿证据分级如实标注，不得声称为端到端生产验证。
- 本方案批准 ≠ 组织 L0 升格，≠ 修改本仓 Constitution/AGENTS。

## 2. 拆仓边界与权限（三仓）

| 仓 | 内容 | 权限归属 |
|---|---|---|
| `mall-ai`（新仓，名待 human 定） | ai 服务（`cmd/ai`、`internal/services/ai`、eval 基建）、ai 域 canonical、`contracts/ai/` 契约域 | Contract DRI=human；契约草稿 Orchestrator（唯一写入者）=lead agent；Service Code Owner / Release Owner=human |
| gin-kratos-gorm（本仓） | gateway/admin BFF、业务服务、frontend、api 契约发布方 | 维持现行 Constitution v9 / AGENTS v7.2 |
| `mall-governance`（中心治理仓，新） | 治理权威稿、跨域所有权矩阵（指针）、跨仓 ADR、本试点方案与出口总结；后续 L0 规则包落点 | 人类=治理 Owner（D8 升格前的实操形态）；变更走 PR + 人类批准，Agent 不得自批 |

- **Single-Writer 按契约所有权域成立**（权威稿 L1.3）：ai 域草稿由 Orchestrator 单写；本仓既有业务契约权威不变；不设全局写入者。
- Orchestrator 单写授权只含草稿维护权，不含契约语义批准、契约仓合入审批或放量权。
- **中心仓内容红线**（权威稿 L1.8）：`mall-governance` 只放规则与指针——所有权矩阵指向各域 owner 仓，不存契约本体副本、不建执行台账、不成为额外审批中枢；契约权威仍在 owner 域仓（C-A/C-B→mall-ai，C-C→本仓）。某域权威不属于任一服务仓时，按 D7 另立契约仓，不由中心仓代收。
- 本地工作区为三仓**并列**目录（非 git 容器）：`ai-2a/{gin-kratos-gorm, mall-ai, mall-governance}`；A、B 不得嵌套进任何仓的工作树，避免污染落点校验（L2.2）。
- **工作区路由**（按写入落点选根目录，环境即控制）：
  - 单仓任务（服务代码/测试/本仓 specs、governance 矩阵与 ADR 更新）只开对应仓工作区，由沙箱把写边界收窄到本仓——L2.2 最小授权由机制而非纪律保证；
  - 仅 Orchestrator 角色开 `ai-2a` 多根工作区：契约草稿与正式 PR、Draft Snapshot 绑定/重绑、跨仓联调验证、试点记录归集；
  - 派发的子 Agent 以对应仓（或其 worktree 目录）为会话根；
  - 反模式：单仓任务习惯性挂多根（扩大误写面与上下文噪音）；跨仓契约任务拆成两个单仓会话接力（丢失同时可见性，逼出草稿搬家）。
  - 本路由本身是验证点：记录真实任务中“沙箱收窄 vs 提示词纪律”各自的失效案例。

## 3. 契约域盘点（拆仓切什么）

| ID | 契约 | 现状 | 拆仓后权威 | 方向 |
|---|---|---|---|---|
| C-A | `AIService` gRPC（`Chat` server-stream 等 ~14 RPC，现嵌于统一 `mall.proto:1532`） | 两仓共用单 module 的 `api/gen` | **mall-ai** `contracts/ai/api/` | ai 提供，本仓 gateway/admin 消费 |
| C-B | SSE 事件契约 v2 / 中性契约词汇表（提案 D1/D2） | 尚不存在，阶段 2 定义 | **mall-ai** `contracts/ai/` | ai 提供，BFF+前端消费；首个真正的跨仓增量契约 |
| C-C | ai 作为消费者的业务 gRPC（catalog/order/cart/aftersales） | 同 module 直接引用 | **本仓**（不变） | 本仓发布 `api` 独立 module 正式版本，mall-ai 锁定消费 |

`contracts/ai/` 只承接机器接口与 scenarios，行为权威仍是 canonical spec（提案 §7 映射不变）。

## 4. 执行顺序

**P-0（中心治理仓建立，可与 P-1 并行）**：建 `mall-governance`（纯文档仓 + 分支保护/必需审查，先不建 CI 工具链）；迁入权威稿 [polyrepo-governance-design-overview.md](../../governance/polyrepo-governance-design-overview.md) 与本方案（`pilots/ai-2a/`），本仓与 mall-ai 各留指针不存副本；所有权矩阵、跨仓 ADR（含 2A 试点 ADR、SPEC-0039 收尾记录索引）落此仓。组织级 L0 的正式批准仍挂 D8，本仓即其预备载体。

**P-1（本仓，路径 0，可与 0038 并行）**：`api/` 从主 module 拆出为独立 Go module 并按 tag 发布首个正式契约版本；本仓自身改引该 module。行为等价，纯结构变更。目的：让“不可变正式契约版本”（L1.5 门禁的前提）成为可锁定的制品，而不是概念。

**P0（2A 正式启动——行为等价搬迁，第一圈闭环）**：
1. mall-ai 建仓；`AIService` proto 从 mall.v1 切出，草稿写在 mall-ai 的 `contracts/ai` feature 分支（语义与现契约等价，绑定 SHA 登记）。
2. 本仓 gateway 按草稿 SHA 联调（只用于开发验证，不进生产 main——L1.4/快照规则同规适用）。
3. 联调稳定 → 正式契约 PR 合入 mall-ai `main`，**随合入发布 contracts/ai v1.0.0**（契约包是 schema，不等服务 Release）。
4. 本仓切 v1.0.0、锁定依赖、重跑契约测试后独立合 main；mall-ai 迁移 ai 代码与测试，行为等价。
5. 各仓独立审查、独立合入，不做绑定的大合并；直接切换的在途状态处置沿用提案 §6 切换语义表（会话悬崖等披露照旧）。

**P0 附带的首个 D4 实战**：切出 AIService 消息会使本仓 proto 基线（`mall.proto.baseline.json`）条目移除——基线更新 PR 必须由基线 Owner（human）独立评审留痕，不得夹带在功能提交里。这是“业务变更 PR 不得自改基线自证兼容”规则的第一次真实执行。

**P1+（AI v2 阶段 1–6 照提案顺序，主战场移到 mall-ai）**：SPEC-0040 起于 mall-ai specs/；每阶段中凡触及 C-A/C-B 契约面的，重复“草稿 → 正式 PR → 版本发布 → 本仓锁版本重测 → 各自合入”节奏。阶段 2（SSE v2 事件契约）是首个**增量契约谈判**演练，验证 SUPERSEDED-COMPATIBLE / INVALIDATED 分级与重绑通知；阶段 3/4 的键与 checkpoint 设计在 mall-ai 域内，不跨仓。

**0038 优先收口**：SPEC-0038（draft_cart 5s 预算）在本仓走完后其 AC 再迁 mall-ai canonical——先让新 AC 模型（宪法 v9/ADR-0055）在旧仓完成端到端验证，避免两个变量同时动。

## 5. canonical 与记录迁移

- 迁 mall-ai：SPEC-0006..0011、0032、（收口后的）0038，及新建的 0040+、`ai-runtime` canonical。
- 留本仓：SPEC-0021/0022（BFF 面）、0035（gateway 上下文契约）、0037；ADR 全部留本仓作历史，mall-ai 的 ADR 索引重新起册并回链。
- 本仓 `specs/README.md` canonical inventory 对已迁条目加“权威已迁至 mall-ai”指针行，不保留第二份正文。
- mall-ai 的 L2 起步模板 = 本仓 Constitution v9 / AGENTS v7.2 / spec-guide 按权威稿附录 D 移植，不做逐字复制，按其自身技术栈裁剪。

## 6. 2A 验证点 ↔ 真实事件映射（试点出口清单）

| 权威稿机制 | 本方案中的验证事件 | 证据 |
|---|---|---|
| 契约草稿 Single-Writer | P0 步骤 1 | mall-ai feature 分支提交记录 |
| 子 Agent 独立 worktree、发现契约缺口停下上报 | P0/P1 各阶段实现期 | 任务记录与上报留痕 |
| Draft Snapshot SHA 登记、重绑 | P0 步骤 2、阶段 2 | 本仓联调 PR 绑定记录 |
| 草稿分支直接长成正式契约 PR（无搬家） | P0 步骤 3 | PR 历史 |
| 契约包随合入发布正式版本 | P0 步骤 3、每次增量 | module tag |
| 消费方锁正式版重测后独立合 main | P0 步骤 4、阶段 2 | 本仓 PR + CDC 结果 |
| SUPERSEDED-COMPATIBLE / INVALIDATED 分级 | 阶段 2 事件契约演进 | mall-ai PR 评论/状态检查 |
| 3 轮收敛、设计缺陷首轮回上游 | 全程（发生即记录，未发生记 N/A 并说明） | 试点总结 |
| D4 基线独立评审 | P0 附带项 | 基线更新 PR |
| 治理载体与契约权威分离（L1.8 红线） | P-0 起持续 | mall-governance 结构：无契约副本、矩阵仅指针 |
| 工作区路由：沙箱收窄 vs 提示词纪律 | P-0/P0 各任务 | 任务记录：误写拦截案例、多根/单根选择与返工情况 |
| 规则可锁定版本与分发（L1.8） | P1+ 两仓引用中心仓锁定版本 | 引用 tag/commit + 更新记录 |
| 各仓独立上线 | P0 步骤 5 后各阶段 Release | Release record |

试点结束产出一页总结（问题、假设、实际证据级别、未覆盖项），写回本文件末尾或 mall-ai 的 ADR-0001，不另建台账。

## 7. 需要人类确认的事项

> **2027-01-01 裁决结果（详见 §10.1）**：D-7a ✅；D-7b ✅（仓名定为 `mall-ai`/`mall-governance`，本地先行、后续推远程）；D-7c ⏳ 决定 1–6 仍逐项待裁；D-7d ✅（0038 已收口，前提满足）。

1. **D-7a**：批准本顶层方案（拆仓、契约域切分、P-1/P0/阶段顺序、N/A 范围）。
2. **D-7b**：mall-ai 与 mall-governance 的仓名、托管位置；P-0 执行后权威稿迁入中心仓，本仓 `docs/` 只留指针（替换现“载体暂不迁移”条款）。
3. **D-7c**：提案 §12 决定 1–6 与新增“决定 7（载体变更）”一并分批批准，不捆绑。
4. **D-7d**：0038 收口节奏（建议：先收口再启动 P0）。

## 8. 已知风险

- **统一 mall.v1 切分**：AIService 消息与业务消息存在共享类型（如 `CartDraftReply` 复用 cart 语义）——切分需逐类型定归属，P0 第 1 步先做类型清单，属契约设计缺陷则回上游，不留实现补丁。
- **前端 TS 生成链**：`frontend` 的 API 类型现从本仓 OpenAPI 生成；C-B 落地时前端消费源要随契约版本切换，列入阶段 2 tasks。
- **双仓 CI 时差**：行为等价搬迁期两仓版本配对窗口变长，是本方案主动引入的验证成本，按提案“直接切换”指示不设长期并行。
- **中心仓双源漂移**：迁入后若本仓/各仓残留权威稿副本或第二份所有权表，即违背“唯一权威”。P-0 迁移必须同 PR 删除源副本并留指针；mall-governance 的机械 guard（禁契约副本目录、链接检查）在其首个内容 change 中补建。

## 9. 迁移盘点与交接记录（2027-01-01 实测，供新工作区直接使用）

> 事实来源：对当前 main（`ac582ca`）的只读盘点；数量为当日实测。P0 执行时以此起步、以实际 diff 为准。

### 9.1 迁往 mall-ai（行为等价搬迁面）

- **服务代码**：`internal/services/ai/`（约 56 个 .go，含测试；生产文件 import eino 的有 9 个）+ `cmd/ai`、`cmd/ai-eval`、`cmd/ai-pref-eval`、`cmd/ai-rag-eval`；连同 AI 域合计 **~11.6k 行 Go**。
- **评测资产**：`deploy/eval/{ai-cases,context-cases,pref-cases,rag-cases}.yaml`；Make 目标 `ai-eval`（:265）、`ai-pref-eval`（:259）、`ai-rag-eval`（:262）；`scripts/check-ai-mesh.sh`。
- **契约 C-A**：`api/proto/mall/v1/mall.proto:1529-1532+`（`AIService`，`Chat` server-stream 及同段 AI 消息）。⚠ P0 步骤 1 的类型归属清单须从该段逐消息核引用关系（共享类型风险见 §8，如 `CartDraft*` 复用 cart 语义）。
- **Redis 键面（27 个命名空间，迁“键所有权清单”不迁数据——悬崖披露照旧）**：`ai:sess:*`、`ai:turn:{user}:active/done:*`、`ai:action:*`、`ai:cart:draft/done/recent:*`、`ai:hitl:cp/meta/owner:*`、`ai:prefs:*`+`ai:prefs:applied:*`、`ai:feedback:*`、`ai:ops:brief/lock/latest/feedback*`、`ai:rag:current/q:/sem:/versions`、`ai:rl:*`、`ai:usage:*`。
- **配置面**：`AI_*`/`EMBEDDING_*`/`RAG_*`/`OPS_BRIEF_WEBHOOK_*` env 表（现居提案与 gin-kratos-gorm 仓 `docs/ai-design.md` §Configuration）。
- **canonical specs**：SPEC-0006..0011、0032、（收口后）0038 迁入；本仓 `specs/README.md` 加“权威已迁至 mall-ai”指针（§5 既定）。

### 9.2 留本仓（mall-ai 成为消费方/被消费方）

- **BFF 消费面**：`internal/services/gateway/ai_handlers.go`（SSE/120s 预算/context 转发）、`internal/services/admin/{ai_handlers,ai_hitl,ai_ops,ai_quality,ai_rag}.go`；SPEC-0021/0022/0035/0037 留本仓。
- **前端**：`frontend/apps/admin-web/src/views/ai/AiChatView.vue`、`views/AiQualityView.vue`、`views/promotions/CampaignDraftView.vue`、storefront AI widget（SSE 解析 `utils/sse.ts`）；e2e `admin-ai-turn-action.spec.ts`、`storefront-ai-context.spec.ts`、`adminAiStream.spec.ts`。C-B 落地时前端 TS 生成链切换（§8 既定）。
- **部署与观测**：compose `ai` + `ai-rag-build` 服务；chart templates `ai-rag-build.yaml`/`deployments.yaml`/`networkpolicies.yaml`/`authorizationpolicy.yaml`/`pdb.yaml`；`deploy/compose/observability/alerts.yml` 的 `mall_ai_*` 规则；`docs/openapi/{gateway,admin}.yaml` AI 路由。
- **业务 RPC（C-C 权威不变）**：catalog/order/cart/aftersales/promotion(`EvaluateDraft`)/inventory 聚合读口；NATS `shop.catalog.product.changed.v1` 由 mall-ai 侧 consumer 订阅（订阅方迁、事件权威不迁）。

### 9.3 过程记录指针（新工作区开干前必读的既有状态）

- **SPEC-0039**：已停止并经 merge `a604219` 保留记录（ADR-0056 已入册）；**supersede 处置未做**——按提案 §7a 六步执行，随 §12-2 的人类决定走；注意 specs/README 主表本就缺 SPEC-0039 行（§7a-5 已列补录）。
- **两轮独立评审原始报告**：`.tmp/review/AI-RUNTIME-V2-DESIGN/DESIGN-REVIEW-{ARCH,GOV}.md`（含 ROUND2 节）。按治理规则不提交、不入库；新工作区与本机并列目录同文件系统，需要细节直接读该路径；结论浓缩已入提案 §13。
- **待人类批准清单**：提案 §12-1..6 + 本文件 §7 D-7a..d。批准前两个新仓都不建。

### 9.4 新工作区建议动作序（收到批准后）

1. P-0：建 `mall-governance`（按 §2 红线：规则+指针；先不建 CI），权威稿与本文件迁入 `pilots/ai-2a/`，本仓留指针。
2. P-1：本仓 `api/` 拆独立 Go module + 首 tag（行为等价，路径 0）。
3. P0：mall-ai 建仓 → C-A 草稿（`contracts/ai` feature 分支，含 §9.1 类型归属清单）→ 本仓按草稿 SHA 联调 → 正式 PR 合入随发 v1.0.0 → 本仓锁版本重测 → 代码/测试搬迁（行为等价，D4 基线独立评审实战）。
4. SPEC-0040（P1+ 阶段 1）起于 mall-ai specs/：输入=提案 rev 0.5 + 本文件；**clarify 必须覆盖**提案 D4 五问、§7 风险、本文件 §8；高风险阶段 2/3/4 按提案 §6 门执行。
5. P0 搬迁完成后在本文件末尾（或 mall-ai ADR-0001）记第一圈闭环的 2A 证据行（对照 §6 出口清单，未发生项记 N/A）。

## 10. 试点记录（append-only）

### 10.1 2027-01-01 人类批准与 P-0 执行

- **批准**：D-7a 全案（三仓边界、契约域切分、P-1/P0/阶段顺序、§1 N/A 证据范围）；D-7b 仓名定为 `mall-ai`、`mall-governance`，**本地先行使用、后续再推远程托管**（分支保护/必需审查等远端机制在推远程时配置）；D-7d 前提已满足——SPEC-0038 于 2026-12-31 merged、Release `AI-DRAFT-CART-TIMEOUT-01-R1`，AI-DCT-01..04 已入 canonical SPEC-0006（本仓 `specs/README.md`）。
- **未批准/待裁**：提案 §12 决定 1–6 仍逐项独立裁决；SPEC-0039 supersede 处置挂 §12-2；组织 L0 升格挂 D8。
- **P-0 落点**：权威稿 → `governance/polyrepo-governance-design-overview.md`；本方案 → `pilots/ai-2a/ai-2a-pilot-plan.md`；所有权矩阵 → `governance/ownership-matrix.md`（仅指针）；跨仓 ADR → `adr/0001-ai-2a-pilot-carrier.md`（含 SPEC-0039 收尾记录索引）；机械 guard → `scripts/check.sh`（禁契约副本目录 + 仓内链接检查，本地手跑，按方案暂不建 CI）。
- **gin-kratos-gorm 侧**：同 commit 删除两文件副本，`docs/HISTORICAL.md` 登记指针；`docs/proposals/ai-runtime-v2-design.md` 内指向链接改跨仓指针。
- **证据级别**：本节为设计文档评审 + 真实任务执行留痕；非生产证据（§1 边界不变）。

### 10.2 §6 出口清单证据行（随执行追加）

| 验证点 | 状态 | 证据 |
|---|---|---|
| 治理载体与契约权威分离（L1.8 红线） | ✅ P-0 | 本仓结构无契约本体、无执行台账、矩阵仅指针；`scripts/check.sh` guard 随首个内容 change 就位 |
| 工作区路由：沙箱收窄 vs 提示词纪律 | 🟡 观察中 | Orchestrator 会话按 §2 挂 `ai-2a` 多根；P-1 单仓任务亦在该多根会话执行（Runtime 无法另开单根会话），收窄靠提示词纪律：落点核对显示未越仓写、无“误写拦截”案例；此例说明 §2 路由的环境化需要 Runtime 会话根能力支持，否则为纪律保证 |
| 契约包是 schema，随合入发布正式版本 | ✅ P-1（本地 tag；远程待推） | human 2027-01-01 授权后：gin `p1-api-module-split` fast-forward 合入 main，tag `api/v1.0.0` 指向 `aba23a2`（本地创建，未推 origin）；主模块 `require api v1.0.0` + 过渡 `replace => ./api`（远程可解析后移除） |
| 契约草稿 Single-Writer | ✅ P0 步骤 1–3 | mall-ai 建仓（`5483d10`）；C-A 草稿在 feature 分支 `p0-ca-aiservice-draft`，仅 Orchestrator（lead）写入；Q1-B1 草稿 `d708b7a4` 已按 human 授权正式化：合入 main `9718b4e` 并打 tag `contracts/ai/v1.0.0`（旧 `2c6fcf0f` INVALIDATED） |
| Draft Snapshot SHA 登记与重绑 | ✅ P0 步骤 2（开发验证绑定 + 一次重绑） | 旧草稿 `2c6fcf0f` 曾由 gin 分支 `f2e6687`+`610c7a7` 绑定，因 Q1 语义变更按 L1.4 **INVALIDATED**；gin 分支 `725718f` 重绑到 Q1-B1 草稿 `d708b7a4`（go.mod 本地 replace）；仅开发分支，未进 main，未当正式版本 |
| 子 Agent 发现契约缺口停下上报 / 设计缺陷首轮回上游 | ✅ 已闭环（Q1–Q3 裁决） | 类型归属清单发现真实共享类型是 `ResumeCampaignDraftRequest` 内嵌业务 `Campaign`/`PromotionRule` + 通用 `Empty`（非方案举例的 CartDraftReply）；停止语义定稿并上报 DRI，human 2027-01-01 裁决 Q1=**B1**（AI 域 typed 草案消息 `AICampaignDraft`/`AIPromotionRuleDraft`，移除业务 proto 依赖）、Q2=`mall.ai.v1`、Q3=本地 `Empty`；见 §10.8 |
| 消费方按草稿 SHA 联调（开发验证） | ✅ P0 步骤 2–4 | dev 阶段：gin `725718f` 重绑 B1 草稿 `d708b7a4`，测试全绿（含在进程测试 server gRPC seam）；步骤 4 后真实服务已迁 mall-ai（`c3d5df9`），并以真实进程复测 gateway/admin HTTP → 真实 mall-ai gRPC → 真实 Redis Stack：preferences PUT/GET/DELETE、feedback summary 全部通过（临时 scratch 测试，不提交；证据见 `.tmp/review/AI-2A-P0/CROSSPROCESS-E2E.md`）。仍非全业务栈 live/生产验证 |
| 契约草稿分支直接长成正式契约 PR（无搬家） | ✅ P0 步骤 3 | mall-ai feature 分支 `p0-ca-aiservice-draft` 直接合入 main（无新分支/无草稿副本搬迁）；因 main 已含 L2 基线（`ce00493`），以 `--no-ff` merge commit `9718b4e` 独立合入 |
| 契约包随合入发布正式版本 | ✅ P0 步骤 3（本地 tag） | 合入同一窗口打 annotated tag `contracts/ai/v1.0.0` @ `9718b4e`（本地；远程待推）；独立审查 `APPROVE WITH COMMENTS` 无 blocker；Q1-B1 语义变更已由 human DRI 裁决并经字段映射/校验语义核对 |
| 消费方锁正式版重测后独立合 main | ✅ P0 步骤 4（本地） | human 2027-01-01 批准步骤 4 全段：gin `c95644b` 切 `contracts/ai/v1.0.0`、去 mall-ai replace，build/vet/test/test-race/arch/proto-guard 通过后 fast-forward 合 main；AI 代码/eval 已从 gin 移除（`2bbcbed`），真实服务迁 mall-ai（main `c3d5df9`，独立审查 APPROVE WITH COMMENTS 无 blocker），真实跨进程 seam 通过。远程推送/干净环境构建见 §10.10 限制 |
| D4 基线独立评审 | ✅ P0 附带项（human 批准） | gin 独立分支 `p0-d4-baseline-remove-ai`：feature `c27e853` 从 `mall.proto` 移除旧 `AIService`/AI 消息并重生成 `api/gen`；baseline `f2fd783` 单独提交（1026→978 条，`make proto-guard` OK）；未夹带在功能提交；human 以基线 Owner 身份 2027-01-01 通过 ask-question 批准合入 main（`f2fd783`） |
| 各仓独立上线 | N/A（非生产试点 §1） | 未部署/UAT/生产；仅本地 dev 验证；部署清单留 gin，AI 源码/build 在 mall-ai（见 §10.10 限制） |
| 规则可锁定版本与分发（L1.8） | ⏳ 未做（P1+） | 当前上游治理文件按路径引用；可锁定规则包/标签分发未实施，列 P1+ follow-up |
| 其余验证点（草稿分支长成正式 PR 后其余、正式版本发布、演进分级、3 轮收敛、独立上线等） | 部分完成/未到达 | 见 §10.8/§10.9/§10.10；未发生项在 P1+ 或出口总结记 N/A + 说明 |

### 10.3 P-1 执行记录（2027-01-01）

- **变更面**：`api/` 拆独立 module `github.com/lWoHvYe/gin-kratos-gorm/api`（own go.mod/go.sum，依赖版本与主模块对齐）；3 个 proto 的 `go_package` 改全路径并用 CI 同版本插件重生成（protoc 36.2 / protoc-gen-go v1.36.12 / protoc-gen-go-grpc v1.5.1）；334 个 Go 文件仅 import 路径一行变化 + gofmt 重排序；主模块 `require api v1.0.0` + 临时 `replace => ./api`；Makefile 新增 `api-check` 并入 `verify`；CI 新增 “API module build” 步骤；`docs/contracts.md` 登记 module 权威与治理指针。
- **行为等价披露**：wire 格式、消息、RPC、字段号零改动；`api/gen` 内嵌 descriptor 的 `go_package` 选项字节随之变化（选项，非语义）；`mall.proto.baseline.json` 未动（1026 条基线，proto-guard OK）。
- **验证**：build / vet / test / test-race / proto-guard / tmp-check / api-check（go mod verify）/ gofmt 全绿。
- **遗留（人类关口）**：审查合入 `p1-api-module-split` → 打 tag `api/v1.0.0` → 推送 origin 后 mall-ai 才能按不可变版本消费（P0 前提；本地过渡可用 file:// git 替代锁定 tag 验证）。

### 10.4 P0 步骤 1 执行记录（2027-01-01）

- **mall-ai 建仓**：并列目录 `ai-2a/mall-ai`，提交 `5483d10`（README 声明定位/红线/待迁面）；远程待推（D-7b 本地先行）。
- **C-A 草稿**：分支 `p0-ca-aiservice-draft` commit `2c6fcf0f`。`contracts/ai/api/proto/mall/ai/v1/ai.proto`：AIService 实测 16 RPC（方案“~14”为估值）+ 25 个 AI 专属消息（自 gin `mall.proto` @ `96c0133` 切出）；消息字段/字段号/RPC 签名逐项程序比对与源一致（0 diff）。生成 Go（protoc 36.2 / 同 CI 插件版本）置于 `api/gen/mall/ai/v1/`；Go 模块在临时沙箱副本 + 本地 replace 下 `go build ./...` 通过（草稿不入 main）。
- **类型盘点（§8 风险实战）**：AI 闭包 28 = 25 AI 专属 + 3 共享（`Empty`、`Campaign`、`PromotionRule`）；反向引用 0；**实测 `CartDraftReply`/`CampaignDraftReply` 是 JSON 字符串回复，不是业务类型复用**（方案 §8 举例不成立，风险实际落点不同）。唯一跨域耦合：`ResumeCampaignDraftRequest` 字段 5/6 内嵌 `Campaign`/`PromotionRule`。
- **草稿处置（待 DRI 裁决，不作正式语义）**：
  - Q1：`Campaign`/`PromotionRule` 保留在 gin api（C-C），C-A 草稿 `import "mall/v1/mall.proto"` 并限定引用 `.mall.v1.*`（选项 A：行为等价、无副本、但 C-A 依赖 gin api 版本）；B=重设计载荷（语义变更，出 P0 行为等价范围）；C=复制业务类型（拒绝，第二权威）；D=将 admin RPC 留 gin（拒绝，服务不完整）。
  - Q2：proto package `mall.v1` → `mall.ai.v1`（gRPC 路径 `/mall.ai.v1.AIService/*`，RPC/消息/字段号不变；P0 双方一起切）。
  - Q3：`Empty` 在 `mall.ai.v1` 本地重声明（wire 等价，消费方重新生成）。
- **当前卡点**：Q1–Q3 需 human（Contract DRI）书面裁决后才进入正式契约 PR 与版本 v1.0.0；P-1 的 `api/v1.0.0` tag 亦待合入。裁决前不启动语义定稿，不用临时补丁绕过。

### 10.5 P0 步骤 2 前置：C-A 消费方影响盘点（只读，2027-01-01）

- 本仓留驻消费面：`internal/services/gateway` 6 文件/24 处、`internal/services/admin` 8 文件/27 处、`internal/platform/bff` 2 文件/7 处引用 C-A 生成类型/客户端；`cmd/ai` 1 处 `RegisterAIServiceServer`（随服务迁 mall-ai）。待迁 `internal/services/ai` 19 文件/189 处。其余业务服务无 AIService 引用。
- 步骤 2 的适配面因此集中在 gateway/admin 的 gRPC 客户端与请求组装 + bff 流事件解析不变（AIChatEvent 字段未变；C-B SSE v2 是阶段 2）；admin 的 Campaign/Resume 请求因 Q1 字段类型来自 gin api（C-C）而成为契约耦合的具体落点。
- 未启动步骤 2：待 P-1 合入打 `api/v1.0.0` 与 DRI 对 Q1–Q3 裁决；Draft Snapshot SHA `2c6fcf0f` 已备登记。

### 10.6 P0 步骤 2 执行记录（2027-01-01，开发验证，非正式版本）

- **分支与绑定**：gin 仓自 `p1-api-module-split` 开出 `p0-ca-draft-integration`，commits `f2e6687`（消费方适配）+ `610c7a7`（gRPC 流 seam 测试）。`go.mod` 本地 `replace` 指向 `../mall-ai/contracts/ai`，该目录 HEAD 为草稿 SHA `2c6fcf0f`（Draft Snapshot）。仅开发验证分支，不合 main，不发布、不部署。
- **改动面**：17 文件。gateway（clients/ai_handlers/cart_draft/preferences）、admin（router/ai_handlers/ai_hitl/ai_ops/ai_quality/ai_rag）、platform/bff（AIEventStream）及其测试，从 gin `mallv1.AIService` 客户端/类型切到 `mall.ai.v1`（aiv1）草稿契约；业务 C-C 类型（Campaign/PromotionRule 等）仍来自 gin api；`AIChatEvent` SSE 字段未动。`internal/services/ai` 与 `cmd/ai` 仍用旧契约（步骤 4 才迁移）。
- **验证（契约层联调，证据级别=测试 server seam）**：`go build ./...`、`go vet ./...`、`go test ./...`、`make test-race`、`make arch fmt-check proto-guard` 均通过；新增 `TestAIChatGatewayToDraftContractGRPCSeam` 用真实 gRPC server 实现 `mall.ai.v1.AIServiceServer.Chat`，验证 gateway SSE 经新完整方法路径 `/mall.ai.v1.AIService/Chat` 端到端可用；既有 admin `TestStartCampaignDraftAdminToGRPCActualSeam` 也跑在新路径。**未做**：真实 AI 服务（旧实现）与新契约的跨进程联调（服务提供方尚未迁移，步骤 4 后补真实联调证据）；未部署、未生产验证。
- **待人类关口**：P-1 合入 + `api/v1.0.0` tag；DRI 对 Q1–Q3 裁决；步骤 2 草稿联调稳定判断与是否进入步骤 3 正式契约 PR。草稿期间若 mall-ai 草稿 SHA 更新，须按 L1.4 SUPERSEDED-COMPATIBLE / INVALIDATED 分级并在本仓分支重绑。

### 10.7 mall-ai L2 起步基线草案（2027-01-01，待人类批准）

- 按 §5“mall-ai 的 L2 起步模板 = 本仓 Constitution v9 / AGENTS v7.2 / spec-guide 按权威稿附录 D 移植，不做逐字复制，按其自身技术栈裁剪”，在 mall-ai 分支 `p0-l2-baseline-draft` commit `c640693` 起草：
  - `.specify/memory/constitution.md` v0.1.0（Proposed）：按 AI 服务/`contracts/ai` 权责裁剪；保留人类批准/高风险独立审查/AC 规则/原生 SDD，新增本仓适配不变量（AI 故障隔离、draft→confirm 写边界、身份/检索内容为数据、C-C 锁定正式版本消费、Redis 键所有权与迁移悬崖、契约版本不可覆盖、Eino/eval 证据）。
  - `AGENTS.md` v0.1.0（Proposed）：角色（Contract DRI/Orchestrator 单写草稿）、SDD 入口、审查/AC/Release 边界、高风险两次独立审查、契约草稿→绑定→正式 tag 工作流、`.tmp` 卫生约定。
  - `docs/guides/spec-guide.md`：按 mall-ai 场景裁剪的原生 SDD 操作指南（domain-canonical + change packet 模型、AC/Tasks/Review 责任、契约/证据边界）。
- **状态**：全部文件显式标注 Proposed，**human 批准前不是生效规则**；Spec Kit 技能/脚本安装随服务代码迁入补齐（指南中已注明）。不属于 P0 契约语义裁决范围，不改变 Q1–Q3 待裁状态。

### 10.8 human 裁决与执行记录（2027-01-01，会话 ask-question 答复）

human 通过 ask-question 答复（D-7 范围外本轮新增裁决，均记录于此）：

| 事项 | 裁决 | 执行结果 |
|---|---|---|
| P-1 合入与 tag | 授权 lead 合入 main 并打本地 tag | gin `p1-api-module-split` fast-forward 合入 main；annotated tag `api/v1.0.0` 指向 `aba23a2`（本地；未推远程，D-7b 本地先行） |
| Q1 共享业务类型 | **B（重设计为 AI 域载荷）**，细化为 **B1** | mall-ai 草稿 `d708b7a4`：定义 `AICampaignDraft`(10 字段)/`AIPromotionRuleDraft`(16 字段)，`ResumeCampaignDraftRequest` 字段 5/6 改为两 AI 域消息；移除 `import mall/v1/mall.proto`；C-A 对 gin api 模块依赖 = 0；旧草稿 `2c6fcf0f` INVALIDATED |
| Q2 proto 包名 | 确认 `mall.ai.v1` | 保持；gRPC 路径 `/mall.ai.v1.AIService/*` |
| Q3 `Empty` | 确认本地重声明 | 保持 `mall.ai.v1.Empty` |
| mall-ai L2 基线 | 批准为正式 v0.1.0 | mall-ai branch `p0-l2-baseline-draft` `c640693` 的 Constitution/AGENTS/spec-guide 去 Proposed，提交 `ce00493` 合入 mall-ai main；生效版本 v0.1.0（记录见 §10.7） |

**Q1-B1 草稿变更证据**（2027-01-01）：
- mall-ai `p0-ca-aiservice-draft` commit `d708b7a4ec9f76fd35aca66183f4de1500fff91d`：重生成 Go（protoc 36.2 / 同 CI 插件版本）；contracts/ai 独立 `go.mod` 仅 require grpc/protobuf（无 gin api）；`go build ./...`/`go vet ./...`/`go mod verify` 通过。
- gin `p0-ca-draft-integration` commit `725718f`：重绑草稿 `d708b7a4`；admin `ai_hitl.go` 将 confirm 请求中的业务 `pb.Campaign`/`pb.PromotionRule` 映射为 AI 域 `AICampaignDraft`/`AIPromotionRuleDraft` 发送 Check/Resume（业务保存仍用 C-C 类型）；新增字段级映射测试；`go build/vet/test ./...`、`make test-race`、`make arch fmt-check proto-guard` 通过。证据级别仍为契约层/测试 server seam，真实 AI 服务未迁移。
- 影响：Q1-B1 属契约语义变更（超出 P0 行为等价范围），按流程已由 Contract DRI 明确裁决；草稿/联调可继续，但正式契约 PR 合入、`contracts/ai/v1.0.0` 发布、服务代码迁移（含 AI 服务适配 B1 + 重测）仍需正式评审与 human 批准。

### 10.9 P0 步骤 3 执行记录（2027-01-01，已合入发 v1.0.0）

- **授权**：human 2027-01-01 ask-question 选择“授权步骤 3；步骤 4 先审后批”。
- **独立审查**：独立上下文 reviewer（`reviewer-ca`，只读）审 `mall-ai` 分支 `p0-ca-aiservice-draft`（a8a7d18 及前序 diff）与源契约/消费方映射；结论 **APPROVE WITH COMMENTS（无 blocker）**：Q1-B1/Q2/Q3 符合、25/25 源 AI 消息字段与 16/16 RPC 签名不变（仅 Resume 字段 5/6 按裁决改型）、新草案消息字段与 AI 内部 `campaignDraft`/`promotionRuleDraft` 字段名/顺序/类型一致（10/16）、生成代码可复现、standalone `go build/vet/test/mod verify/tidy -diff` 通过、无 gin 依赖。仅指出注释“draft”措辞等小项；已在合并前以注释/README 清理提交 `77c653b` 处理（API 语义/生成代码不变）。审查报告存档于 mall-ai `.tmp/review/AI-2A-P0-CA-B1/`（不提交）。
- **正式合并与发布**：`contracts/ai` 最终内容 = 6 文件（`README.md`、`api/proto/mall/ai/v1/ai.proto`、2 个生成 Go、`go.mod`、`go.sum`）；`TYPE-INVENTORY.md` 已按内容边界移除（历史在 git）。`p0-ca-aiservice-draft` 直接合入 main，merge commit `9718b4e`（`--no-ff`；保留 main 已有 L2 基线 `ce00493`）；同窗口打本地 annotated tag `contracts/ai/v1.0.0` @ `9718b4e`。
- **未做/边界**：未推远程（D-7b 本地先行）；未切 gin 消费方 main、未迁移 AI 服务代码/测试——均属步骤 4，待 human 另行批准；真实服务仍未实现 v1.0.0 契约（契约发布≠服务具备能力，L1.5），不得声称端到端完成。C-A 契约版本 v1.0.0；Mall-ai contract package只代表 schema。
- **下一步**：向 human 报告并请求 P0 步骤 4 授权（gin 切正式版/锁依赖/重测后合 main；mall-ai 行为等价迁移 AI 服务与测试并适配 Q1-B1；此步骤含迁移/跨仓状态机高风险，需独立审查与真实联调证据）。

### 10.10 P0 步骤 4 执行记录、独立审查与 D4 批准（2027-01-01）

**授权**：human 通过 ask-question 批准“P0 步骤 4 全段”（gin 切正式版合 main + mall-ai 迁入 AI 服务/测试/eval/canonical 并适配 B1），随后又明确批准 mall-ai 迁移分支合入 main，并以 **基线 Owner** 身份批准 D4 分支合入 gin main。

**交付提交**
- gin main（HEAD `f2fd783`，本地 ahead origin，未推送）：`c95644b` 消费方锁定 `contracts/ai v1.0.0`、移除 mall-ai replace；`0a1d3c5` 规格迁出+指针行；`2bbcbed` gin 移除 AI 服务/eval/mesh 脚本与依赖；`55570c0` compose AI build context→`../../../mall-ai`；`1eb34cf` 修复迁出后断链；`4d35610` k8s images/import 纳入 ai、run-service 接受 ai；`c27e853` D4 feature：`mall.proto` 移除旧 `service AIService` 与 25 个 AI-only 消息（保留 `Empty`/`Campaign`/`PromotionRule`）并重生成 `api/gen`；`f2fd783` D4 baseline：`mall.proto.baseline.json` 独立提交，1026→978 条。
- mall-ai main（HEAD `c3d5df9`，本地）：`ee366cc` 迁入 `internal/services/ai`、`cmd/ai`+3 eval、platform 依赖子集、eval YAML、Makefile/dev-env/tmp-check、go.mod 切正式依赖（gin api/contracts-ai 均 v1.0.0、无 replace）并适配 B1 HITL；`f4f545d` 迁入 SPEC-0006..0011/0032/0038、specs/README、ADR 索引回链/指针、docs 指针；`fc0e7d8` 配置面/Redis 键所有权文档 + check-ai-mesh 脚本；`69399ab` Dockerfile+image 目标；`c3d5df9` 文档状态/ADR 指针目录整理（`docs/adr/gin/` 保留 gin 编号，本仓 ADR 从 0001 独立编号）。
- 契约 tag 仍为 `contracts/ai/v1.0.0` @ `9718b4e`；gin api tag `api/v1.0.0` @ `aba23a2`（tag 内容未改）。

**独立审查**（reviewer-migration，只读子上下文）：**APPROVE WITH COMMENTS**；无代码/哈希/依赖/规格迁移 blocker。核验：
- 67/67 gin AI 文件已迁入 mall-ai（56 service 文件 + 4 cmd + 4 eval YAML + mesh script）；归一化 import 后 64 个字节一致，仅 3 个预期差异（HITL `requestDraftHash` 签名、HITL 测试 fixture 类型、mesh 脚本 proto 路径）。30 个 platform 拷贝文件仅 import 顺序差异；eval YAML 字节一致；gin 无 AI 源码残留。
- B1 映射/hash 语义无漂移：`aiv1.AICampaignDraft`/`AIPromotionRuleDraft` 10/16 字段经 getter 进入原内部结构；admin 映射全部字段；`hashDraftBinding` 未变。
- 规格：24 个迁出 spec 文件与 gin 源字节一致；gin 留存 3 行指针；mall-ai links 0 broken；reviewer 指出的 gin 新增断链已由 `1eb34cf` 修复。
- 测试（reviewer + lead）：mall-ai `make verify` OK；真实 Redis Stack `TEST_REDIS_ADDR=127.0.0.1:16379 go test ./internal/services/ai`：**96 PASS / 0 SKIP**（HITL Redis 状态机、turn/action、preferences、RAG follower/lease/search、usage）；`go test -race`、`make build` 通过；gin `make verify`（fmt-check/vet/test/test-race/build/arch/dtm-contract/migrations-check/proto-guard/api-check/tmp-check）在 `f2fd783` 通过。
- **真实跨进程 seam（补充证据）**：构建 mall-ai `cmd/ai` 二进制（`AI_PROVIDER=mock`、真实 Redis Stack 16379、gRPC 19011），用 gin 真实网关/admin HTTP handler（临时 scratch 测试，不提交）验证：gateway preferences PUT→GET→DELETE→GET（经真实 aiv1 gRPC 到 mall-ai 进程读写 Redis）全部 200；admin `/ai/feedback/summary` 200 返回 7 日桶。证据：`.tmp/review/AI-2A-P0/CROSSPROCESS-E2E.md`。覆盖级别：真实跨进程契约 seam；**非全业务栈 live/E2E**（未起 catalog/order/promotion 等下游，mock provider，非生产）。
- 审查指出的非 blocker 已修：gin 断链、mall-ai stale README/AGENTS/contracts README、ADR 编号冲突（改为 docs/adr/gin/ 回链 + 本仓 0001 起）、k8s image build/import 与 run-service ai。
- **D4 审批留痕**：human 2027-01-01 ask-question 选择“作为基线 Owner 批准合入”；feature 与 baseline 为独立提交（`c27e853` / `f2fd783`），未夹带；`make proto-guard` OK（978 条）。旧 `mall.v1.AIService` 从 gin api 模块 main 树移除；历史 tag `api/v1.0.0` 保持不变。

**P0 第一圈闭环结论（本地/非生产）**
- P-0（中心治理仓）、P-1（api/ 独立 module + 本地 tag `api/v1.0.0`）、P0（mall-ai 建仓、C-A 草稿→Draft 联调→INVALIDATED 重绑→正式 v1.0.0、gin 锁版重测合 main、AI 服务/测试/eval/canonical 行为等价搬迁、D4 基线独立提交）在本地工作区完成；双目标仅完成载体/机制闭环，**AI Runtime v2 行为重构（阶段 1–6 / SPEC-0040+）尚未开始**。

**明确限制/未覆盖（不得声称已满足）**
1. **远程推送（2027-01-01 已执行，SSH）**：mall-ai `origin/main` `c0a717e`（与 GitHub 初始 LICENSE 提交合并）且 tag `contracts/ai/v1.0.0` 已推；mall-governance `origin/main` `62083dd`（含初始 LICENSE）已推；gin `origin/main` `f2fd783` 已在远端，tag `api/v1.0.0` 已推。依赖模块现已可从远端仓库解析；**未做**：干净 clone/CI/Docker 重验，以及移除 gin `replace api => ./api`（需先决定 D4 后 api module 版本 tag，见下条）。
2. **D4 后 gin api module 版本**：tag `api/v1.0.0` 仍含旧 AIService，而 main 已移除（对旧 AIService 消费者是 breaking）。是否发新 tag / 版本号（含是否调整 gin 对 api module 的 require）由 Release Owner 在推送前决定；本轮未自定。
3. **镜像/k8s 未实测**：mall-ai Dockerfile 新增、gin compose build context 与 Makefile k8s-images/import 已适配，但未实际执行 Docker build/k8s import；需远程可达后验证。
4. **全业务栈/真实模型未验证**：未启动 MySQL/catalog/order/promotion 等完整栈；真实跨进程只覆盖 preferences/feedback summary；真实模型 eval/UAT 未跑（mock 模式）；生产放量类门禁按 §1 N/A。
5. **流程限制**：步骤 4 属迁移/状态机高风险，独立**实施后**代码/测试审查已完成；未单独记录实施前独立预审（human 以步骤 4 全段授权直接推进；按 L2 属应留意的过程缺口，如需补齐可另做 pre-review，但不改变本次已执行测试事实）。
6. **后续**：SPEC-0039 supersede 仍挂 §12-2；`ai-runtime` canonical/SPEC-0040+ 未起；规则可锁定分发、远程推送后 CI/镜像验证、k8s/UAT 验证待后续；本文件 §6 出口总结最终一页待 P1+ 或试点收尾时补齐（未发生项按 N/A 记录）。

### 10.11 D4 后 gin api module 版本决策与执行（2027-01-01，human Release Owner）

- **决策**：human 通过 ask-question 选择 **按 semver 发 `api/v2.0.0`（module path 加 `/v2`）**；接受 module path/导入更新及 gin/mall-ai 同步切换，不移动已发布的 `api/v1.0.0` tag。
- **执行**：
  - gin 分支 `d4-api-v2` 合入 main：`08cc99d` 将 `api/go.mod` module path 改为 `github.com/lWoHvYe/gin-kratos-gorm/api/v2`、3 个 proto 的 `go_package` 改为 `/api/v2/gen/...`、重生成 `api/gen`、gin 全量 Go import 与 `go.mod` 切到 `api/v2 v2.0.0`；`8465348` 移除 `replace .../api/v2 => ./api`，`go.mod/go.sum` 锁远端正式模块。
  - 按 Go 嵌套 module 规则（module 目录 `api/`、pathMajor `/v2`）打 annotated tag `api/v2.0.0` @ `08cc99d` 并推送；`api/v1.0.0` 保持不可变。
  - mall-ai 分支 `d4-api-v2` → main `b16edc3`：业务 C-C 导入切 `.../api/v2/gen/mall/v1`，`go.mod/go.sum` 锁 `gin api/v2 v2.0.0`（无 replace）；文档同步远程推送状态。
  - 远端解析验证：`go mod download github.com/lWoHvYe/gin-kratos-gorm/api/v2@v2.0.0` 成功（proxy）；gin 在无 replace 状态下 build/vet/test/test-race/arch/fmt-check/proto-guard/api-check 通过；mall-ai `make verify` 通过（本地 cache）。
- **未覆盖**：未在全新干净 clone/CI/Docker 环境重跑（本机 cache 与网络条件）；镜像构建仍未实测；其余 P0/阶段后续不变。

### 10.12 提案 §12 决定 1–6 的人类裁决与下一步启动（2027-01-01）

human 通过 ask-question 逐项裁决（不捆绑）：
1. **§12-1 重做授权 ADR**：✅ 批准（框架能力验证目标、整层重写/直接切换授权、提案 §2 不变量清单确认）。
2. **§12-2 SPEC-0039/ADR-0056 supersede**：✅ 批准按 §7a 完整包执行（含 AI-CSB-01..06 逐条映射、SPEC-0007 §4.1/§9 同步、索引与悬崖等效披露）。
3. **§12-3 Phase 10 证据门改写**：✅ 批准（矩阵+评测证据齐备才可生产启用 multi-agent/路由；检查人/门=矩阵评审、Release record）。
4. **§12-4 AI-READY-UAT-01 口径**：✅ 选 **A**（维持 live 为 known limitation，不阻断 v2 各阶段 Release；非生产试点）。
5. **§12-5 C8/D6 RAG 管线**：✅ 选 **做**（RAG 管线迁移纳入 v2 范围；按提案 §6 排期为独立阶段 6 `AI-RAG-PIPELINE-01`，不混入 SPEC-0040 阶段 1；仍需后续阶段专项 spec/AC/验证）。
6. **§12-6 §9 known gaps 债务规则**：✅ 批准（每条过期 gap 由阶段对应 change 判继承/关闭/顺延；未判定不得开始对应阶段 plan；汇总 open-work 快照）。

**启动**：按提案 §12 末句与试点 §9.4，下一步在 mall-ai `specs/` 启动 **SPEC-0040 / AI-RUNTIME-V2-01（阶段 1）** 的原生 Spec Kit 流程（specify → clarify → plan → checklist → tasks → analyze → implement → converge）；本文件作为输入。阶段 1 范围按提案 §6：Eino v0.9.x 升级（含破坏面改造）+ runtime 包与中性契约类型 v0 + 验证基建；**不改对外行为**；RAG 管线属阶段 6 不纳入本阶段实现。后续高风险门/独立审查/人类批准按各仓规则执行。

### 10.13 SPEC-0040 / AI-RUNTIME-V2-01 阶段 1 实现、审查、人类合门与 Release（2027-01-01）

**执行结果**
- 按 L2 原生流程完成 SPEC-0040 的 clarify/plan/checklist/tasks/analyze/implement/converge（2 轮收敛），实现 Eino v0.9.24 升级、`internal/ai/runtime` 单一边界与中性词汇表 v0、harness-only YAML 场景 mock、无网络 conformance、能力矩阵 v0、§7a 治理与阶段 1 继承 gap 验证；未改 C-A/C-B、SSE、proto/schema、Redis 键/TTL 或 RAG 运行行为。
- mall-ai：分支 `0040-ai-runtime-v2` @ `6cd9a1b` 合入 main merge `d2dbf53`；SPEC-0040 v1.0.0 Release `AI-RUNTIME-V2-01-R1`（Release record 在 `mall-ai/specs/0040-ai-runtime-v2/spec.md`）。gin：分支 `0040-spec0039-supersede-pointers` @ `2923f03d` 合入 main merge `19c82d91`（docs-only 指针；SPEC-0039 stopped / ADR-0056 历史，mall-ai ADR-0002 supersede）。
- 新增 mall-ai ADR-0001（重做授权）、ADR-0002（SPEC-0039/ADR-0056 supersede）、ADR-0003（Phase 10 证据门）；`ai-runtime` canonical v0 登记 `specs/README.md`；SPEC-0006 v1.2.1 / SPEC-0007 v1.2.2 / SPEC-0009 v1.0.1 关闭阶段 1 继承的 6 个 known gap。

**验证与审查**
- `make verify`、`make runtime-conformance`、race、真实 Redis Stack 套件、gap 定向 Redis 测试、真实 gRPC（bufconn Chat 流 + SearchKnowledge）均通过；gin BFF `TestAIChatMapsAIStreamUnavailable` 通过。
- 独立代码/测试审查（reviewer-0040，独立上下文；implementation APPROVE WITH COMMENTS；delta review 无技术 blocker）和独立 retrospective design review（reviewer-0040-design，独立上下文；ACCEPT WITH COMMENTS，findings 已修复）已记录在 mall-ai `.tmp/review/AI-RUNTIME-V2-01/`（不提交）；reviewer-owned checklist 18/18 已补记（retrospective）。
- human 2027-01-01 通过 ask-question 明确：批准两仓合入；授权作者记录其 Release 批准；豁免缺失的实施前独立设计审查并接受 retrospective review；关闭全部 6 个继承 known gaps。Release record 据此记录，非作者自批。

**披露的限制（不得声称已验证）**
- fixture 录制/replay 由 clarify C 豁免；真实 provider live 未运行（§12-4 A known limitation）；eino v0.9.24 + eino-ext/openai v0.1.13 为 MVS 组合、上游版本错配，真实 provider 行为未验证。
- 真实集群排空/原子换版/整版本回滚演练 N/A（无可用非生产集群；runbook §4 记录）；HITL 旧 checkpoint 未回放（仅损坏字节 fail-closed）；会话兼容为格式级；`AgenticMessage`、`WrapModel`/checkpoint 工具列表继承未验证；部分中性词汇表字段为后续阶段保留。
- 本次无 C-A/C-B 版本变更、无 git tag（Release 以 SPEC Release record 记录；human 未指定 tag）。

**后续**
- 阶段 2–6 各自走原生 Spec Kit/人类门；RAG 管线迁移仍在阶段 6 `AI-RAG-PIPELINE-01`；阶段 1 顺延的 known gaps 保持 open-work 快照中的 owner/expiry。T037 的 `.tmp/review` 清理在 Release 后按 AGENTS 执行。
- **收尾**：T037 已执行——mall-ai `.tmp/review/AI-RUNTIME-V2-01/` 在 Release 后按 AGENTS 清理，任务全部勾选；关键证据与限制保存在 SPEC-0040 Release record 与本记录。

### 10.14 阶段 1 后工作区协作准备（2027-01-01，human 指示）

human 2027-01-01 指示：开始阶段 2 前先处理准备工作及遗漏项。本次只做协作/记录准备，未启动阶段 2 的 Spec、分支或实现。

- **工作区 `AGENTS.md`**：主工作目录新增本地 `ai-2a/AGENTS.md`，定义仓职责/权威、跨仓独立合入/人类门/证据规则、subagent 默认分工与 handoff、跨仓流程。核心调整：多仓变更中各涉及写入的仓默认由该仓 subagent 承担（主战场亦然），lead 保留跨仓裁决、任务拆分、集成验证、最终 diff/测试复核与人类门，不再默认包揽全部实现。该文件为工作区本地配置，不在任何 git 仓；本记录作为采用留痕。
- **治理仓自身规则**：新增 `mall-governance/AGENTS.md`（只记录/不写正文、human 门、append-only、governance subagent 边界、guard 检查）。
- **过期事实修正**：`README.md` 修正“尚无远端/ mall-ai 待建”的旧描述（远端已建立并推送；mall-ai 已 Release 阶段 1；分支保护/必需审查未在本工作区验证）；`governance/ownership-matrix.md` 更新 C-A/C-C 当前状态与各仓 AGENTS 版本引用。
- **卫生**：`git worktree prune` 清理 gin 的 3 个指向已不存在路径的陈旧 worktree 元数据。历史 `.tmp/review`（如 AI-2A-P1 scratch）不是阶段 1 证据，未自动删除；阶段 1 的 `.tmp/review/AI-RUNTIME-V2-01/` 已按 AGENTS 清理。历史证据需由对应 change 所有者确认后清理。
- **检查**：`bash scripts/check.sh`、`git diff --check` 通过；治理仓记录提交并推送。
- **补记（2027-01-01）**：进一步清理 gin `.tmp/review/AI-2A-P1/scratch`（旧 detached worktree 与 tag-test bare repo，共约 116M；worktree 状态干净、日志保留），仅保留该目录下的 P1 验证日志；其他历史 `.tmp/review` 目录（AI-2A-P0、AI-RUNTIME-V2-DESIGN 等）不是阶段 1 产物，未自动删除，待对应 change 所有者确认。
- **补记更正（2027-01-01）**：上条“共约 116M”为重复计数误记；清理前 `AI-2A-P1` 目录实际约 66M（detached worktree 约 16M + tagtest bare repo 约 50M），两者已移除，P1 日志保留；其他历史 review 目录未动。

### 10.15 Subagent 使用策略更正（2027-01-01，human 反馈）

human 2027-01-01 指出：之前“多仓写工作默认各仓 subagent、主战场亦然”的做法可能把 lead 变成纯调度器，并退回昂贵低效的常设多角色（六角色）模式；应参考主流社区经验，让 lead 继续做真正需要连续上下文的工作，只对适合隔离/独立的部分使用 subagent。

**更正 §10.14 的默认分工表述**（历史记录保留，按此更正执行）：
- **默认由 lead 直接工作**。主战场实现、调试、跨文件/跨接口演进、需要频繁读人类反馈的决策，以及最终 diff/验证/人类门仍由 lead 负责。lead 不再默认只做“协调/小修正”。
- **subagent 只用于**：
  1. 独立 code/test review、design review（必须换上下文，不审自己）；
  2. 高输出的只读调查/验证（baseline、全仓检索、契约盘点、测试/日志分析等），只返回摘要；
  3. 真正独立、边界冻结、低耦合、自包含的文档/记录小任务（可选；委派成本高于直接做时由 lead 做）。
- **写入默认保持单线程**，避免多个上下文各自做隐含接口/风格决策；不为了“多仓”常设每个仓/每个阶段一个角色，不采用未经 human 明确要求的六角色/多角色流水线。
- 具体落点：工作区本地 `ai-2a/AGENTS.md` §2/§3 与 `mall-governance/AGENTS.md` §4 已更新（均不在阶段 2 Spec/实现内）。

**社区依据**（2027-01-01 检索）：Cognition [Multi-Agents: What's Actually Working](https://cognition.com/blog/multi-agents-working) 认为可用形态是“额外 agent 贡献判断/调查，写入保持单线程”，并行 agent 会各自做隐含风格与边界决策；Claude Code [subagents 文档](https://code.claude.com/docs/zh-CN/sub-agents) 将高输出上下文隔离和并行只读研究列为最有效的用途，并提醒每个 subagent 都消耗独立 token/上下文。由此本次调整以“lead 直接工作 + 选择性独立审查/只读调查”为准。

阶段 2 仍未启动；本更正只涉及协作与记录规则。

### 10.16 工作区路由：单仓任务在单仓工作区执行（2027-01-01，human 反馈）

human 2027-01-01 提出：非跨仓部分，可以直接打开对应仓工作区让 agent 在该工作区完成，可能比统一在根工作区编排更好。采用该方向：

- **任务路由**：单仓内可完成的 Spec/plan/tasks、实现、测试、canonical/文档、repo-local Release record，直接在对应仓工作区会话按该仓 AGENTS 执行；不进入根工作区的跨仓流程，也不需要为它开 subagent 角色。根工作区只作为真正跨仓的控制面。
- **真正跨仓的判定**（至少一项）：契约/接口变更及消费方适配（C-A/C-B/C-C、proto/OpenAPI/事件 Schema、消费方锁版/BFF/frontend）；端到端行为需要多个仓协同；canonical/ADR/所有权/阶段裁决改变多仓权威或指针；跨仓 Release/验证顺序/兼容/回滚矩阵；跨仓范围/分工/ownership 的人类裁决。
- **执行保持单仓**：即使决定跨仓，冻结决定后，gin 锁版/指针等执行任务可在 gin 工作区完成，root 只给 cross-repo brief（change_id、决定来源、契约版本、允许路径、验收、测试、证据、是否 commit/push）。root 不把日常实现包装成各仓“角色”。
- **落点**：工作区本地 `ai-2a/AGENTS.md` 新增 §0.1/§0.2 任务路由与 brief 规则；§3 明确只适用于真正跨仓任务。阶段 2 仍未启动；无产品代码变更。

### 10.17 阶段 2（AI-STREAM-V2-01）作为工作区协作模式试点（待启动）

human 2027-01-01 指示：阶段 2 作为本次多仓/单仓/协作模式讨论后的试点。阶段 2 按提案是真跨仓（C-B/SSE 事件协议 v2、mall-ai runtime 与 gin BFF/frontend 消费、canonical/SPEC supersession、human gate），但执行按 §10.15–10.16 的方式：**根工作区做跨仓控制，仓库工作区做主要实现，lead 直接工作，subagent 选择性使用**。阶段 1 只产生跨仓治理指针，不把它当作本协作模式试点证据。

- **阶段 2 根工作区**：clarify/human 决定、C-B 事件协议 v2 与 supersession 范围、跨仓契约版本/依赖顺序/兼容与回滚、跨仓验证责任、cross-repo brief、最终集成复核与人类门；不代做各仓全部实现，也不设常驻角色。
- **mall-ai 工作区**：C-B 契约/runtime、真流式、事件 v2 规范化、默认 mock 剧本替换（AC-AIP-02 行为变更）、SPEC-0007/0009 等 canonical/change packet、测试/证据；lead 直接连续工作。
- **gin 工作区**：C-B v2 消费适配、gateway/admin BFF、storefront/admin-web 解析、SPEC-0021/0022 等同步、消费方测试；在冻结的契约版本和 brief 下执行。
- **mall-governance**：只记录人类裁决、阶段状态与结论，不写产品实现或第二份行为权威。

**试点假设**（待阶段 2 验证，不在启动前宣称成立）：
1. 单仓工作区连续执行 + 根控制面 brief，能在保持跨仓兼容性的同时降低与阶段 1 类似的无效角色/上下文开销；
2. lead 直接做主要实现、独立审查换上下文，比常设多角色流水线更可靠、更经济；
3. 冻结契约/版本 + cross-repo brief 足以防止单仓会话丢失跨仓上下文或自行扩权。

**最小观察项**（不新增重型台账；由阶段 2 Review/Tasks/证据按需记录）：
- cross-repo brief 是否完整、是否发生过接口假设冲突/返工；
- 跨仓兼容性问题是否被契约/消费方测试或独立审查捕获；
- 实施前后独立审查的 findings（尤其跨仓/契约/前端解析）；
- 人类介入点、agent/subagent/上下文切换数量及可观察的成本/时间；
- 是否出现重复实现、上下文丢失、未授权跨仓修改或固定角色扩张。

**决策与护栏**：阶段 2 出口（或 human 指定检查点）由 human 评估是否继续/调整该协作模式；成功标准不等于“agent 更少”，仍是阶段 2 的 Spec/AC、高风险预审/代码审查、真实契约兼容与 human 门全部满足。试点不降低任何门，不启动六角色/常驻多角色流水线，不同一 repo/worktree 并发写；在 human 结论前不推广为组织制度。**当前状态：尚未启动阶段 2（无分支/Spec/实现）。**

### 10.18 阶段 2 前治理文件对齐（2027-01-01）

按 human 指示检查各仓治理文件是否与阶段 1 Release、工作区路由和阶段 2 试点一致，发现并修正的偏差：

- **mall-ai**：`AGENTS.md` 升至 v0.1.1，补齐 `ai-runtime`/SPEC-0040 Release 状态，新增单仓默认/lead 直接工作/选择性 subagent/跨仓升级与 brief 规则；角色表明确为职责帽非凡设角色；`README.md` 的“ai-runtime 尚未建立/P0 状态”更新为阶段 1 Released；L2 基线版本引用同步。commit `8968e12`。
- **gin-kratos-gorm**：`AGENTS.md` 升至 v7.3.1，明确 AI 域 canonical 与 C-A/C-B 权威在 mall-ai，本仓只负责 C-C/API/BFF/frontend 及历史指针；`docs/ownership.md` 重写，移除旧的 platform owner/main agent + service agents 静态角色分工，改为路径 ownership、单 writer/integrator、选择性 subagent 与 C-A/C-B 跨仓边界；`specs/README.md` 同步 AI canonical 指针版本并登记 `ai-runtime` 指针。commit `bd724d0d`。
- **mall-governance / 工作区**：ownership matrix 标记 C-B 阶段 2 为协作试点且尚未启动，Stage 1 head 改为“Release 时”快照，当前 AGENTS 版本同步；工作区本地 `AGENTS.md` 已补任务路由、cross-repo brief、路由默认非禁令、当前偏单仓事实与阶段 2 试点；本文件 §10.17 记录试点假设/观察项/退出护栏。治理 commit `e52ceb2`（本记录另提交）。
- **验证**：mall-ai `make verify` PASS；mall-ai/gin/governance Markdown 相对链接 0 broken；gin `governance_check.py --base origin/main` PASS（2 条历史迁移 WARN）；`scripts/check.sh` OK；`git diff --check` OK。
- 本次只改治理/说明文档与本机工作区 AGENTS，无产品行为或阶段 2 分支；阶段 2 仍待 human 启动。

### 10.19 Senior 复审与协作规则权威化（2027-01-01，human 批准）

human 2027-01-01 要求以 Senior 视角系统复审治理文件与多工作模式协调，并批准四项执行 + 一项裁决：

**新增权威 live 文档**：`governance/ai-2a-workspace-collaboration.md`（状态 pilot）成为工作区协作规则的权威版本，蒸馏并取代分散规则副本，覆盖：仓定位表、任务路由（单仓默认/跨仓判据/路由非禁令）、跨仓 brief（**必须持久化**到 owning 仓 change packet 的 cross-repo coordination 或 PR；多权威点行为变更须列同步清单与合入顺序）、多会话并发协调（写所有权交接声明、写前 `git status` 检查、别仓状态现查远端、冲突停手上报、回报格式）、易变事实入档纪律（只写标注时点的不可变快照+指针；AGENTS 版本引用不锁号）、subagent 选择性政策与角色帽重申、底线与阶段 2 试点状态。

**派生副本调整**：
- 根目录 `AGENTS.md` 降级为**入口指针（非权威，仓外本地文件）**，规则细节指向 live 文档；`mall-governance/AGENTS.md` 头部同步权威指向。
- **mall-ai**：AGENTS v0.1.2——§0.1 补并发/写所有权、brief 持久化、多权威点同步要求并指向 live 文档；§7 按 human 裁决**移除 `.tmp` 顶层白名单**（对齐 gin v7.3.0，理由：gitignored 本地状态不应阻断构建/提交），Makefile 移除 `tmp-check` 目标与 build/test/vet/verify 依赖，删除 `scripts/check-tmp-layout.sh`；SPEC-0040 quickstart/plan 的 verify 口径注记同步（历史 Release 记录中的 tmp-check 保留为当时事实）。
- **gin**：AGENTS v7.3.2——§0.1 指向 live 文档并补 SSE 多权威点（SPEC-0007 + contracts/ai + SPEC-0021/0022）同步清单与顺序、brief 持久化、并发协调要点；`docs/ownership.md` 维持重写后的路径 ownership。
- **ownership matrix**：登记 live 文档指针；各仓 AGENTS/Constitution 版本引用改为“以各仓文件头为准”。

**标记未顺手改的项（决策记录）**：
1. mall-ai 宪法 AI-4 示例 `api/v1.0.0` 已过时（现状 `api/v2.0.0` 权威）——宪法修订须 human 批准，留待下一次宪法修订或首个触碰 AI-4 的 change 一并处理，不单独静默改。
2. gin `specs/README.md` 内部 seckill 版本自相矛盾（头部 v1.5.0 vs 模块表行 v1.3.0，先期存在）——属 gin 纯文档债，在 gin 工作区按其“纯文档直接改”通道处理，本记录只标记。
3. SPEC-0038 Release record 中 `make tmp-check OK` 行为历史事实，保留不改。

**检查**：mall-ai `make verify`（移除 tmp-check 后）PASS、仓内相对链接 0 broken；gin `governance_check --base origin/main` PASS（2 历史迁移 WARN）；`scripts/check.sh` OK；各仓 `git diff --check` OK。阶段 2 仍未启动；本节只涉及治理/文档/构建辅助目标调整，无产品行为变更。

### 10.20 多仓核心问题的机制化修正 + 阶段 2 机制交付清单（2027-01-01，human 批准三项）

human 2027-01-01 复审指出：多仓是必然，但方案不应把注意力全押在跨仓协调上，且现有方案未必完全合理。对照主流实践（CDC 契约测试=“polyrepo 跨仓边界的编译期类型检查”、Expand-Migrate-Contract、版本化+发布顺序、meta-repo 轻量工作区）自查出三处失衡，全部批准修正：

1. **跨仓分级（live 文档 §2.1）**：L-A 接口/行为耦合（另一仓必须跟进）→ 完整控制面流程；L-B 指针/文档同步 → 各仓纯文档通道，一行交叉引用，不进控制面、不需要 brief；L-C 只读引用 → 零流程。判据问题（§2 五条）与重量级问题解耦，防止廉价工作仪式化。
2. **机制优先（live 文档 §3 + 两仓 §0.1 摘要）**：L-A 的兼容安全由机制承接——contracts schema、scenarios/CDC、Draft SHA 绑定登记、`cross-check` 锁版一致性、各仓既有 gate；brief 承重收敛为冻结版本+合入顺序+多权威点同步清单。文字协议只补机制盖不到的部分。
3. **契约切片分解（live 文档 §2.2）**：L-A 阶段先切薄契约切片（契约本体、版本发布、消费锁版重测）进控制面，其余实现按单仓切片在各仓工作区常规执行；root 不按整个阶段接管。
4. **阶段 2 机制交付清单**（写入本记录，供阶段 2 tasks 引用；非本次执行）：
   - `contracts/ai/` C-B v2 事件 schema 本体（事件集 `delta|tool_call|tool_result|interrupt|draft|attribution|usage|done|error` + turn_id，提案 D2），随契约工作流 §5 草稿→正式→tag；
   - **scenarios/CDC**：事件场景文件按 canonical AC/supersession ID 可追溯（契约工作流 §5.6“阶段 2 起”兑现），provider（mall-ai conformance/集成）与 consumer（gin BFF 解析/前端事件处理）双侧使用；零基础设施文件形态即可（不引 broker）；
   - **Draft SHA 绑定登记**：contracts/ai 草稿在消费方分支登记绑定 SHA，重绑/作废按 L1.4/L1.5 通知，形成可检查记录；
   - **`cross-check` 目标**：mall-ai 与 gin 各加最小脚本/Make 目标，断言消费方 `go.mod`/绑定记录的 contracts/ai、api 版本 == 发布方实际 tag，纳入 `make verify` 或独立目标（阶段 2 定）；
   - **EMC 声明**：本项目阶段 2–5 依 human 批准走"直接切换 + 整版本回滚"（提案 §6），Expand-Migrate-Contract 记 **N/A + 理由**（单团队、WIP=1 串行、排空窗口）；该决策的代价由上述机制门补偿——这正是 CDC/cross-check 必须在本阶段落地而非停留在设计的原因。
5. 落点同步：live 文档 §2.1/§2.2/§3/§8、根入口摘要、mall-ai/gin §0.1 各加一条"机制优先与分级"。派生摘要同步不改版本号（无版本锁引用，权威在 live 文档）。

检查随提交记录。阶段 2 仍未启动；本节是它的机制前提清单，不是实现。

### 10.21 多仓拆分复审、C-B 演进纪律与机制门最小化（2027-01-01，human 批准三项+最小化指示）

human 2027-01-01 提出复审框架："多仓必然跨仓；定好契约各自实现；若两仓结合过紧、反复联改，是拆分问题"，并批准三项落地修正 + 一条裁剪指示（机械检查按必要最小集，正如 AGENTS.md 不必收录所有内容）。

**拆分合理性结论（维持三仓，不重切）**：实测耦合面全部契约化——C-A：`contracts/ai v1.0.0`，proto 零 import 业务类型，Q1-B1 把草案消息隔离为 AI 域 typed 消息（BFF 负责映射）；C-C：gin `api/v2 v2.0.0`，mall-ai 仅 8 个非测试文件消费；C-D：事件权威留 gin，订阅方迁移；状态：`ai:*` Redis 键全归 mall-ai，业务库零直写（draft→confirm→BFF RPC）。阶段 1 即该模式的实证（16 commits mall-ai / gin 仅 docs-only 指针）。提案六阶段中真跨仓仅阶段 2。无共享代码路径、每仓独立发布/回滚面成立。

**判据精化（采纳 human 启发式并加限定）**：反复发生**破坏性联改**＝边界切穿能力，该重切；反复发生**增量演进**＝seam 正常的信号。触发重切的预设条件：在落实 C-B 增量版本化 + 双侧 CDC 之后，若某类改动**仍**要求两仓同窗口破坏性联改、且连续两个阶段如此——届时重评（候选方向如 BFF 事件转发薄层化），当前证据不支持提前跳步。

**C-B v2 设计强制项（进阶段 2 Spec/tasks，非本记录执行）**：事件集只增不改语义（breaking 走 major + 双仓 human 门）；消费方**未知事件降级策略**（跳过+告警、不断流）写入 SPEC-0007/SPEC-0021 clarify；minor bump 消费方可选跟进；scenarios 双侧（mall-ai provider、gin consumer）以 C-B schema 文件为源。该纪律是"直接切换 + EMC N/A"决策的代价补偿——切换越激进，契约越必须可增量演进。

**机制门最小集（按人类指示裁剪 §10.20 第 4 条）**：
1. **必要**：pre-main 草稿/预发布 guard——两仓 go.mod 中 `contracts/ai`、gin `api` 若出现 pseudo/pre-release 即 verify 失败（L1.5 红线，~10 行脚本）；
2. **必要**：scenarios/CDC 双侧（上条）——替代 EMC 的核心机制门；
3. **必要（并入既有流程）**：Draft SHA 绑定登记 + 作废通知，登记文件机器可读即可，零新基础设施；
4. **降级为可选/延后**：独立 `cross-check` 版本一致性脚本——go build 锁版 + 既有 proto-guard/api-check/conformance + CDC 已覆盖多数漂移；仅当绑定登记/CDC 实际漏过案例后再上，不预设实现。（§10.20 原第 4 项以本条为准；历史条目不改写。）
5. 原则入 live 文档 §3"机制门最小化"：机械检查按**实际发生过的失效模式**增，按完备性堆砌本身是治理债。

**跨仓 ADR 归属判据**（已入 `AGENTS.md` §1）：改协作机制/权威分布/角色权责 → 本仓 `adr/`；owner 域技术选型/契约语义/Release → owner 仓 register；拿不准问 human，不双写。

**边界健康观察项（补充 §10.17）**：每阶段出口在 pilot 记录一行——L-A 跨仓变更数、additive/breaking 比、CDC/guard 拦截数、重绑频率；这是日后用数据而非感觉回答"两仓是否过紧"的依据。

阶段 2 仍未启动；本记录是拆分复审结论与它的机制前提，未改产品代码。

### 10.22 阶段 2（AI-STREAM-V2-01）Release 出口记录 + 协作模式试点评估（2027-01-01）

**结果**：阶段 2 完成并 Release `AI-STREAM-V2-01-R1`（human 2027-01-01，T032 会话授权记录）。
- mall-ai：契约 PR main `19c4017`+tag **`contracts/ai v1.1.0`**；服务 PR main `3b7cab4`（SPEC-0041 Released 1.1.0 + Release record；canonical 回写 SPEC-0007 v1.3.0/§4.3 AI-ST-01..03、SPEC-0009 v1.1.0/AC-AIP-07、SPEC-0040 v1.0.1 harness-only 退役注记、ADR-0004 Accepted）。
- gin：consumer PR main `7918738d`（SPEC-0042 approved 1.0.0 + consumer Release record；SPEC-0021 v1.3.0 §5.1 SSE2-AC-01..12、SPEC-0022 v1.1.0 A10；正式 tag 换绑+`--require-tag` PASS，make verify main 全绿）。
- Q 链：Q1 基线定数（74/76/0.2→50/80/5，出口实测 TTFB p50 12.2–12.5ms **-83%**）、Q2 fake 端点 fixture、Q3 v1.1.0 minor、Q4 9 类词汇/interrupt 保留、Q5 场景驱动默认 mock、Q6 #1 关闭、Q7 `payload_json` additive（PRE-REVIEW BL-1 引出）。
- 门链实录：SPEC/ADR 批准（T009）→ C-B 冻结 `e52bc1c`（T011）→ 两仓并行（Phase 4/5）→ T029 联合复核 → 独立 CODE-REVIEW APPROVE WITH COMMENTS（F1–F5 处置完毕）→ 契约先行合并打 tag → 两仓换绑 → 独立合门。

**协作模式试点观察行（§10.17/§10.21 约定格式）**：
- L-A 跨仓变更：**1 次**（C-B v1.1.0）。additive=**1/1**（C-A 仅新增 optional 字段，经 Q7 human 授权）；破坏性联改=**0**；重绑=**0**。
- 机制门战果：pre-main guard 双向实测拦截；BINDING draft→frozen→formal 全链留痕；双侧 CDC 7/7 同源。
- 发现的问题（如实）：① gin 会话完成但未推送即回报"工作区干净"，root T029 实测发现后代推——**交接格式"是否已 push"字段必须强制**；② root 三次把验证退出码藏进管道导致假绿/假消息（gin tidy、check-contracts、commit message 反引号），均已纠正并在提交说明留痕——规则文件补一条"验证命令禁管道掩码退出码"；②' 上一条 commit message 声称了未落地的 open-work/tasks 更新（锚点失配静默失败），以更正 commit 如实补记；③ reviewer 子代理两次 429 熔断（环境），间隔后重试成功；④ mall-ai 的 contracts README 状态行由 root 改 1 行（非 cb/ 内容，冻结未破坏，已记录）。
- canonical 回写分工偏差：0042 的 0021/0022 回写与 Release record 实际由 root 代做（gin 会话交接文本把该项划给联合阶段）——可接受但下阶段应改进：仓会话在交接清单中显式列出"回写是否完成"，root 只补位不作默认。
- 结论：**§10.17 三项假设全部获得正/负向有效证据**（假设 1 成立：brief+冻结 SHA 后两仓全程无接口假设冲突与返工；假设 2 成立：lead 直接实现 + 独立审查两次都发现真问题（BL-1、未推送），流水线未启用零角色开销；假设 3 成立：起点声明/驻留约定消除了目录"消失"困惑，但 push 纪律需强制字段）。试点模式**继续有效，带两处规则微调**（push 字段强制化、禁管道掩码退出码），阶段 3 前由 human 决定是否采纳入 live 文档。

### 10.23 试点复盘（P-0 → P0 → 阶段 1 → 治理修正轮 → 阶段 2；2027-01-01）

**判定：采纳并修订（adopt with amendments）。** 2A 治理机制经两轮契约周期（C-A v1.0.0、C-B v1.1.0）+ 两阶段交付整体成立；工作区协作三假设（§10.17）全部有实证。

**已证明（强）**：契约工作流五步两轮全程走通（含 BINDING draft→frozen→formal 链）；消费方锁版独立合入；高风险双独立审查两次都抓到作者侧看不到的问题（阶段 1：MaxIterations 死字段/场景覆盖缺口/证据 overclaim；阶段 2 PRE-REVIEW：BL-1 载荷传输未决策——洞在作者自己写的 spec 里；CODE-REVIEW：篡改证明语义不成立等 F1-F5）；证据纪律（泄漏=0，合后清理）；人类门 ask-question 逐项不捆绑、零自批；契约切片+冻结 SHA 支撑两仓真并行、零接口返工；排序死结（pre-main guard vs 契约 tag）在预演中拆解。

**未证明（不得声称）**：重绑/作废分支（重绑=0）；同仓两会话写冲突；CI/分支保护/镜像/live 数字；"样本=1"不外推。**阶段 3（scope 键迁移）才是首个真破坏性状态悬崖，是这套机制的见血测试。**

**失误归档（责任在我方，规则由此长出）**：① 阶段 1"多仓名不副实"+ 规则三轮翻烧饼（全交 subagent→lead 为主→分级/机制/切片）——根因：把多仓当组织形态而非权威边界；教训已入 live §3（按失效模式增机制）。② 管道吞退出码三次（tidy 假成功/检查假绿/commit message 声称未落地内容+hash 笔误）——prose 拦不住一个 `| tail`；已采纳为 live §7 硬纪律（PIPESTATUS/先去管道；prose 尽快机械化）。③ 会话自报比 diff 乐观（gin 未推送即"完成"；阶段 1"仅剩合门"被判 overclaim）——已采纳为 live §4 回报必填字段（push 状态+回写逐项，root 补位须记录）。④ 治理文件当日 6 轮修订——修订频率应作观察项，改得勤=当初没长对地方。

**成本如实**：root 会话 49 轮、审查 429 两轮熔断、人类决定点 20+；后期主动做减法（root AGENTS 135 行→入口指针）。

**阶段 3 基线**：`AI-SESSION-SCOPE-V2-01`（SPEC-0043）按路由属 **mall-ai 单仓**（session 键权威在 mall-ai，gin 无必须跟进改动），直接开 mall-ai 工作区执行，root 仅保留人类裁决与出口记录位。要点：D3 键决策表 spec 前定死（提案 §4-D3）；核对 ADR-0002 的 AI-CSB 映射承接；SPEC-0007 #2/#3 承接判定（§12-6，plan 前）+ gap #6 关闭路径；高风险门全开（PRE-REVIEW 无豁免、真 Redis seam ×2、race、跨用户/跨上下文负例、悬崖披露入 Release record）；沿用阶段 2 的新纪律（起点声明/驻留/push 字段/禁管道掩码）。

### 10.24 阶段 3 开闸交接摘要（2027-01-01，供新 mall-ai 工作区会话使用）

- **任务**：`AI-SESSION-V2-01`（SPEC-0043，session scope 键迁移）。路由判定=**mall-ai 单仓**（键权威在本仓；gin/BFF 请求形状不变，SPEC-0021/0022 无必须跟进）；不拉 root 控制面，仅人类裁决与出口记录留治理位。
- **先读**：本仓 AGENTS（文件头版本为准）+ 宪法 + mall-governance `governance/ai-2a-workspace-collaboration.md`（live 规则，含新采纳的 §4 push/回写字段与 §7 禁管道掩码纪律）+ pilot §10.22/§10.23 + 提案 §4-D3。
- **继承状态**：main 含阶段 1/2 全部回写；`contracts/ai v1.1.0`（tag）、C-B `cb/` 场景 7 个、AI-ST-01..03/AC-AIP-07/SSE2-AC-01..12 家族在位；起点=origin/main，fetch 后声明。
- **硬要求**：D3 键决策表从提案原样定死不留开放；核 ADR-0002 对 AI-CSB-01..06 的"阶段 3 承接"承诺兑现路径；§12-6 先判 SPEC-0007 #2/#3（继承或顺延）与 gap #6 关闭条件；**首个真破坏性状态悬崖**——旧键不迁移/切换即失效，需 fail-closed 语义、排空披露、跨用户/跨上下文负例、真 Redis seam 同 head ×2 + race、PRE-REVIEW 无豁免；出口量化口径延续 §5-4。
- **纪律**（§10.23 教训内建）：分支 `0043-session-scope-v2` 起点声明；驻留不回切；验证退码不吞（PIPESTATUS）；回报含 push 状态与回写逐项；Q 逐项 ask-question 不捆绑；证据入 `.tmp/review/AI-SESSION-SCOPE-V2-01/` 合后清理。
- **环境**：redis-stack 容器（历史 16379/TEST_REDIS_ADDR）；dev-env GOPROXY=off；GitHub 22 堵塞时走 ssh.github.com:443（known_hosts 放仓 `.tmp/ssh/`，流程见根入口文件）。

### 10.25 提案对账：阶段 1/2 出口 vs §6/§14.3（2027-01-01，B4 排期裁决）

按提案原文逐条对账：

- **§6 行 1（阶段 1）出口**：Release AC 全量回归/conformance CI/矩阵 v0+破坏面清单=达成；"升级前 fixture replay"= clarify C 豁免（Release record 已载明修订），无静默缺口。
- **§6 行 2（阶段 2）出口**：端点形态 fixture 入库（Q2 修订为本地 fake 端点录制 3 件+脱敏门）、TTFB 定数并实测（74→目标≤50ms，出口 12.2–12.5ms）、§8 行 1/行 3 supersede 经 human（AI-ST-01..03 + AC-AIP-07，§4.1 映射在位）、AI-TA-01/07/12 回归、storefront/admin-web 同步切换（真栈全链重定为已披露观察项）=**5/5 达成（两处口径经裁决修订）**。
- **§14.3 推荐加项对账**：唯一欠账=**B4 Guardrails 中间件层**（提案建议"随阶段 2，middleware 就位即做"）——阶段 2 范围取自 §6 行 2，未纳入 B4，且 v0.9 middleware 扩展点前提亦未建立。属提案与执行间的真实缝隙（推荐项未进阶段 spec），登记为流程观察：后续阶段 specify 时须把 §14.3 的"随阶段 X"项显式纳入或书面改排。其余 B1/B2（v2.x 首批）、B3（随阶段 5）、B5/B6（依赖阶段 3 完成后）、B7/B8/B9（观察池）无到期欠账。
- **B4 排期裁决（human 2027-01-01）**：**阶段 3 之后、阶段 4 之前独立插入轻量 change**——暂名 SPEC-0044 / `AI-GUARDRAILS-01`（输入侧注入检测、输出侧 PII/价格/承诺话术拦截、动作前置确定性策略钩子；用 v0.9 middleware 承载，"就位"前提由该 change 自建；风险中高：安全入口）。理由：不污染阶段 3 的纯状态键手术归因（WIP=1），且必须在 D4 模型驱动 interrupt 扩大动作面之前到位。执行序更新为：**3 → 4'（guardrails）→ 4（HITL）→ 5 → 6**。

### 10.26 阶段 3（AI-SESSION-V2-01-R1）出口记录 + B4 开闸（2027-01-01）

- **出口**：SPEC-0043 已 Release（mall-ai main `a2fbd04`，tasks 0 未勾，Release record 完整，`.tmp` 证据已按 AGENTS 清理）。D3 键决策表按提案 §4-D3 原样定死（history/使用记录入服务端 scope、lease/action 键不变、BFF 铸造不变、Q1=a 使用记录随 history、Q2=a 每用户 16 窗口 LRU、Q6=B → C-A **v1.2.0**（契约切片 `febda8c`+tag））。悬崖披露与在途处置入 Release record；吸收 SPEC-0039/ADR-0002 承接（AI-CSB-01..04/06）；SPEC-0007 #2/#3 与 gap #6 处置见 0043 包与 §9 注记（未再核查逐条，抽查以 0043 release record 为准）。
- **观察**：阶段 3 会话全程在 mall-ai 工作区自治完成（起点声明/驻留/契约切片先行第二次实战，排序死结未再出现）；遗留治理位=本条出口记录与 change-delta pending 残留（root L-B 修正 `mall-ai main` 后续提交）——即"仓会话携带治理回写"仍未完全内建，SPEC-0044 交接清单按 §4 新规显式要求。
- **B4 开闸（按 §10.25 裁决）**：SPEC-0044 / `AI-GUARDRAILS-01`，mall-ai 单仓（middleware 扩展点承载输入注入检测/输出 PII·价格·承诺拦截/动作前置策略钩子；还债对象=toolAwareModel 自研包装层与 WrapModel 风险面）。工作区=mall-ai，分支 `0044-guardrails-middleware`，起点=origin/main；风险分级中高（安全入口），PRE-REVIEW 无豁免；范围外=模型驱动 HITL（阶段 4）、B1/B2。

### 10.27 阶段 3.5（AI-GUARDRAILS-01-R1）出口记录 + 阶段 4 前置状态（2027-01-01）

- **出口**：SPEC-0044 已 Release（mall-ai main merge `e1a3598`，分支 HEAD `76d1a8a`；`AI-GUARDRAILS-01-R1`，human T017 批准）。三类护栏经 v0.9 Handlers（非 deprecated Middlewares）挂载并**默认开启**（`AI_GUARDRAILS_ENABLED`，关闭=阶段 2 直通回退，等价锚定）；还债两笔定格——A：toolAwareModel→WrapModel 迁移（parity 逐帧+双 digest+服务面哨兵），B：破坏面 #2 checkpoint 工具继承以真 checkpoint 写→Resume 用例定稿（矩阵行落位）。C-A/C-B **零改动**（单仓 L-B 文档面除外）。三门槛+直通时延门（阶段 2 Q1 口径）实测入 Release record；`make verify` 于 Release HEAD rc=0 且护栏 eval 已固 CI 门。
- **治理回写自携（§10.26 教训项闭环）**：本单全部 canonical 回写由 mall-ai 会话自携完成——SPEC-0006 v1.3.0 §4.2 `AI-GD-01..06`+§9 注记、SPEC-0044 Release record、open-work F1 CLOSED 定格、specs/README/README 状态行、本条出口记录；未再出现"仓会话留治理位给 root"的残留。§10.26 观察项就此关闭。
- **治理级教训（登记，供后续安全类 change 复用）**：CODE-REVIEW 抓出最重缺陷为**生产装配断链**（设置写入无消费点，harness 测试直连构造掩盖未挂载，三门槛全绿但功能整体不生效）。规则提炼：**安全/开关类 capability 的回归必须包含一条走产品装配路径（NewService/构造函数链）的哨兵用例**，仅有 seam 直连测试不构成"已挂载"证据。
- **观察项移交阶段 4**：denied 计数随 checkpoint/resume 重放非幂等（观察）、护栏开启面的真实 live 证据（§12-4 A 同口径 N/A）、规则词表首发需线上误拦观察期；矩阵残留复验点=HITL 事件面在真 checkpoint 载荷下的行为回归（阶段 4 spec 承接）。
- **排期状态（§10.25 执行序 3 → 4' → 4）**：4'（B4 Guardrails）**已完成**；下一闸=阶段 4 模型驱动 HITL（含 interrupt 事件面），gate open，启动与否及范围由 human 决定。

### 10.28 阶段 4（AI-HITL-V2-01-R1）出口记录 + 观察项处置（2027-01-02）

- **出口**：SPEC-0045 已 Release（mall-ai main merge `289543a`，分支 HEAD `8b11c64`；Release record 完整、delta 全 settled、`.tmp` 证据按 AGENTS §7 于收口批清理）。模型驱动 HITL interrupt/checkpoint 落地（D4 五段位 B/A/A/A/A 全测试锚定）；确定性 review agent 退役且删除-迁移同 commit；外部契约零变化（C-A diff 恒空实证），C-B additive 发布 tag `contracts/ai/v1.3.0`（BINDING 登记 tag 快照与分支措辞的注释性差异，不回改）。SPEC-0006 v1.4.0 合入 `AI-HV-01..06` 并完成 AC-AIH-06/07 §7a 措辞 supersession。
- **§10.27 移交观察项处置**：checkpoint/resume 重放计数非幂等——本单实测 **delta=0（denials 与 GD-IN 命中两族）确认无此问题**，观察关闭（open-work 阶段 4 节记录）；真 checkpoint 事件面复验义务由 `TestCheckpointResumeToolSurface`/`TestHitlV2AbortRetryInputSameShape`/收敛用例履行闭合；词表/denied 首周观察继续（0044 继承）。
- **治理规则执行记录（正面样本）**：§10.27 提炼的"装配哨兵"规则在 SPEC-0045 中首次**在设计与审查两侧同时制度化执行**（plan 的单一装配路径构造约束 + NewService 路径哨兵用例 + 审查者确认其判别边界：哨兵证明"挂载存在"，"单挂"由结构唯一调用点保证——措辞失实在 CODE-REVIEW 中被点名并修正）。后续 change 沿用该口径。
- **诚实登记**：T028 回写首批发出 commit 的 message 超前宣称了三个未随附文件（脚本锚点失配中断所致），下一 commit 以 CORRECTION 显式更正补交，未改写已推历史——留作仓会话回写批次的纪律样本。
- **排期状态**：执行序 3 → 4' → 4 全部完成；下一闸=阶段 5（open-work/roadmap 对应项），gate open，启动与范围由 human 决定。B1/B2/B5/B6 等提案对账项按 §10.25 结论归各阶段承接。

### 10.29 阶段 5 前置闸：eval 基线冻结补票 + 真栈验证 pass（2027-01-02，human 双批准）

**缺口登记（诚实）**：提案 §6 行 5 要求"阶段 4 末冻结 eval 基线（数据集/指标/容差入 spec）"，SPEC-0045 未执行、§10.28 亦未列——系 §10.25 指出的"推荐/前置项未进阶段 spec"缝隙第二次复发（本次缝在下一闸门口而非已完成项）。处置（human 裁决）：

1. **独立冻结包（先于阶段 5，mall-ai 单仓）**：以 0045 exit 补义务形式落——`cmd/ai-eval`/`ai-pref-eval`/`ai-rag-eval` + guardrails eval 固化为数据集/指标/容差三元组入 spec（拟随包附 `baselines/` 锚），同时定义阶段 5 出口所需的 **token 放大口径与 usage 预算基线**（提案行 5 后半句一并补齐）；数字由 human 批准。偏离"阶段 4 末"时点在此登记。
2. **真栈验证 pass（先于阶段 5）**：起 compose/VM 栈一次性清偿运营债——storefront 真栈 E2E 重定（阶段 2 遗留）、HITL 真 checkpoint write→Resume（阶段 4 补强样本）、护栏误拦抽查（B4 观察期）、双侧 CDC 真链合跑；结果与残余 N/A 逐项入记录，运营债清单归零或显式留账。
3. **完成 1+2 后阶段 5（拟号 SPEC-0046 / `AI-AGENT-SPLIT-01`）gate open**；按 §10.28 判定主体为 mall-ai 单仓、事件透出走 C-B minor（降级策略兜底，consumer 无必须改动）。
4. **流程改进采纳**：后续每个 change 的 plan 阶段必须机械跑一遍"提案 §6/§14.3 下一行出口条件 + 前置条件"核对清单（拟入 live §3 brief 字段或仓内 checklist 模板），防止第三次复发。

**排期更新**：3 → 4' → 4 → **[冻结包 → 栈验证] → 5 → 6**；pilot 一页总结仍按 §6 于阶段收尾时出。

### 10.30 阶段 5 前置两闸完成登记（pilot §10.29 ①+②，2027-01-02）

- **闸①（eval 基线冻结）**：DONE。冻结件=0045 packet `contracts/eval-freeze.md`（数据集/指标/容差三元组 + 阶段 5 出口 token 放大口径 1.5×/2.5×p95 + usage 预算基线），数据集锚 8 项 `baselines/eval-datasets.sha256`；三面真栈实测 ai-eval 27/30=90%、rag hit@5 5/5、pref 3/5、guardrails 维持 Q6=a；**数字经 human 批准**；live 口径正式修订为"本机真栈 live 基线已冻结；VM/云侧仍未验证"。偏离"阶段 4 末"时点已在 §10.29 登记，本节为闭环位。
- **闸②（真栈验证 pass）**：DONE。HITL 真栈全链（真实模型 suspend→agent-state checkpoint→check→resume→SAVED）×2 绿；护栏误拦抽查零误拦+计数正样本；双侧 CDC（mall-ai provider + gin consumer @66358e9b）合跑绿。**真栈独获三缺陷已修**（mall-ai：kratos 1s 服务器默认超时→显式 120s 单源可配；审核运行工具身份注入缺失；Start 挂起语义义务化），另**一跨仓缺陷立 brief 交 root**（gin BFF→ai 客户端 1s 默认超时 + admin UI Start 早于 turn-done 竞态，`specs/0045-hitl-v2/cross-repo/bff-ai-timeout.md`，owner gin，expiry=阶段 5 出口前）。
- **运营债清单**：归零=真栈环境契约入库（RUNBOOK/override）、闸②三件；显式留账=①gin brief；②storefront-ai-context SSR fetch 绕过 route-mock 的测试环境债；③stream-v2 第 3 例 mock 剧本依赖（spec 自注联合阶段 re-baseline）；④VM/云侧未验证（不冒充）。
- **合入**：mall-ai main merge `fe27c0f`（分支 `0045-stage5-gates`；轻量 delta 评审 gates-review2 两轮：REQUEST CHANGES 2MJ+6MN→全部关闭→**APPROVE 0 剩余**；默认全量 14 包绿 + make verify rc=0）。
- **纪律提案（拟入 live §3/§4，待 human 采纳）**：本闸复盘沉淀两条机制——(a) commit message 生成前必须核 `git show --stat`，patch 脚本失败必须使同批提交整体中止（"超前宣称"第四次同物种后的机制化）；(b) 跨仓验证类工作开局先落"环境契约正本"（RUNBOOK/配置指向），禁止继承历史默认值。
- **凭证卫生登记**：本闸会话曾有一次 awk 失误致两行 API key 入会话日志（未落仓未外传），human 已获轮换建议；运行时凭证文件（stack.env/.admintk）随本闸收栈删除。
- **排期**：§10.29 执行序 [冻结包→栈验证] 完成；**阶段 5（拟号 SPEC-0046 / `AI-AGENT-SPLIT-01`）gate open**，启动与范围由 human 决定。

### 10.31 会话系统性复盘登记（human 点名"不够 senior"后的二次复盘，2027-01-02）

- 全文入 owning 仓：`mall-ai/docs/retro-2027-01-02-stage3.5-to-gates.md`（main `930166a` 后继提交，见 `git log` 最新 docs: systemic retro）——中心仓按 L1.8 只留本指针，不复制正文。
- 要点索引：可量化代价账（12 次跨界提权、5 次镜像重建其中 1 次自造、~25 分钟试错循环、2 次脚本中断导致的宣称失真）；四层因果模型（叙事先于证据 / 测试编码自身假设 / 补丁式收敛 / 排障策略与前置盘点缺失）；机制提案 **G1 宣称-证据绑定、G2 两轮假设即停+权威信息源盘点、G3 单一来源自检、G4 权限足迹前置、G5 破坏性命令自检**（**G1–G4 已由 human 2027-01-02 全文采纳入 live §3/§5/§7**；G5 为会话行为约束）。
- 与 §10.27/§10.29 的关系：§10.27 的装配哨兵规则在本轮两闸双侧执行生效（正面样本已录 §10.28）；§10.29 的"防第三次复发"流程改进由本轮 G1–G4 具体化为可裁决条文。
- 密钥卫生事项维持 §10.30 登记口径：轮换建议已交 human，运行时凭证文件已删。

### 10.32 root 对 §10.29/§10.30 的 senior 复审与补账（2027-01-02）

对两闸会话的独立复审结论：**核心声称经核验成立**——RUNBOOK/override 入 packet 属 G2a 正规交付而非证据入仓；secrets 零入库（扫描净）；live 口径修订有边界（本机可复现≠云验证，不冒充）；治理规则走"§10.31 提案→human 采纳→live 落字"的正确权力顺序，且违规自报（docker 提权×12、awk 泄漏、40min 排障浪费）质量高。**三笔账本已补**：① 0045 Release record 追加 post-release addendum（三件 live-only 修复定性与不另发 R2 的裁决入册）；② gin 侧 brief 接收登记（roadmap-status + open-work 两行，含 BFF 1s 超时 bug extension 与 SSR 测试债）；③ gin 陈旧状态行修正（1–4+闸）。**遗留待人**：(a) 泄漏过的两行 API key **是否已轮换**——未确认前不建议开阶段 5（eval 基线引用同项目 secret）；(b) "闸内产品缺陷入账模板"是否固化为规则（拟：缺陷随 change 分支修复时，须在 Release record/出口记录定性 + 若跨仓则接收仓登记，二者缺一即回炉）。

### 10.33 密钥审计收口 + G5 规则采纳（2027-01-02，human 两项裁决）

- **深扫收口**：`git log --all -G` 全历史 blob 扫描 mall-ai——唯一命中为测试假键 `sk-abcdef123456`（B4 护栏 redaction 用例输入，与 `<script>` 样本同线），非真实凭据；工作树/文档零真实 key；`.gitignore` 已覆盖 `/secret`。**结论：§10.30 披露的两行 key 未入任何 commit，仅在会话日志。**
- **human 裁决（登记为显式风险接受）**：泄露面为本地会话日志、未入库未外传，**暂不轮换**；再评估触发点=对外开放部署、生产放量、密钥共享面变化。§10.32 遗留 (a) 关闭。
- **G5 采纳入 live §3（"闸内缺陷入账模板"）**：随闸修复的产品缺陷出闸前须 ① Release record 定性 addendum（并入原 Release 或另发 R2，human 裁）② 跨仓影响在接收仓入账（roadmap/open-work/packet），缺一不得记出口 DONE；mall-ai AGENTS §0.1 同步派生摘要。§10.32 遗留 (b) 关闭。本条同时是 pilot 采纳的第 6 条机械化规则（G1–G5 系列首个由"闸内缺陷"实证催生的）。

### 10.34 阶段 5 出口记录：AI-AGENT-SPLIT-01 opt-in 合入（2027-01-02，lead 会话；G5 模板首次完整自用）

- **结果**：SPEC-0046 域拆分拓扑以 **opt-in 合入 mall-ai main**（Release `AI-AGENT-SPLIT-01-R1`，`AI_AGENT_SPLIT` 默认 off，S8①②等价锚+全电池 @ `9c00e7b` 绿）；**split-on 未 Release**——两个独立量化门真栈实测 FAIL：错域率 55%（三轮，>6.7% 门）与放大 p95 3.12×（>2.5× 门，med 0.76× 过；usage 事件级实测，scripts/split_amplify.py）。质量面 on/off 同带（ai-eval 90–93/rag 5/5）。
- **human 裁决（T021）**：B1 opt-in 定性；B2 维持 Q1=B，错域修复列 **5b 专项**，出口条件=错域率≤6.7% ∧ 放大双阈值过；B3 pref 门**重冻结=同题最佳-of-3 取中位**（已回写 0045 eval-freeze.md；OFF 侧 2/5~3/5 摆动实证基线对活模型噪声过紧）；B4 归因范围收窄追认（draft/usage 无 agent，action_type 封闭映射恢复）；B5 `contracts/ai v1.4.0` 载体**授权缓发**随 5b 翻正（本单 contracts 零 diff 实证保持）。
- **G5 台账（并入 R1，无 R2；模板首用）**：①归因收窄（=B4）；②customer 面 marketing 幻影域（反向断言当场抓出，R-1/装配/指令三处修正）；③S2 落库/可执行分层（turns.Done 硬锚）；④历史混入 12MB 编译产物——filter-branch 全史清除+强推（无外部 SHA 绑定，电池重绑，收口提交披露）；⑤harness 1s 超时窗×split 多往返偶发红（root-cause+负载复验）；⑥MJ-4 协议 token 残留双声明。
- **审查链**：PRE-REVIEW（0/3/10 闭环）→ CODE-REVIEW 一轮（0/5/7）→ 三轮 **APPROVE WITH COMMENTS（0/0/4）**，18+4 项全闭环于案（工件 mall-ai `.tmp/review/AI-AGENT-SPLIT-01/`，收口后按 §7 清理，数值已折叠 spec）。
- **移交 5b**：错域率与放大 p95 的翻正复测；`cross-repo/bff-ai-timeout.md`（BFF 1s 超时+Start 竞态，owner=root/gin）继续跟踪（§10.32 补账②接收登记有效）；SPEC-0010/0011 残债未随本单（open-work 指针已改）。
- **纪律注记**：本单会话三次自证"宣称先于证据"（T002 测试断言、EVAL-GATE 放大行、10 轮不可复现误判），均在 G1/G2b 机制下当场翻案修复并入账——机制闭环有效，作为 §10.31 系统性复盘的正面样本记录。

### 10.35 root senior 复审：阶段 5 出口（opt-in 合入）与 5b 就绪度（2027-01-02）

**人的判断获证据支持**：阶段 5 确未"完全完成"——机制合入但能力未发布，且这是**会话自己先说清、量化依据齐全**的定性（错域率 55%≫6.7%、放大 p95 3.12×>2.5×，三轮真栈 FAIL 照登；`AI_AGENT_SPLIT` 默认 off + flat 等价锚 S8①②/双 digest 全绿 ⇒ 默认路径零暴露）。§6 行 5 的出口对 ON 路径未达成，B1/B2 授权拆分属"单 outcome"的显式受控变体——**这是 pilot 至今处理"没做完"的最佳样本：失败数字进 Release record 正文，而非藏在注释**。

**G5 首次全量自用核验通过**：台账 6 项含两件重口径自纠——④12MB 编译产物入历史（filter-branch 全清+强推，provenance 注记在收口提交，fsck 净）；⑤偶发红从"不可复现"更正为"负载敏感可复现+根因修复"（G1 真相修复）。B4 归因收窄、B5 v1.4.0 载体授权缓发（contracts 零 diff 实证）均合规。

**root 新发现（入 5b 账）**：①`.tmp/review/AI-GUARDRAILS-01/` 每次跑测试套件即再生（guard 摘要测试把旧 change-id 目录名硬编码为输出路径）——G3 单一来源违例的小号样本，5b 顺手收敛（改输出路径或并入 baselines 锚）；②5b 出口判据已冻结在 B2/B5（错域率≤6.7% ∧ 放大 med≤1.5×/p95≤2.5×；达标方可议默认翻正 + v1.4.0 载体），候选路径三条已记（检索式预路由/题面预消歧/更强模型面复测）——5b 会话无需重开问题，直接按判据开工。

**就绪度**：5b 前置全部满足（基线、判据、判据噪声修正 B3 已回写、opt-in 面等价锚在、G5 模板已约束它自己）。待 human 的只剩排期：5b 与 gin brief（BFF 1s 超时小 bug extension）先后。

### 10.36 并行开闸登记（2027-01-02，human 裁决）

- **mall-ai 会话 A**：5b 错域修复专项（拟号 SPEC-0047 / `AI-AGENT-SPLIT-01B`，分支 `0047-agent-split-01b`，起点 origin/main）。出口判据冻结于 B2/B5，不得重开；顺手账：guard 摘要测试旧目录路径收敛（§10.35①）。WIP=1 对 mall-ai 生效：0046 视为已闭合（opt-in 定性），5b 是其延续专项而非并行第二 change。
- **gin 会话 B**：BFF 客户端 1s 超时+Start 竞态 bug extension（assess→fix→test，账本在 gin open-work/roadmap 已登记，来源 brief：mall-ai `specs/0045-hitl-v2/cross-repo/bff-ai-timeout.md`）。expiry 原为阶段 5 出口前，现与 5b 并行推进；修复后在 gin 侧销账并回指 mall-ai brief。
- 两会话不同仓、互不阻塞；G1/G5 纪律同样适用（并行不豁免宣称-证据绑定）。root 待两单出口做 §10.37 对账；pilot 一页总结建议在 5b 达标（或裁定永久 opt-in）后出。

### 10.38 阶段 5b 出口记录：AI-AGENT-SPLIT-01B 达标并默认翻正（2027-01-02，mall-ai 会话 A）

- **结果**：SPEC-0047 预路由专项官方三轮全门 PASS（§10.36 冻结判据原样）：题级错域 **0/15×3**（hit=24/lowconf=6/rescued=0×3）、放大 med **0.78–0.79×** / p95 **1.34–1.61×** ×3、ai-eval ON 90–93.3%（失败例双向对称=模型漂移；结构组零失败）、rag 5/5、pref（B3 唯一口径）**ON 中位 4 / OFF 3**。`AI_AGENT_SPLIT` 默认翻正 **true**（B1-a；`false` 回退位 S8① 锚不变），C-B 载体 **`contracts/ai v1.4.0`** 发布（B2：optional `agent` 枚举入 tool_call/tool_result 结构化分支 + `cb/split/` 场景，冻结 7 场景/loader 零触碰；L1.4 通知 brief=mall-ai `specs/0047-agent-split-01b/cross-repo/carrier-notice.md`，gin 换正式 require+重跑契约测试为消费方动作，§10.36 会话 B 的 BFF 超时单与本项无依赖）。mall-ai main=`a6f91da`，tag @ 合入批。
- **出口 human 裁决**：Q1-i=三臂原形除 turn-notes 重注入外逐字段（notes 缺席严格原形，双态钉测）；B1=a 立即翻正；B2=随翻正发载体。**观察窗首周关注**（configuration.md/spec Release record）：rescued（不服从率）+denied 族 + **默认面正式三轮复证**（默认出厂证据现为 opt-in 壳层三轮+默认位 15 题冒烟）。
- **机制有效性归因（预路由外的第二个发现）**：发现轮 pref 破线暴露**拆分拓扑固有降级**——子域不见父历史（0046 D5）导致偏好/订单语境不可见；turn-notes 通道修复后 ON 中位 2→4。该缺口对一切"子 agent 不带历史"拓扑通用，值得后续阶段引用（0040 matrix 5b 行已注记）。
- **G5 台账（10 项全量自用第二轮）**：含两类新型自纠——#9 翻正宣称先于代码（整段无码，谱系最重型，当场抓出真实现+更正）；#10 "schema 零改动"未证假设被结构 diff 证伪（自纠为两分支 optional 枚举并同步全部措辞）；#5 56MB 二进制再犯（纪律补丁：commit 前查暂存大文件）。盲测纯度事件（delta MJ-N1）：同 commit 共锚词条剔除，纯 blind 40/42 复打。审查链：PRE-REVIEW 0/3/8→APPROVE 0/0/2；CODE-REVIEW 0/3/8→delta APPROVE。
- **移交**：SPEC-0010/0011 残债指针不变；嵌入检索式（0047 R-1 备选 B）与 D 模型面预案未触发；root §10.37 对账可引用本行与 mall-ai spec《Gates & Release Record》。

### 10.37 root 对账：5b 出口审计与 v1.4.0 消费收尾（2027-01-02，补 §10.36 预留编号位）

**独立核验通过（root 实测非转述）**：main `a6f91da`/收口 `41dd4d1`、tag `contracts/ai/v1.4.0` 已推；`AI_AGENT_SPLIT` 默认值与 configuration.md/B1-a 裁决一致，`false` 回退锚 `TestSplitOffEquivalence` 在位（domain_split_test.go:218）；tasks 0 未勾/pending 0；fsck 净、**全历史最大 blob 76KB**（56MB 再犯全清实证）；BINDING v1.4.0 节 + `cross-repo/carrier-notice.md` 在包；§10.38 由会话自携、出口 human 裁决（Q1-i/B1-a/B2）留痕。三轮判据原样引用 §10.36 冻结值，盲测去污染（补货锚词剔除后 40/42 纯 blind）与 turn-notes 结构发现质量高。

**root 账本补登**：① gin 侧 v1.4.0 换绑联调收尾已登记 gin open-work（与会话 B 的 BFF 超时单并轨，一次收掉）；② 观察窗关键项重申：**默认面正式三轮复证**尚未跑（现有=opt-in 壳层三轮+默认位 15 题冒烟——会话自己标注的边界，root 确认其为唯一未闭合证据位）；③ 本条填 §10.36 预留位，编号时序如实注记。

**判定**：阶段 5b = **达标出口，全程序第一个"翻正型 Release"**；六项地基阶段（1→5b）至此闭合。**建议进入 pilot 一页总结**（§10.36 注），素材峰值新鲜：两种出口定性（R1 opt-in→5b 翻正）、G1–G5 五规则全部有实战样本、六种纪律违规形态（overclaim×3 物种、管道掩码、push 缺账、blob 混入、装配断链、宣称先于代码）均有"发现→机制化"闭环。阶段 6（RAG 管线）独立排期，不依赖总结，但建议总结先行半天。

### 10.39 root 对 gin 侧（会话 B）审计 + 两项裁决登记（2027-01-02）

- **会话 B 账面核验通过**：分支 `0045-bff-ai-timeout` 三 commit 未推（合门待裁），fix 实质成立（HITL unary 脱 15s 引擎超时→30s WithoutCancel、done 后启用审核、confirm 链兜底）；亮点是**对 root 下发 brief 自身的假设做了真相处刑**——"kratos 客户端 1s 默认"被证伪，真实缺陷=HITL 寄生全局超时，账本改写为"本地闭环/真栈待验"并核清 gateway 无需改。残留三笔的登记口径（blocked-prerequisite 明记）符合 G1。
- **root 自纠登记**：本审计前一轮，root 在 gin 登记 intake 时未先查分支，把 `a27dd0c2` 落在了会话 B 的工作分支上（origin/main 未受染）。修复：cherry-pick 回 main（`f2994010`）、分支重置回会话 B 自己的末端 `88ad53c3`、root 退出 gin 写面——**§4"写前查 status/branch"对 root 同样生效，本次是 root 自己撞的线**。
- **human 裁决（2027-01-02）**：① 真栈 UAT 收尾=**合并观察窗复证任务**（gin UAT ×2 + mall-ai 默认面正式三轮 + rescued/denied 抽查一次起栈全清），deadline=**阶段 6 开工前**，逾期自动转书面延后并显式记账；② M-1 审核超时=**观察驱动暂不调档**（维持 30s；分布 p95>25s 才调至实测 p95×1.5；重试安全性由 claim-before-checkpoint/SAVED no-op 保证）。
- **会话 B 合门清单（观察窗外全部可即刻闭合）**：push 分支 → 本仓合门（human 或授权）→ open-work/roadmap 销账时把"真栈验收②"改挂观察窗任务号；v1.4.0 换绑同单并轨（intake 在 main `f2994010`）。

### 10.40 试点一页总结（§6 收尾件；2027-01-02，root）

**判定：2A 模式采纳并修订（adopt with amendments）。** P-0→P0→阶段 1→5b+gin brief 全程无人类自批、无权威双写、无静默豁免；契约工作流跑满两轮周期三次发布（v1.0.0→v1.4.0 全 additive），多仓拆分经受住首个真破坏性阶段（5b 翻正）而未出现一次破坏性联改。

**阶段出口实录（六型全覆盖）**：R1 干净达标（阶段 1/3/4）｜达标带披露（阶段 2：真栈复证挂账）｜闸内缺陷入账（阶段 4 后三修复合入 R1 addendum）｜**闸失败 opt-in**（阶段 5：55%/3.12× 三轮 FAIL 照登，能力入库不发布）｜**专项补到达标翻正**（5b：0/15×3 + 双阈值过，默认 ON + v1.4.0）｜bug extension 真值修正（gin brief：证伪下发假设后收口）。最后两型组成"两段式出口"——程序里最难的诚实场景，样本成立。

**机制台账（各一条实证）**：G1 宣称-证据绑定（三次翻案实录：flake 归因/翻正先于代码/盲测去污染）；G2 环境契约与两轮即停（RUNBOOK 入 packet；40min 教训后一次表计定位）；G3 单一来源（guard 摘要目录再生收敛）；G4 工作区化运维（DOCKER_CONFIG 入册）；G5 闸内缺陷台账（0047 十项全量自用两轮）；契约链 draft→frozen→formal→relock 三方言（mall-ai/gin/BINDING）零失联；任务路由 L-A/L-B/L-C（阶段 1 串行→5b 两会话并行零冲突）；起点声明/驻留（"目录消失"困惑归零）；仓会话回写自携（10.34/10.38 两单）。

**证据级别声明**：本地真栈闭环=已证（三轮/双 digest/CDC 同 head×2）；OBS-W1 待证=默认面正式三轮 + gin 真栈 UAT×2 + rescued/denied 抽查（deadline 阶段 6 前）；云侧 live=持续 N/A（§12-4 A 不变）；远端 CI/分支保护=未建（本机 push 直入 main 的过渡形态仍生效）；轮换=风险接受在册（触发点：对外/生产/共享面）。

**残账**：SPEC-0010/0011 指针债（阶段 5 未触发项不变）｜storefront SSR route-mock 债（OBS-W1 同栈评估）｜`AgenticMessage` 路径仍未启用（矩阵在册）｜密钥轮换=显式风险接受。

**D8 建议**：试点使命已成，暂不升格组织制度——样本 n=1（单人+agent 集群），规则全部来自具体失效而非抽象完备性；以"继续运行中的试点"姿态进入阶段 6（RAG，独立排期），OBS-W1 与阶段 6 出口后再议 D8。**下一步序：OBS-W1（一次起栈清三笔）→ 阶段 6 开闸判定。**

### 10.41 OBS-W1 观察窗复证完成：一次起栈清三笔（2027-01-02，root）

**来源**：human 2027-01-02 会话直接指令执行本窗（工作区 ai-2a，栈操作跨两仓；产出=三份复证数据+回写 0047/0045 Release record 观察项+两仓 open-work 销账），非 agent 自发落账。

- **执行**：按 0045 `stack/RUNBOOK.md` 契约起栈（17 容器；mall-ai main `38d19aa`/其后仅文档提交 + gin main `09d7f5bc`/被测代码=`26f5f623` 镜像重建，非 doc diff=0 实证；eval 数据集 8 项锚 shasum 复验一致）。默认面接线经薄 override 层实现"容器 env 空串→config.go:785 视为未设置→代码默认 true"（`docker exec` 实证 env=[]），与 opt-in 壳层（env="true"）严格区分——**复证的正是 §10.37② 指认的唯一未闭合证据位**。
- **① 默认面正式三轮（rD1–rD3）全门 PASS（§10.36 冻结判据原样）**：题级错域 0/15×3；放大 med 0.78/0.77/0.80× ∧ p95 1.68/1.58/1.31×（OFF 同轮配对，15/15 例）；ON 绝对 med prompt 3383/3383/3208≤6500；ai-eval 28/30×3=93.3%（结构组 4 例全 2/2×3）；rag 5/5×3；pref B3 run-中位 4/3/3（rD3 第 3 跑撞日预算 429 中断，按非判定失败披露并以补跑 4/5 替代，九跑留档）。计数形态与出口轮 r4–r6 逐值一致（hit=24/lowconf=6/rescued=0）——**默认翻正零回归坐实，AI-AGENT-SPLIT-01B-R1 出厂证据位闭合**。
- **② gin 真栈 UAT ×2 PASS**：`frontend/e2e/admin-ai-turn-action.spec.ts` 4 例同 head×2 全绿（run1 `4 passed (42.2s)`/run2 `4 passed (37.8s)`，rc=0）——confirm 链 15.1/12.8s 入 30s `WithoutCancel` 预算、Start 仅 done 后启用（无 409）、Start-fail 单次调用+键集断言、close-fail 重试收敛 SAVED。会话 B 遗留"真栈验收②"随本窗销账（gin open-work 已改挂本任务号并闭合）。
- **③ rescued/denied 抽查 PASS**：rescued=0（不服从率 0/30 turn×3）、misroute 全窗 0、guardrail 三计数器（annotations/interceptions/denials）全窗零增量、ON 输出工件无脱敏残留/围栏泄漏。首周关注项闭合转常规。
- **表计发现（G2b 正面样本，回写 RUNBOOK 三条）**：a) **healthcheck 契约缺口**——gateway/admin 探测指向 8080/8081（gRPC 语义位）而 /healthz 实际仅 9100，二容器健康旗恒 unhealthy；功能等价判据=发布端口 18080/18081+9111 /healthz 200（既往会话未记录此错位，本轮如实表计）；b) **全电池规模日预算撞线复现**——230 turn 后 user tokens=5,004,778>5M→429（latency 2ms），复证类长跑前清 `ai:usage:<date>:*` 入 RUNBOOK 义务；c) **并发纯文档提交**（两仓 README/AGENTS 指针化与本轮交叠）由 diff 实证不碍镜像-head 绑定。
- **storefront SSR route-mock 债（§10.40 同栈评估项）**：评估=与 BFF 修复无关（gateway 无改、本窗 UAT 不含该 spec），债维持在册不随本窗销账。
- **销账**：0047 spec《观察窗复证记录》+0045 spec 观察窗复证 addendum（mall-ai `7342cdb`）；mall-ai open-work 阶段 5b 观察窗+gin brief 两笔闭合；gin open-work/roadmap UAT 验收②闭合（本仓提交）；数据正本 `.tmp/review/OBS-W1/GATE.md`（折叠后按 §7 清理）。**OBS-W1 三笔全清、无逾期转延后项。§10.40 下一步序之"OBS-W1"完成 → 阶段 6 开闸判定待 human。**

### 10.42 阶段 6 开闸登记（AI-RAG-PIPELINE-01，拟号 SPEC-0048；2027-01-02）

- **路由判定（root）**：单仓任务——RAG 管线迁移全在 mall-ai AI runtime 域；SearchKnowledge/`ai:rag:*` 键面契约无消费方必须跟进；提案 §8 行 4 的"行为变更 vs 纯实现替换"由 SPEC-0048 spec 判定。**非 L-A，不开 root 控制面**；开闸执行=新 mall-ai 工作区会话（与 5/5b 同型）。
- **前置核对（§10.25 新流程首次执行，root 已跑）**：OBS-W1 已闭（§10.41）✅；eval 基线含 rag hit@5 5/5 冻结值（eval-freeze.md，阶段 6 出口判据"`make ai-rag-eval` 不劣化于冻结基线"直接引用）✅；SPEC-0008 §9 gap #1–#4 expiry=本阶段 ✅（继承判定归 0048 clarify）；无契约版本待绑（v1.4.0 已两轮消化）✅；§14.3 无"随阶段 6"插入项（B9 多模态列观察池）✅。
- **给开闸会话的要点**：起点 origin/main；风险分级=中（提案 §6 行 6），门仍全开（PRE-REVIEW/CODE-REVIEW 无豁免——试点惯例：风险分级不降审查级）；embedder 契约面（AC-RAG-01）若动即 L-A 苗头，先停手判级；lazyRAG/swap/健康检查的既有缺口（0008 §9#2）纳入本单是 §12-6 的顺延兑现；D8 决策仍按 §10.40 压后。

### 10.43 阶段 6 出口记录：AI-RAG-PIPELINE-01-R1（2027-01-02，mall-ai 会话）

- **结果**：SPEC-0048 合入 mall-ai main（`5c49a70`）。RAG 检索管线迁移至 eino 核心抽象——引擎落 `internal/ai/runtime/rag_pipeline.go`（Retriever/Embedding 真实现，AI-1 边界内；services 注入闭包），版本化 alias/pointer/consumer/reconcile 保留自研（提案 C8/D6 拆分线兑现）；Q1=B 行为变更经构成治理表收口（Δ4 回退观测、Δ5 输入列规范化**实施**；Δ2/Δ3 读码取证**否决**；Δ1 无据不改——治理表上线即拦下两笔想当然改动）。
- **出口门（§10.42 冻结判据）**：官方三轮 frozen hit@5 **5/5×3**（=eval-freeze 基线水平，≥80% 阈）+ 回归语料 **21/22×3**（=T009b 旧实现 live 基线，唯一 miss c-delivery-sla 既有）；复证轮 r8 持平；chat 面 80.0%（失败例=0047 登记双侧漂移族，名级锚入 spec Release record）。**SPEC-0008 §9 #1–#4 全闭**（reconcile/swap+健康/回收/故障注入测试族入库常跑），0008 承接 **v1.1.0**（§3.3/§5 含 `ai:rag:retired` 写入方/§7/§8 回滚=rebuild 四行 supersession，human CANON 裁决）；回归语料门槛写入 0045 eval-freeze（human FREEZE 裁决，双锁不可变语料+基线重登记规则）。`contracts/ai` **零 diff**（本单无契约触面；AC-RAG-01 停手线全程未触发）。
- **回收器**：零保留+降级时刻宽限（max(2×RAG_ALIAS_REFRESH,10m)）、六集护栏、**仅 build Job 执行**（0008 §5 单一写入方守住）；孤儿泄漏缺陷（§9#3 现形：prune 只摘注册不删索引）由本单实现承接关闭；观测=`mall_ai_rag_recycled_total{deleted|skipped|failed}` 入首周关注位（open-work）。
- **G5 台账（7 项，随单全闭）**：#1–#4 宣称-内容类自纠（spec 回写/残留清扫/C3 未落/措辞失锚各一），#5 AI-1 边界编码前自纠（PRE-REVIEW 未捕获位补入 checklist R4），#7 排序契约回归（发现轮 r1–r4 全量留账，表计探针定位，两轮假设即停纪律兑现）。
- **审查链**：PRE-REVIEW 两轮（0/3/8→APPROVE 附 D 全闭）；CODE-REVIEW 一组成审四派（0/2/6 全闭，含键名收敛/单源补行/通道优先级/排序哨兵）；审查会话三次 429 未降门。
- **移交**：RAG 回收/哨兵观察窗（configuration+open-work 双登）；embedding provider 漂移入观察池；root §10.37 对账可引本行与 mall-ai spec《Gates & Release Record》。

### 10.44 root 对账：阶段 6 审计通过，六阶段地基全部完成（2027-01-02）

**实测核验（非转述 §10.43）**：SPEC-0008 v1.1.0 §9 四 gap 全闭且每条挂具名测试（reconcile 直测/swap 原子/零保留回收器/故障注入），Q2=human 裁决入条款；0048 Q1=B 定性含完整后果链（supersession 有据、frozen 5 题禁改、回归语料 ≥20 与冻结集分离、停手线未放松）；**contracts 零 diff 实证**（total diff 0 行，AC-RAG-01 停手线全程未触发——§10.42 红线被遵守而非绕过）；出口门方法论正确（迁移前先在旧实现采基线 21/22，再证不劣化）；G5 台账 7 项随单全闭含"PRE-REVIEW 未捕获位补入 checklist R4"的审查自纠；审查链三次 429 未降门；回收器"仅 build Job"守住 0008 §5 单一写入方。

**判定**：阶段 6 = 达标带披露出口（RAG 回收/哨兵观察窗、embedding provider 漂移入观察池，双账在册）。**至此 §6 阶段 1–6 + B4 + 两前置闸全部完成**，六型出口集齐第七型"迁移类行为变更经 spec 判定+构成 Δ 治理"（Q1=B）。试点主张"2A 采纳并修订"经全程支持，未出现需要推翻的失败样本。

**残余观察/债（无阻塞）**：RAG 回收窗｜embedding 漂移池｜storefront SSR 债｜密钥轮换触发点｜远端 CI/分支保护仍未建（过渡形态）｜OBS 类观察窗按各 Release record 到期复核。

**D8 议题成熟**：六条规则（G1–G5+契约工作流）全程零失效，建议 human 在 §10.45 三选（升格为组织级 L0 基线草案 / 维持"运行中的试点"至第二项目验证 / 冻结现行规则暂停扩展）。

### 10.45 D8 收口：试点转入基线维护态（2027-01-02）

- human 裁决 D8=**升格为"待验证基线"草案** → 本仓 `adr/0002-pilot-baseline-codification.md`（范围=G1–G5/契约工作流/路由分级/权力结构；单一来源保持 live 文档；生效门=第二项目跑通 ≥1 跨仓 change 或 human 明示定稿）。
- ADR 索引同步：新增 0002 行；修正两处陈旧指针（SPEC-0039 已处置完成；设计评审原报已按纪律清理）。
- **本 §10 至此封存**（append-only 纪律继续有效，阶段章不再续写）；残余观察窗到期复核事项移交 ADR-0002 的"基线维护态"：RAG 回收窗、embedding 漂移池、storefront SSR 债、密钥轮换触发点、远端 CI/分支保护建设。
- AI Runtime v2 六阶段 + B4 + 两前置闸全部完成。试点的问题、假设、实际证据级别与未覆盖项，见 §10.23 / §10.40 / §10.44 三件套——那就是本次 pilot 交给 D8 的全部证词。
