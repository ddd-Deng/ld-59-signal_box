# 项目目录结构文档（2026-04-18）

## 1. 目录快照

```text
ld-59-signal/
├─ project.godot
├─ devlog.md
├─ docs/
│  ├─ game_design.md
│  ├─ development_plan.md
│  ├─ project_structure.md
│  ├─ project_handover_snapshot.md
│  └─ refactor_execution_plan_backup.md
├─ scenes/
│  ├─ main.tscn
│  ├─ entities/
│  │  ├─ enemy_base.tscn
│  │  └─ enemy_melee.tscn
│  └─ ui/
│     ├─ hud_layer.tscn
│     └─ queue_panel_layer.tscn
├─ scripts/
│  ├─ core/
│  │  ├─ game_state.gd
│  │  ├─ signal_queue.gd
│  │  ├─ level_data.gd
│  │  ├─ command_merge_service.gd
│  │  ├─ action_execution_service.gd
│  │  ├─ board_occupancy_service.gd
│  │  ├─ board_query_service.gd
│  │  ├─ board_render_service.gd
│  │  ├─ board_tactics_service.gd
│  │  ├─ delay_rule_service.gd
│  │  ├─ enemy_interaction_service.gd
│  │  ├─ push_flow_service.gd
│  │  ├─ action_fx_service.gd
│  │  ├─ input_mapping_service.gd
│  │  ├─ player_indicator_service.gd
│  │  ├─ push_animation_service.gd
│  │  ├─ queue_view_model_service.gd
│  │  ├─ turn_resolution_service.gd
│  │  └─ ui_text_service.gd
│  ├─ entities/
│  │  ├─ enemy_base.gd
│  │  └─ enemy_melee.gd
│  └─ ui/
│     ├─ hud.gd
│     ├─ queue_panel.gd
│     ├─ queue_timeline.gd
│     ├─ attack_icon_button.gd
│     ├─ bash_icon_button.gd
│     └─ push_icon_button.gd
└─ addons/
   ├─ godot_mcp/
   └─ gut/
```

说明：当前仓库尚未建立 assets/ 与 tests/ 根目录；如后续引入素材与测试，再按需新增。

## 2. 核心模块职责

### 2.1 core/
- game_state.gd：主状态机与核心玩法实现。
  - 负责回合推进、队列结算、融合执行、胜负判定。
  - 负责战斗状态（玩家 HP、敌人 HP）与统一伤害入口编排。
  - 负责敌人运行时状态装配（enemy_spawns 解析、EnemyLayer 实例注册与同步）。
  - 负责敌人阶段编排（加权随机移动、攻击判定、预警绘制、分步间隔、Tween 动画驱动）。
  - 负责推箱动画/战场渲染的服务调度。
  - 负责 HUD/队列视图数据装配。
- signal_queue.gd：纯数据队列层。
  - 负责入队、排序、按回合取到期指令、删除最早未来指令。
- level_data.gd：关卡配置源。
  - 当前内置 3 关，包含地图尺寸、初始实体、延迟参数、轨道格数等。
- command_merge_service.gd：触发区融合服务。
  - 承接同回合到达指令的两两配方融合、同类型堆叠与组合分组预测。
- action_execution_service.gd：行动执行服务。
  - 承接攻击/击退堆叠、A+A/B+B/A+B 组合技与单次 A/B 行为编排。
- board_occupancy_service.gd：占位查询服务。
  - 承接箱体索引、玩家/箱体可行走判定与可推箱候选方向计算。
- delay_rule_service.gd：延迟规则服务。
  - 承接 fixed/stair/distance_table 三种延迟计算模式。
- action_fx_service.gd：行动特效服务。
  - 承接特效生命周期更新与攻击/击退/组合技反馈绘制。
- board_query_service.gd：棋盘查询服务。
  - 承接边界判定、列表查询、脉冲激活判定与基础拷贝。
- board_render_service.gd：战场渲染服务。
  - 承接网格底图、地块/敌人/箱体/玩家的主层绘制。
  - 承接敌人头顶 HP 数字绘制。
  - 承接信号传播圈层（离散 4 色分层 + 连通区域稀疏数字 + 边界高亮）绘制。
  - 可切换“底图直绘敌人”开关，以兼容 EnemyLayer 节点实体表现。
