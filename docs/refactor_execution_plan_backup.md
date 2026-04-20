# 重构执行计划备份（会话计划落盘）

日期：2026-04-18
来源：/memories/session/plan.md
目的：将会话内计划固化到仓库，避免上下文丢失后无法恢复。

## 1. 重构总原则
- 严格冻结功能语义与参数，只做结构重构。
- 采用分阶段安全迁移，不做一次性大重构。
- 每阶段必须通过门禁验证后再进入下一阶段。
- 优先节点信号与局部事件中继节点，不引入全局 Autoload 总线。

## 2. 全项目范围声明（不是只改 game_state）
本次重构按全项目总览推进，范围至少覆盖：
- 入口与配置：project.godot、scenes/main.tscn。
- 核心逻辑：scripts/core/game_state.gd、scripts/core/signal_queue.gd、scripts/core/level_data.gd。
- UI 层：scripts/ui/hud.gd、scripts/ui/queue_panel.gd、scripts/ui/queue_timeline.gd、scripts/ui/attack_icon_button.gd、scripts/ui/bash_icon_button.gd、scripts/ui/push_icon_button.gd。
- 文档层：docs/game_design.md、docs/development_plan.md、docs/project_structure.md、docs/project_handover_snapshot.md、devlog.md。
- 工具兼容：addons/godot_mcp、addons/gut（确保重构后不破坏现有开发与测试工具链）。

说明：
- game_state.gd 是重点，但不是唯一目标。
- 任何跨文件影响都必须同步修复与验证。

## 3. 分阶段执行（原会话计划）

### 阶段A：冻结与门禁
1. 汇总不可破坏行为清单并冻结为重构门禁：
- 回合推进
- 延迟计算
- 触发区融合
- A/B/P 单技
- 五种组合技
- 动作间隔规则
- UI 彩点与轨道语义
2. 建立重构门禁清单：
- 静态检查
- headless 启动
- 最小手测集
- 关键机制断言

### 阶段B：最小自动化护栏
3. 优先补纯逻辑测试：
- 延迟阶梯
- 融合配对顺序
- A+B 相邻生效
- A+P 击杀优先
- B+P 挤压链边界
- 动作间隔判定例外
4. 增加回合闭环冒烟测试：移动 -> 结算 -> 下令 -> 下一回合触发。

### 阶段C：低风险纯逻辑抽离
5. 从核心脚本抽离纯函数与规则服务（不改语义）：
- 延迟计算
- 网格查询
- 方向工具
- 文案格式化
- 融合分组预测
6. 抽离队列融合与执行入口组装逻辑，保留原顺序与状态消息拼装策略。

### 阶段D：执行引擎抽离（中风险）
7. 将技能执行链拆为独立执行器模块（含单技、组合技、挤压链），通过上下文对象读写战场状态。
8. 保持 await 时序不变量：动作间隔、组合技分步间隔、推箱动画等待全部由统一时序接口驱动。

### 阶段E：系统级场景拆分
9. 将主场景拆为系统级子场景组合：
- 会话控制
- 棋盘渲染
- 特效层
- 命令面板
- 队列轨道面板
10. 将绘制与动画逻辑从 game_state 迁移到渲染节点，game_state 仅下发状态快照与事件。

### 阶段F：通信架构落地
11. 采用节点信号为主 + 局部事件中继节点。
12. 父子或同层强关联模块走直接信号。
13. 跨层广播走会话内 EventHub 节点，不使用全局 Autoload 总线。
14. 仅当后续出现跨场景常驻需求，再评估升级为全局总线。

### 阶段G：收口与降耦验收
15. 对照耦合指标验收：
- game_state 行数显著下降
- 职责限定为阶段编排 + 依赖装配
- 核心规则模块可独立测试
16. 文档全量同步：结构文档、计划文档、设计文档、开发日志、交接快照一致。

## 4. 阶段门禁（必须全部通过）
- Gate-1：不可破坏行为清单与设计文档逐条对齐。
- Gate-2：抽离纯逻辑后，静态检查通过且 headless 启动通过。
- Gate-3：单技与组合技手测矩阵全通过（A/B/P、A+A、B+B、A+B、A+P、B+P）。
- Gate-4：多动作同回合与组合技分步间隔可读性保持一致，删除指令不额外停顿。
- Gate-5：系统级场景替换后，输入、HUD、轨道、胜负流无回归。
- Gate-6：最终收口完成，文档与日志同步完成。

## 5. 关键决策
- 已确认：分阶段安全迁移。
- 已确认：系统级场景拆分优先，实体级拆分后置。
- 已确认：严格冻结功能语义与参数。
- 已确认：通信采用节点信号 + 局部事件中继节点。

## 6. 异常恢复入口
发生上下文中断时，按以下顺序恢复：
1. 本文件
2. docs/project_handover_snapshot.md
3. docs/game_design.md
4. docs/development_plan.md
5. docs/project_structure.md
6. devlog.md
