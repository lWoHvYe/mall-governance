# 跨仓 ADR 索引

> 本册记录**跨仓/组织级**决策（载体、契约域、路径选择）。单仓内部决策留各仓 `docs/adr/`，此处只留指针。编号独立起册（0001 起），与各仓内部序列无关。变更走 PR + 人类批准（见仓 README）。

| ID | 标题 | 状态 | 批准 |
|---|---|---|---|
| [ADR-0001](0001-ai-2a-pilot-carrier.md) | AI Runtime v2 载体：mall-ai 独立仓 + mall-governance 中心仓（2A 试点） | Accepted | human 2027-01-01 |

## 关联记录索引（仅指针，不复制正文）

- **SPEC-0039（AI context-session binding）收尾**：已停止，记录经 gin-kratos-gorm merge `a604219` 保留；该仓 `docs/adr/0056-*` 入册。**supersede 六步处置未执行**，挂提案 §12-2 人类决定；`specs/README.md` 主表补录挂 §7a-5。状态更新只改本行。
- **两轮独立评审原始报告**：gin-kratos-gorm `.tmp/review/AI-RUNTIME-V2-DESIGN/DESIGN-REVIEW-{ARCH,GOV}.md`（含 ROUND2）。按治理规则不提交、不入库；结论浓缩在该仓 `docs/proposals/ai-runtime-v2-design.md` §13。
- **待人类批准总清单**：提案 §12-1..7（其中 7 = 本试点，已批）；试点方案 §7 D-7a..d（a/b/d 已批，c 待逐项）。