- board_tactics_service.gd：战术规则服务。
  - 承接八方向集合、A/B 选向规则、邻箱判定与左右侧方向换算。
- enemy_interaction_service.gd：敌人交互服务。
  - 承接敌人位移、链式让位、侧向挤压与冲锋直推流程。
  - 通过回调承接“每次位移伤害”与“角落特例击杀”事件。
- push_flow_service.gd：推箱流程服务。
  - 承接推箱堆叠结算与 A+P/B+P 组合技中的箱体推进流程编排。
- input_mapping_service.gd：输入映射服务。
  - 承接按键到方向向量的统一映射。
- player_indicator_service.gd：玩家彩点提示服务。
  - 承接下回合触发区 A/B/P 判定与玩家身上提示点绘制。
- push_animation_service.gd：推箱动画服务。
  - 承接推箱动画状态启动、逐帧推进与插值进度计算。
- queue_view_model_service.gd：队列视图模型服务。
  - 承接轨道条目与队列明细文本的数据组装。
- turn_resolution_service.gd：回合结算服务。
  - 承接脉冲失败判定、关卡胜利判定与过关切换计划计算。
- ui_text_service.gd：UI 文案服务。
  - 集中维护阶段文本、行动文本与 ETA/延迟提示文案。

### 2.2 entities/
- enemy_base.gd：敌人节点基础脚本。
  - 承接通用导出参数（类型、生命、基础伤害、连击步进）。
  - 承接运行时调试状态展示（HP、连击层数）。
- enemy_melee.gd：近战敌人脚本。
  - 固化近战默认数值（5 血、基础伤害 1、连续命中每次 +1）。
  - 提供加权随机移动决策（逼近/拉开/游走），并支持“贴近后下次远离权重增强”。

### 2.3 ui/
- hud.gd：顶部信息面板文本刷新。
- queue_panel.gd：队列面板容器，转发时间轴与明细更新。
- queue_timeline.gd：轨道绘制核心。
  - 绘制触发区、落点预览、图标、顺序角标、组合连线、颜色图例。
- attack_icon_button.gd / bash_icon_button.gd / push_icon_button.gd：三个行动按钮图标绘制。

## 3. 场景结构

### 3.1 主场景
- scenes/main.tscn：唯一入口场景。
- 根节点 Main（Node2D）挂载 game_state.gd。
- 敌人节点容器：EnemyLayer（Node2D），用于运行时实例化敌人实体场景。
- HUD 与 QueuePanel 已拆为独立子场景并在主场景实例化：
  - scenes/ui/hud_layer.tscn
  - scenes/ui/queue_panel_layer.tscn

### 3.2 实体子场景
- scenes/entities/enemy_base.tscn：敌人基础节点骨架（Visual + DebugLabel）。
- scenes/entities/enemy_melee.tscn：近战敌人子场景（继承 enemy_base，固化近战参数）。

### 3.3 UI 子场景
- scenes/ui/hud_layer.tscn：信息面板与指令按钮层。
- scenes/ui/queue_panel_layer.tscn：轨道与明细面板层。

## 4. 运行时数据流
- 输入层：按钮/快捷键触发下令。
- 状态层：game_state.gd 写入 SignalQueue 并推进回合。
- 结算层：到期指令在触发区融合后执行，更新玩家/敌人/箱体状态。
- 展示层：game_state.gd 汇总数据后更新 HUD 与 QueuePanel，再由 timeline 进行绘制。

## 5. 文档与日志职责
- docs/game_design.md：玩法规则真源（语义约束优先）。
- docs/development_plan.md：里程碑状态、后续计划、执行约束。
- docs/project_structure.md：目录与模块职责说明。
- docs/project_handover_snapshot.md：复杂任务前的交接快照与恢复手册。
- docs/refactor_execution_plan_backup.md：跨会话可持久的重构执行计划备份。
- devlog.md：按时间线记录每次关键改动和验证方式。

## 6. 约定与规范
- 文件名采用 snake_case。
- 脚本类名使用 PascalCase + class_name。
- 关键机制函数保留中文注释，优先解释判定语义与副作用。
- 机制改动必须同步设计文档与开发日志，避免“代码与文档分叉”。
