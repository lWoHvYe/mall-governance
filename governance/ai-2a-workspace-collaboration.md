# AI-2A 工作区协作规则（live，试点中）

> **状态：pilot（2027-01-01 human 批准生效，作为本文件所载协作规则的权威版本）**。本文档是多仓工作区协作规则的**权威活文档**；根目录 `AGENTS.md` 与各仓 `AGENTS.md` 的 §0.x 为其派生摘要。摘要与本文冲突时以本文为准；本文与各仓宪法/SDD gate/人类门冲突时，以仓内宪法为准并请 human 裁决修订本文。
> **变更程序**：改本文 = 治理变更，须 human 批准（当前为会话明确批准 + commit message 记录来源）；改后同步派生摘要。
> **配套记录**：本规则的决策过程与试点观察在 `../pilots/ai-2a/ai-2a-pilot-plan.md` §10.14–10.17（append-only 日志，不是活规则）。

## 1. 仓与定位

| 位置 | 定位 | 权威内容 |
|---|---|---|
| `mall-ai/` | AI 域 owner 仓 | ai 域 canonical specs、C-A/C-B 契约（`contracts/ai/`）、runtime/service 实现与测试、ai ADR register（0001+）、matrix/open-work/runbook 证据交付物 |
| `gin-kratos-gorm/` | 业务主仓 | C-C api module、业务服务、gateway/admin BFF、frontend；BFF AI 行为权威（SPEC-0021/0022）；AI 域仅历史指针 |
| `mall-governance/` | 治理载体 | 本规则文档、polyrepo 权威稿、ownership 指针矩阵、试点决策日志、跨仓 ADR |
| 根目录（本工作区） | 入口便利层，非仓 | 无权威内容；只放派生入口摘要 |

## 2. 任务路由：单仓是常态，跨仓是例外

**先判断任务是否真的跨仓。** 单仓内可完成的（Spec/plan/tasks、代码、测试、canonical、仓内文档、repo-local Release record），直接打开该仓工作区执行，以该仓 `AGENTS.md` 为准；不进根工作区编排，也不为它设置 subagent 角色。

满足以下至少一项才是跨仓任务（由 root 会话承担控制面）：
1. 契约/接口联动：owner 仓发布契约/版本，另一仓须消费/锁版/适配（C-A/C-B/C-C、proto/OpenAPI/事件 Schema、`go.mod`、BFF/frontend 兼容）；
2. 端到端行为协同：用户可见行为需要多仓共同改动（事件/SSE/接口语义跨服务边界）；
3. 权威/治理指针联动：canonical/ADR/所有权/阶段裁决改变多仓权威或指针（Spec 迁移、supersede、§7a、阶段门）；
4. 跨仓 Release/验证编排：合入顺序、兼容/回滚矩阵、跨仓测试；
5. 跨仓裁决：范围/分工/ownership/风险需 human 跨仓决定。

### 2.1 跨仓分级：判据决定是否进控制面，级别决定流程重量

| 级别 | 定义 | 处理 |
|---|---|---|
| **L-A 接口/行为耦合** | 契约/schema/行为变更，且另一仓**必须**跟进改动（代码、锁版、行为测试）才保持兼容 | 完整流程：root 控制面 + 持久化 brief（§3）+ 机制门（契约 schema/CDC/cross-check）+ 联合验证 |
| **L-B 指针/文档同步** | 只有权威文档措辞/指针受影响（README/matrix/索引行、状态注记、链接修正） | 各仓纯文档通道直接改，一行交叉引用即可；**不进控制面、不需要 brief** |
| **L-C 只读引用** | 查询别仓 tag/proto/spec 作设计参考，无任何仓需跟进 | 零流程 |

判定：先问"另一仓是否必须跟进改动"——是 → L-A；只文档受影响 → L-B；纯读取 → L-C。把 L-B 当 L-A 处理是多仓协调成本失控的主要来源。§2 判据 3（权威/治理指针联动）通常即 L-B，仅当伴随接口/行为需跟进才升 L-A。

### 2.2 契约切片分解

确认为 L-A 后，root 先把它切成**薄契约切片**（契约/schema 本体、版本发布、消费方锁版适配与重测）与**单仓实现切片**（其余实现工作）：控制面只承接契约切片（决定、版本、顺序、联合门）；实现切片按各自仓工作区的常规路径执行。root 不按"整个阶段"接管；跨仓阶段的大多数工作量仍是单仓的。

