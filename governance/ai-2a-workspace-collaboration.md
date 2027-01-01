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

**不属于跨仓**：单仓实现/重构/缺陷/测试/证据/canonical/仓内文档；只读参考别仓的单仓改动；repo-local Release record；governance 自身记录。

**路由是默认，不是禁令**：root 也可用于跨仓只读调查/契约上下文收集，即使最终只改一个仓——交付仍按单仓任务在 owning 仓落地。已在 root 的会话可继续完成单仓部分，但不因此启动跨仓流程；发现接口/别仓行为需变更时升级为跨仓任务。**执行阶段仍尽量拆回各仓工作区**；root 不做各仓日常实现的代工厂。

## 3. 跨仓 brief：必须持久化

跨仓决定冻结后，root 向各仓交接时 brief **必须持久化**到 owning 仓 change packet 的 cross-repo coordination 一节、PR 描述或 governance 记录；只存在于会话内的文本仅作草稿，不能作为执行依据（会话会结束/压缩）。最少字段：

1. change_id、阶段、来源决定/ADR（含 human 批准状态）；
2. 目标仓、分支/worktree、允许修改路径与明确非目标；
3. 已冻结的接口/契约版本（tag/SHA）、跨仓依赖与合入顺序（who owns what）；
4. 验收标准、必须运行的测试/检查、证据输出位置（owning 仓 `.tmp/review/<change_id>/`，不提交）；
5. commit/push 授权范围、需回写的 cross-repo 指针清单、必须停手上报的条件。

**多权威点变更清单要求**：一个行为若在多个仓有权威段，brief 必须列全同步清单与顺序。例：阶段 2 的 SSE 事件行为涉及 mall-ai `specs/0007`（canonical）+ mall-ai `contracts/ai/`（C-B 机器契约）+ gin `specs/0021/0022`（BFF 行为）；契约草稿/正式版先行，消费方锁版重测在后，任一侧未同步即视为未完成。

## 4. 多会话并发与冲突协调

- **写所有权**：任意时刻一个仓至多一个"写会话"。root 把任务交接给某仓会话时，声明该仓所有权移交并停止自身对该仓的写入；repo 会话向 root 上报后停笔等待，不由 root 反向继续写该仓。需要同仓并行时用独立 worktree/branch。
- **写前检查**：任何会话修改一个仓前先查 `git status`/未提交 diff；发现非己方改动，停手上报，不覆盖、不混提。
- **状态新鲜度**：会话不依赖另一个会话的内存状态；别仓分支/tag/main 一律现查远端（`git fetch`/tag），引用带时间点。
- **冲突裁决**：权威冲突、接口歧义、需要跨仓扩权 → 停下上报 root/human；单仓会话不静默改别仓假设。
- **回报格式**（repo→root）：repo、branch、commit SHA、改动摘要、实际执行的命令与结果、blocker/限制、证据路径、是否 commit/push。root 必须亲自复核最终 diff 与验证，不只转发"通过"。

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

## 8. 试点状态

阶段 2（`AI-STREAM-V2-01`）为本规则首个真跨仓试点：分工与观察项见 pilot-plan §10.17。试点不降低任何高风险门；由 human 在阶段出口决定继续/调整。
