# 跨仓 ADR 索引

> 本册记录**跨仓/组织级**决策（载体、契约域、路径选择）。单仓内部决策留各仓 `docs/adr/`，此处只留指针。编号独立起册（0001 起），与各仓内部序列无关。变更走 PR + 人类批准（见仓 README）。

| ID | 标题 | 状态 | 批准 |
|---|---|---|---|
| [ADR-0001](0001-ai-2a-pilot-carrier.md) | AI Runtime v2 载体：mall-ai 独立仓 + mall-governance 中心仓（2A 试点） | Accepted | human 2027-01-01 |
| [ADR-0002](0002-pilot-baseline-codification.md) | 2A 试点规则集升格"待验证基线"草案（G1–G5/契约链/路由/权力结构；单一来源在 live，生效门=第二项目或明示定稿） | Accepted as draft-baseline | human 2027-01-02（D8） |

## 关联记录索引（仅指针，不复制正文）

- **SPEC-0039（AI context-session binding）收尾**：已完成（2027-01-01）——supersede 六步按 §7a 全案执行：mall-ai ADR-0002 为 supersede 主体、SPEC-0007 §4.1/§9 同步、gin 侧指针入册（merge `19c82d91`/`2923f03d`，ADR-0056 历史化）。本行仅留指针。
- **两轮独立评审原始报告**：结论已浓缩于 `gin-kratos-gorm/docs/proposals/ai-runtime-v2-design.md` §13；原始报告按证据纪律已于 Release 后清理（`.tmp` 不入库）。
- **待人类批准总清单**：提案 §12-1..7（其中 7 = 本试点，已批）；试点方案 §7 D-7a..d（a/b/d 已批，c 待逐项）。