**不属于跨仓**：单仓实现/重构/缺陷/测试/证据/canonical/仓内文档；只读参考别仓的单仓改动；repo-local Release record；governance 自身记录。

**路由是默认，不是禁令**：root 也可用于跨仓只读调查/契约上下文收集，即使最终只改一个仓——交付仍按单仓任务在 owning 仓落地。已在 root 的会话可继续完成单仓部分，但不因此启动跨仓流程；发现接口/别仓行为需变更时升级为跨仓任务。**执行阶段仍尽量拆回各仓工作区**；root 不做各仓日常实现的代工厂。

## 3. 跨仓 brief：必须持久化

**机制优先**：跨仓安全由机械契约承接——事件/接口 schema 本体、scenarios/CDC 测试、Draft SHA 绑定登记、`cross-check` 锁版一致性、各仓既有 gate（proto-guard/api-check）——而非协调文字。文字协议只补机制盖不到的部分（范围、责任、停手条件）。

**机制门最小化**：机械检查按实际发生过的失效模式增，不按完备性堆砌；能被现有门（go build 锁版、proto-guard、api-check、conformance）覆盖的不新建。裁剪决议见 pilot §10.21。

L-A 决定冻结后，root 向各仓交接时 brief **必须持久化**到 owning 仓 change packet 的 cross-repo coordination 一节、PR 描述或 governance 记录；只存在于会话内的文本仅作草稿，不能作为执行依据（会话会结束/压缩）。brief 的承重收敛为三样：**冻结版本/tag/commit、合入顺序、多权威点同步清单**；其余字段按需：

1. change_id、阶段、来源决定/ADR（含 human 批准状态）；
2. 目标仓、分支/worktree、允许修改路径与明确非目标；
3. 已冻结的接口/契约版本（tag/SHA）、跨仓依赖与合入顺序（who owns what）；
4. 验收标准、必须运行的测试/检查、证据输出位置（owning 仓 `.tmp/review/<change_id>/`，不提交）；
5. commit/push 授权范围、需回写的 cross-repo 指针清单、必须停手上报的条件。

**多权威点变更清单要求**：一个行为若在多个仓有权威段，brief 必须列全同步清单与顺序。例：阶段 2 的 SSE 事件行为涉及 mall-ai `specs/0007`（canonical）+ mall-ai `contracts/ai/`（C-B 机器契约）+ gin `specs/0021/0022`（BFF 行为）；契约草稿/正式版先行，消费方锁版重测在后，任一侧未同步即视为未完成。阶段 2 机制交付清单见 pilot §10.20。

## 4. 多会话并发与冲突协调

- **写所有权与驻留**：任意时刻一个仓至多一个"写会话"。root 把任务交接给某仓会话时，声明该仓所有权移交并停止自身对该仓的写入；repo 会话向 root 上报后停笔等待，不由 root 反向继续写该仓。**驻留约定**：仓会话接手 change 后第一步 checkout 变更分支并**驻留至合门**，不在 main/分支间来回切；root 完成控制面提交后把仓留在变更分支，不回切 main（main 目录看不到在途 packet/代码属正常形态，勿"顺手清理"）。需要同仓并行/双线时用 `<repo>/.tmp/wt/<branch>` 独立 worktree，main checkout 不动。
- **起点声明**：任何交接（handoff 工作单/brief/通知）必须写死**从哪个分支起步**——分支名 + 起点 commit SHA + 是否新建分支/worktree；执行会话开工前 `git fetch` 后核对本地 `HEAD` 与该声明一致（或远端为其祖先），不一致即停手上报，不猜、不自动切换。
- **写前检查**：任何会话修改一个仓前先查 `git status`/未提交 diff；发现非己方改动，停手上报，不覆盖、不混提。
- **状态新鲜度**：会话不依赖另一个会话的内存状态；别仓分支/tag/main 一律现查远端（`git fetch`/tag），引用带时间点。
- **冲突裁决**：权威冲突、接口歧义、需要跨仓扩权 → 停下上报 root/human；单仓会话不静默改别仓假设。
- **回报格式**（repo→root）：repo、branch、commit SHA、改动摘要、实际执行的命令与结果、blocker/限制、证据路径、**是否已 commit/是否已 push（必填，缺项即交接不完整）**、**回写任务逐项状态（canonical 映射节/Release record/BINDING 行等：完成或明确移交，root 补位属例外须记录）**。root 必须亲自复核最终 diff 与验证，不只转发"通过"。

