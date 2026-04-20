# 项目交接快照（2026-04-18）

## 1. 目的
这份文档用于复杂任务前的状态冻结与交接备份。即使后续对话上下文丢失，也能基于本文件快速恢复项目认知并继续开发。

## 2. 快速恢复阅读顺序
1. 本文件：先拿到当前规则与风险边界。
2. docs/refactor_execution_plan_backup.md：拿到跨会话可持久的重构执行步骤与门禁。
3. docs/game_design.md：确认玩法语义与约束。
4. docs/development_plan.md：确认优先级与执行约束。
5. docs/project_structure.md：确认代码入口与模块职责。
6. devlog.md：从最新日期向上读，定位最近改动与回归结论。

## 3. 当前可运行版本总结

### 3.1 核心循环
- 回合由移动输入推进。
- 每回合流程：移动 -> 结算本回合到期指令 -> 敌人阶段（移动+攻击） -> 下令（0-N 条）。
- 新下达指令最早下一回合触发（最小延迟为 1）。
- 胜利条件为双路径：推箱到目标，或清空敌人（满足其一即可）。

### 3.2 队列与融合
- 队列按 execute_turn + id 排序。
- 融合仅在触发区发生，且只处理“同回合到达”指令。
- 融合按输入顺序两两配对，不做跨位重排。
- 支持配方：A+A、B+B、A+B、A+P、B+P。

### 3.3 行为语义（当前锁定）
- A：十字 1 格攻击。
- B：十字 1 格击退。
- P：推动相邻箱体（受当前站位约束）。
- A+A：环斩（8 邻域攻击）。
- B+B：8 向击退（敌人与箱体均尝试位移）。
- A+B：先 A 后 B；B 段仅当前方相邻格有敌人时生效；命中后沿同方向冲锋击退到阻挡；途中撞敌复用侧向挤压链。
- A+P：先尝试挪一个相邻箱子到攻击目标格，再结算攻击段伤害；若敌人未被击败，再尝试侧向挤开（无路可挤时会被挤压击败）。
- B+P：随机选相邻箱子直线推进到阻挡；沿路撞敌触发侧向挤压；无法继续挤压时保留特例击杀。

### 3.3.1 战斗数值（V1）
- 玩家最大生命：10。
- 敌人初始生命：5。
- 伤害：A=1，A+A=2，A+P 攻击段=2，A+B 攻击段=2。
- 挤压伤害：
  - 箱子挤开敌人时，被挤开的敌人每次成功位移受 1 伤害。
  - 敌人挤开敌人时，每次成功位移双方各受 1 伤害。
- 角落特例：敌人无法挤开且不可重合时，触发立即击杀。

### 3.4 可读性与反馈
- 队列轨道已支持：触发区、落点预览、图标、颜色图例、组合连线、溢出计数。
- 玩家彩点已支持：A 红 / B 蓝 / P 黄。
- 行动动画已支持：A、B、A+A、B+B、A+B、A+P、B+P。
- 结算可视化已增强：移动后进入结算时，会先短暂显示本回合待执行动作范围，再开始动作执行。
- 选中目标可视化：需要抽取方向的攻击/击退动作，会先显示“已选定目标单格”并停留短间隔，然后执行。
- 信号圈层可视化已支持：战场地面按原点传播延迟做离散 4 色分层，按连通区域稀疏显示延迟数字，并在圈层交界处显示边界高亮线。

### 3.6 敌人结构化进度（2026-04-19）
- 已新增敌人实体场景：`enemy_base.tscn` 与 `enemy_melee.tscn`。
- 主场景新增 `EnemyLayer` 节点，运行时敌人实例统一挂载在该层。
- 关卡配置新增 `enemy_spawns` 字段（位置 + 类型），并兼容旧 `enemies` 字段。
- `game_state.gd` 已新增敌人运行时状态字段：`enemy_id`、`enemy_type`、`hp/max_hp`、`base_damage`、`consecutive_hit_streak`、`streak_bonus_step`、`last_hit_turn`、`retreat_weight_boost_next`。
- 已启用近战敌人移动行为：加权随机（逼近权重最高，含拉开与游走），并加入敌人阶段前后间隔与分步移动动画。
- 近战敌人攻击已接入：
  - 使用“蓄力 -> 执行 -> 僵直”三态流程，不再同回合贴脸立即攻击。
  - 蓄力判定时机在“本回合移动结束后”：若落点与玩家距离为 1 或 2，则可写入攻击意图（下回合执行）。
  - 当落点距离为 2 时，需满足“下回合可一步贴近”才会写入攻击意图。
  - 蓄力写入后本回合不攻击，保证玩家能提前一回合读到敌人行动。
  - 进入攻击意图后，玩家可见敌人头顶图标与十字攻击范围提示。
  - 攻击执行回合会先尝试逼近再攻击：可命中则优先打玩家，打不到则十字随机空挥。
  - 若执行回合无法继续逼近，会回退到常规加权移动（贴近时远离权重更高）再决定是否出手，避免原地卡死。
  - 执行回合必须先移动；若无法移动则该回合不出手。
  - 每次攻击后强制僵直 1 回合（不能移动也不能攻击）。
  - 伤害固定为 1（已关闭连续命中递增伤害）。
  - 贴近玩家后仍会写入“下次远离权重增强”状态，避免长期贴脸。

