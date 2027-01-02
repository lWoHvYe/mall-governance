# mall-governance AGENTS

> 作用域：`mall-governance/` 治理仓。工作区级跨仓协作规则的**权威版本在本仓 `governance/ai-2a-workspace-collaboration.md`（现行 live；ADR-0002 待验证基线的规则正文）**；根目录 `../AGENTS.md` 是入口摘要。本文件是治理仓内更具体的规则，冲突时以仓内规则为准。
> 先读：`README.md`、`governance/ai-2a-workspace-collaboration.md`（当前 live 协作规则）。按任务需要读取：`governance/ownership-matrix.md`（涉及跨域归属时）、`governance/polyrepo-governance-design-overview.md`（设计/架构裁决或未来项目方案时）、`adr/README.md`（涉及相关决策时）；`pilots/ai-2a/ai-2a-pilot-plan.md` 只按需查相关 §10 章节，不要求每次通读全文。

## 1. 本仓能写什么

- 只写治理规则、跨仓裁决/试点记录、所有权指针、跨仓 ADR 和必要索引。
- **跨仓 ADR 归属判据**：改变多仓协作机制/权威分布/角色权责的决策 → 本仓 `adr/`；owner 域内的技术选型/契约语义/Release → owner 仓 ADR register（例：SPEC-0040 的 ADR-0001..0003 在 mall-ai，合规；试点载体 ADR-0001 在本仓，合规）。拿不准归属时问 human，不双写。
- **不写产品代码、不存契约本体副本**（proto/OpenAPI/事件 Schema/生成代码）；不改各仓的 canonical Spec、机器契约、实现或测试。
- 不建执行台账，不成为第二个审批中心；需要表达仓内行为时只写指针和引用，正文仍在 owning repo。
- 不复制别仓正文；指针必须带 repo、owner、路径和（必要的）commit/tag/SHA。

## 2. 权力与人类门

- 当前 human = Governance Owner；契约语义、阶段/范围取舍、正式批准仍归 human。Agent 可以起草、整理、记录、检查，但不得自批。
- 人类裁决记录必须写出来源、日期和实际决定；若 Agent 经人类明确授权代为落账，必须写明“human 在会话中授权记录”，不能伪称 Agent 自批。
- 发现不同仓的规则/指针冲突、来源不清或需要更改权威正文时，停手上报 human；不在本仓静默裁决或补齐别仓缺项。

## 3. 记录纪律

- `pilots/ai-2a/ai-2a-pilot-plan.md` §10 为 append-only：只在末尾追加新记录，不改写既有历史记录；更正以新增注记说明。**2027-01-02 起 §10 已封存（§10.45 + ADR-0002）：阶段章不再续写，观察窗复核结果记入 owning 仓记录而非本档；解封须 human 明示。**
- 阶段记录写“决策—执行—验证—限制—下一步”，区分 human 决定、作者汇报、审查结论；不得把本地测试、静态检查或审查结论写成 Release。
- 具体验证/审查证据仍放 owning repo 的 `.tmp/review/<change_id>/`，不提交到本仓；本仓只保留结论和指针。
- 新增/重命名治理文件时同步 `README.md` 目录、相关 `adr/README.md` 或 ownership matrix；保持相对链接可达。
- 不写密钥、生产数据或未脱敏材料。

## 4. Subagent 规则

- 治理记录默认由 **lead 直接写**；只有独立、边界冻结、自包含且委派确有收益的记录整理才交给 **governance subagent**。它只能写本仓受权文档，不得改产品代码或借用治理仓创建新的行为权威。
- 不为治理仓设置常设角色流水线；Lead/human 先给决定与来源；subagent 不决定阶段取舍，不批准 Release，不开始下一阶段。
- 同仓同一工作树 single-writer；并行写同仓用独立 worktree/branch。handoff 必须给：改动文件、human 依据、验证命令/结果、未决问题、是否 commit/push。
- 任何 push 默认须 lead/human 明确授权本次任务；治理仓的记录写入任务可在 prompt 中明确允许 commit/push。

## 5. 收尾检查

- `bash scripts/check.sh` 通过（无契约副本、相对链接可达）。
- `git diff --check` 通过。
- `git status` 无意外未提交文件；证据目录不提交。
- 若改动了所有权/角色/阶段状态，确认 `governance/ownership-matrix.md` 与 `pilots/ai-2a/ai-2a-pilot-plan.md` 的指针一致，但不要把所有执行细节搬进治理仓。