## 5. 易变事实入档纪律

- 治理文档只写**不可变快照**（标注"Release 时点/本文件时点"）与指针；"当前 main HEAD/当前版本"类状态以仓内文件与远端为准，不作为需要维护的正文。
- 引用各仓 AGENTS/Constitution 版本时写"以各仓文件头为准"，不锁版本号，避免 bump 触发连锁过时。

## 6. Subagent 与角色（选择性，不是角色层）

- **默认 lead 直接工作**：主实现、调试、跨文件/跨接口演进、需持续读人类反馈的决策由当前会话的 lead 连续完成；lead 不变成纯调度器。
- subagent 仅用于：① 独立 code/test review 与设计审查（必须换上下文，只读，不审自己，不改正文）；② 高输出只读调查（baseline、全仓检索、日志/测试分析），只返回摘要与证据；③ 边界冻结、低耦合、自包含、可独立验证的任务（可选；委派成本高于直接做时 lead 自己做）。
- 不为"多仓"设常驻角色流水线（含六角色模型），除非 human 明确要求。作者/审查者/人类/Orchestrator 是职责帽。
- 写入保持单线程（见 §4）；人类门、合入与 Release 不可代批。

## 7. 底线重申（详见 polyrepo 权威稿与各仓 AGENTS/宪法）

human 最终决定权；WIP=1 一 change 一 outcome；各仓独立提交/合入；权威不复制（跨仓只留指针）；证据只放 owning 仓 `.tmp/review/<change_id>/` 且合入/放弃后清理、不提交；未执行的 live/fixture/演练不冒充已验证（N/A+原因）；不提交密钥与未脱敏数据；AI 写边界 draft→人工确认→业务 RPC。
- **断言机械化的两条硬纪律（阶段 2 试点 §10.23 采纳）**：① 验证命令的退出码不得被管道吞掉（用 `${PIPESTATUS[0]}` 或先去管道），commit/回报中声称的每条"已验证"必须来自当次未掩盖的执行；② 凡"必须为真"的流程约束，尽早从 prose 升级为脚本断言（guard/self-test/字段必填），prose 只承载判断与范围。

## 8. 试点状态

阶段 2（`AI-STREAM-V2-01`）已完成首个真跨仓（L-A）试点并 Release（`AI-STREAM-V2-01-R1`，2027-01-01）：契约切片先行、两仓并行、起点声明/驻留约定、机制门均有实证；评估与遗留见 pilot-plan §10.22/§10.23；两项试点产出的规则微调（交接强制"是否已 push"+回写逐项字段、验证命令禁管道掩码退出码）**已采纳**于 §4/§7（commit 877a9d4）。试点不降低任何高风险门；规则调整仍由 human 决定。

阶段 3（`AI-SESSION-V2-01`，SPEC-0043）已完成并于 2027-01-01 Release（`AI-SESSION-V2-01-R1`）：mall-ai 单仓自治交付（服务端会话 scope 键迁移、Redis 状态悬崖）；出口记录与观察见 pilot-plan §10.26。B4 Guardrails（SPEC-0044 / `AI-GUARDRAILS-01`）已由 human 开闸，位于阶段 3 与阶段 4 之间，待启动。

阶段 3.5（`AI-GUARDRAILS-01`，SPEC-0044）已完成并于 2027-01-01 Release（`AI-GUARDRAILS-01-R1`）：mall-ai 单仓自治，三类护栏经 v0.9 Handlers 挂载默认开启；还债两笔（迁移等价、checkpoint 工具继承面）定稿；**治理回写全程由该仓会话自携完成**（§10.26 教训项闭环，含本指针文件与 pilot §10.27 由执行会话提交），并沉淀一条治理级规则候选：安全/开关类 capability 的回归必须含产品装配路径哨兵用例。阶段 4（模型驱动 HITL）gate open，尚未启动。

阶段 4（`AI-HITL-V2-01`，SPEC-0045）已完成并于 2027-01-02 Release（`AI-HITL-V2-01-R1`）：mall-ai 单仓自治；§10.27 装配哨兵规则首次双侧制度化执行（设计约束+产品装配路径测试+审查确认判别边界）；治理回写自携含一次"message 超前宣称"的 CORRECTION 纪律样本（pilot §10.28 诚实登记）。阶段 5 gate open，由 human 决定。