### 3.5 结算节奏规则（当前）
- 默认在“战场可见动作”之间插入间隔。
- 纯队列维护动作（delete_oldest）不额外插入停顿。
- 组合技内部也有分步间隔（A+B、A+P）。
- 当前参数：
  - RESOLVE_ENTRY_GAP = 0.16
  - STACK_ACTION_GAP = 0.14
  - COMBO_ATTACK_BASH_STEP_GAP = 0.12
  - COMBO_ATTACK_PUSH_STEP_GAP = 0.12

## 4. 当前项目结构（摘要）
- 入口场景：scenes/main.tscn
- 实体场景：scenes/entities/enemy_base.tscn、scenes/entities/enemy_melee.tscn
- UI 子场景：scenes/ui/hud_layer.tscn、scenes/ui/queue_panel_layer.tscn
- 核心脚本：scripts/core/game_state.gd
- 实体脚本：scripts/entities/enemy_base.gd、scripts/entities/enemy_melee.gd
- 队列数据层：scripts/core/signal_queue.gd
- 关卡配置：scripts/core/level_data.gd
- 融合服务层：scripts/core/command_merge_service.gd
- 行动执行层：scripts/core/action_execution_service.gd
- 占位查询层：scripts/core/board_occupancy_service.gd
- 棋盘查询层：scripts/core/board_query_service.gd
- 战场渲染层：scripts/core/board_render_service.gd
- 战术规则层：scripts/core/board_tactics_service.gd
- 敌人交互层：scripts/core/enemy_interaction_service.gd
- 推箱流程层：scripts/core/push_flow_service.gd
- 延迟规则层：scripts/core/delay_rule_service.gd
- 输入映射层：scripts/core/input_mapping_service.gd
- 玩家彩点提示层：scripts/core/player_indicator_service.gd
- 推箱动画层：scripts/core/push_animation_service.gd
- 队列视图模型层：scripts/core/queue_view_model_service.gd
- 回合结算层：scripts/core/turn_resolution_service.gd
- UI 文案层：scripts/core/ui_text_service.gd
- 行动特效层：scripts/core/action_fx_service.gd
- UI 层：scripts/ui/*.gd
- 文档层：docs/*.md + devlog.md

## 5. 协作习惯与执行约定
- 改动前先读 devlog.md 最近记录，避免回滚语义。
- 改动后必须更新 devlog.md，并同步受影响文档。
- 关键机制函数保持中文注释，优先解释规则意图与副作用。
- 默认采用“先实现再汇报”的工作方式。
- 每次机制改动至少做两步验证：静态检查 + headless 启动回归。
- 避免高风险批量重构；优先小步提交与分段验证。

## 6. 已知风险与待补项
- game_state.gd 承载逻辑较多，复杂任务时容易出现连锁回归。
- B+P 链式挤压缺少专门回归关卡，建议优先补齐。
- 动作节奏参数仍需结合实机体验继续微调。
- 尚未建立自动化测试集，当前主要依赖手测与启动回归。
- 敌人攻击预警与移动预警共存时，UI 可读性仍需继续打磨。

## 7. 下一阶段建议（从高到低）
1. 补专项回归内容：B+P 边界关卡、复杂融合回归关卡、敌人攻击节奏回归。
2. 给敌人阶段补可视化参数入口（预警时长、行动间隔、权重），便于 GameJam 快速调参。
3. 再做复杂新机制：确保每个子步骤都可独立回滚。

## 8. 快速验证清单

### 8.1 静态检查
- 检查 scripts/core/game_state.gd、docs/game_design.md、devlog.md 是否存在错误。

### 8.2 启动回归
- 执行 headless 启动并确认输出 Godot 版本后正常退出。

### 8.3 玩法回归（手测最小集）
1. 开局移动 1 步，确认进入下令阶段。
2. 连续下达两条可融合指令，确认触发区融合行为正确。
3. 验证 A+B 仅相邻敌人生效。
4. 验证 A+P 为击杀优先后再挪箱。
5. 拉开到敌人距离 2，确认敌人本回合“移动后攻击”并显示预警。
6. 让同一敌人连续命中两回合，确认伤害递增；下一回合让其 miss，确认伤害回到 1。
7. 验证 B+P 撞敌侧向挤压链行为。
8. 观察动作间隔是否清晰可读。

## 9. 复杂任务开始前的冻结动作
1. 先在 devlog.md 追加“任务前冻结记录”（目标、风险、回滚点）。
2. 保持本文件与 game_design.md 同步。
3. 先完成专项回归，再进入高风险开发。
