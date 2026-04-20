# 开发日志（devlog）

## 2026-04-20（目标提示面板收紧：减少底部空白 + 确认按钮上移）

### 变更摘要
- 目标弹窗改为“按内容估算高度”，不再固定偏高尺寸，减少底部空白区。
- 正文区域取消纵向拉伸，避免把确认按钮持续压到卡片底部。
- 进一步收紧视口高度上限，保证小分辨率下按钮与底部轨道保持舒适间距。
- 场景默认值同步下调（卡片默认尺寸与正文字号），降低首帧“面板过大”观感。

### 影响范围
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/ui/hud.gd` 与 `scenes/ui/hud_layer.tscn`：无错误。

## 2026-04-20（目标提示面板适配：尺寸回收与视口上限约束）

### 变更摘要
- 修复目标弹窗“面板过大导致确认按钮被遮挡”的问题。
- 调整为温和自适应策略：
	- 不再按长文本无限增大卡片高度；
	- 根据视口大小对卡片宽高做上限约束；
	- 中英文仅做轻量字号调整，保证信息可读且按钮始终可见。

### 影响范围
- scripts/ui/hud.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/ui/hud.gd`：无错误。

## 2026-04-20（目标提示面板适配：二三关中英文遮挡修复）

### 变更摘要
- 修复二三关开局目标提示在中英文下的遮挡问题。
- `LevelObjective` 弹窗改为语言与文本长度自适应：
	- 英文文案自动放大卡片高度并下调正文字号；
	- 中文长文案同样按长度扩展高度并微调字号。
- 调整弹窗默认布局参数，降低首帧溢出风险：
	- 卡片默认尺寸、标题/副标题字号、正文自动换行与顶部对齐、确认按钮宽度。

### 影响范围
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查上述脚本与场景：无错误。

## 2026-04-20（选关界面收尾：14关溢出修复 + 布局优化）

### 变更摘要
- 修复主菜单在关卡数较多时（如 14 关）超出可视范围的问题：
	- 关卡列表改为 `ScrollContainer` 可滚动容器；
	- 关卡按钮改为横向填充并按关卡数量自适应高度/字号。
- 优化主菜单卡片与语言按钮尺寸，提升窄屏和高关卡数场景下的稳定性与可读性。

### 影响范围
- scenes/ui/hud_layer.tscn
- scripts/ui/hud.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/ui/hud.gd` 与 `scenes/ui/hud_layer.tscn`：无错误。

## 2026-04-20（英文文本收尾：小批-5，通道模式动态文案切换刷新）

### 变更摘要
- 修复语言切换后“通道模式”动态文案未刷新导致的中英混显：
	- 切换语言时会立即按当前模式刷新 `ModeValue`、`ModeToggle`、`ModeExplain`。
- 新增 HUD 内部状态缓存 `_current_fast_mode`，确保刷新时保持模式一致。

### 影响范围
- scripts/ui/hud.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/ui/hud.gd`：无错误。

## 2026-04-20（英文文本收尾：小批-4，关卡定义默认名英文化）

### 变更摘要
- 将关卡定义脚本默认 `level_name` 从中文“新关卡”改为英文 `NewLevel`。
- 避免新建场景关卡时出现未切换的默认中文文本。

### 影响范围
- scripts/levels/level_scene_definition.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/levels/level_scene_definition.gd`：无错误。

## 2026-04-20（英文文本收尾：小批-3，主菜单标题双语 + 语言按钮默认样式统一）

### 变更摘要
- `HUD` 增补主菜单标题本地化：
	- 中文显示“信号方块”；
	- 英文显示 `SIGNAL BOX`。
- `hud_layer.tscn` 语言按钮默认文本统一为 `中文/English`，避免首帧样式与运行时不一致。

### 影响范围
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查上述脚本与场景：无错误。

## 2026-04-20（英文文本收尾：小批-2，语言按钮恢复中文/English样式）

### 变更摘要
- 按需求将主菜单语言按钮恢复为固定混合样式：`中文/English`。
- 仅按钮保留中英同显；其余文本继续按当前语言单独显示。

### 影响范围
- scripts/ui/hud.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/ui/hud.gd`：无错误。
- 文本检索确认 `scripts/ui/hud.gd` 中按钮文案为 `中文/English`，且无 `Switch Language`/`切换语言` 残留。

## 2026-04-20（英文文本收尾：超小批-1，去除语言按钮中英同显）

### 变更摘要
- 修复主菜单语言按钮文案：不再同时显示中英文。
- 现行为：
	- 中文模式显示“切换语言”；
	- 英文模式显示“Switch Language”。

### 影响范围
- scripts/ui/hud.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/ui/hud.gd`：无错误。

## 2026-04-20（英文文本收尾：第一批，HUD/主菜单双语主干）

### 变更摘要
- HUD 本地化主干接入：
	- `main menu` 语言切换按钮不再只改本地变量，改为驱动 `LocalizationService` 全局语言状态；
	- 新增 HUD 固定文案统一刷新逻辑，覆盖提示按钮、命令区提示、模式说明、行动顺序、组合技说明、目标弹窗、通关弹窗按钮等。
- HUD 动态文案双语化：
	- `update_compact` 的回合/阶段/剩余回合文本接入中英文；
	- `update_channel_mode` 的快速/正常通道说明接入中英文；
	- 主菜单底部提示、关卡目标副标题、通关副标题接入中英文。
- 英文布局适配（防超框）：
	- 命令区 `SendHintLabel` 与 `AbbrHintLabel` 启用自动换行；
	- `AbbrHintLabel` 字号微降（14 -> 13）；
	- 英文模式下自动下调部分说明字号，避免挤压。

### 影响范围
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查以上脚本与场景：无错误。

## 2026-04-19（关卡制作稳定性修复：通关判定 + P+P 规则 + 棋盘缩放）

### 变更摘要
- 通关判定健壮化：
	- 敌人目标不再因“初始无敌人”而直接达成；
	- 箱子目标不再因“无目标格”而直接达成；
	- `either` 模式仅在有效子目标真正达成时通关。
- `P+P` 规则修复并增强：
	- 穿墙推进按“墙占一格体积”语义修正推进预算；
	- 满足“先走 1 格再遇墙”时可出现额外 1 格推进；
	- 接入与既有一致的挤压敌人逻辑（含挤压伤害/击败反馈）。
- 棋盘显示稳健化：
	- 场景关卡坐标会在加载时自动归一化到紧凑边界，避免关卡放置偏移导致棋盘过小或出屏；
	- 棋盘最小缩放阈值下调，支持更大关卡完整显示。

### 影响范围
- scripts/core/turn_resolution_service.gd
- scripts/core/game_state.gd
- scripts/core/push_flow_service.gd
- scripts/levels/level_scene_adapter.gd
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（关卡编辑器修正：标记居中显示 + 场景列表实时增删）

### 变更摘要
- `LevelMarker` 新增居中绘制能力：
	- 标记默认显示在格子中心，编辑时视觉对齐更直观；
	- 坐标仍保持网格交点语义，不影响运行时转换。
- `LevelRepository` 调整加载策略：
	- 当 `scenes/levels` 有场景关卡时，仅使用场景关卡列表；
	- 删除场景后下次运行会立即从列表移除，不再出现“残留注册”。
	- 仅在场景目录为空时回退旧 `level_data.gd`。
- 主菜单关卡按钮简化为 `L1/L2/...`，不再显示关卡名称。

### 影响范围
- scripts/levels/level_marker.gd
- scripts/levels/level_repository.gd
- scripts/ui/hud.gd
- docs/scene_level_editor_workflow.md
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（关卡编辑器增强：编辑器网格可视化 + 自动顺序）

### 变更摘要
- `LevelSceneDefinition` 新增编辑器可视化绘制：
	- 大范围网格线（可调范围）；
	- 可行走区域预览（含默认矩形回退）；
	- `board_hint_size` 边框提示。
- 新增关卡顺序字段：`level_order`。
- `LevelRepository` 场景关卡排序规则升级：
	- 先按 `level_order` 升序；
	- 同序时按场景路径排序。
- 场景关卡仍自动扫描 `res://scenes/levels/*.tscn`，无需手工注册到主菜单。

### 影响范围
- scripts/levels/level_scene_definition.gd
- scripts/levels/level_repository.gd
- scenes/levels/level_01_scene.tscn
- docs/scene_level_editor_workflow.md
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（关卡编辑器第一批：场景关卡加载 + 标记子场景 + 可行走边界掩码）

### 变更摘要
- 新增场景化关卡基础链路：
	- 新增 `LevelRepository`，运行时优先读取 `res://scenes/levels/*.tscn`；
	- 保留 `level_data.gd` 旧关卡兜底兼容。
- 新增关卡定义与场景适配器：
	- `LevelSceneDefinition` 提供关卡元数据导出字段；
	- `LevelSceneAdapter` 将场景中的标记节点转换为运行时关卡字典。
- 新增可实例化标记子场景（可在 Godot 场景编辑器内摆放）：
	- 玩家、敌人、箱子、目标、原点、墙、可行走格。
- 新增可行走边界掩码 `playable_cells`：
	- `BoardQueryService.in_bounds` 支持掩码判定并缓存查找；
	- 棋盘渲染与延迟圈层绘制支持掩码边界；
	- 布局尺寸改为基于可行走边界包围盒。
- 统一多处服务的边界判定到 `BoardQueryService`，减少矩形硬编码分叉。

### 新增文件
- scripts/levels/level_scene_definition.gd
- scripts/levels/level_marker.gd
- scripts/levels/level_scene_adapter.gd
- scripts/levels/level_repository.gd
- scenes/level_markers/player_marker.tscn
- scenes/level_markers/enemy_marker.tscn
- scenes/level_markers/box_marker.tscn
- scenes/level_markers/goal_marker.tscn
- scenes/level_markers/origin_marker.tscn
- scenes/level_markers/wall_marker.tscn
- scenes/level_markers/playable_cell_marker.tscn
- scenes/levels/level_01_scene.tscn
- docs/scene_level_editor_workflow.md

### 影响范围
- scripts/core/game_state.gd
- scripts/core/board_query_service.gd
- scripts/core/board_render_service.gd
- scripts/core/board_occupancy_service.gd
- scripts/core/board_tactics_service.gd
- scripts/core/enemy_interaction_service.gd
- scripts/core/push_flow_service.gd
- scripts/core/player_indicator_service.gd
- 以及上述新增场景/脚本文件

### 验证方式
- `get_errors` 检查新增与受影响脚本/场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（Esc 双向切换菜单/关卡 + R重开提示补充）

### 变更摘要
- 调整主菜单 `Esc` 行为：
	- 在关卡中按 `Esc` 打开主菜单；
	- 若该菜单是由关卡内 `Esc` 打开，再按一次 `Esc` 可返回刚才的关卡继续。
- 保持“启动进入主菜单”与“通关后点击主菜单”为不可直接 `Esc` 返回，避免无上下文恢复。
- 指令区快捷提示补充 `R`：
	- 更新为 `Z：撤销信号    R：重开本关    WASD：移动`。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（主菜单选关 + 全屏通关面板）

### 变更摘要
- 新增主菜单流程：启动后先进入主菜单，可直接选择关卡进入。
- 新增全屏通关面板：通关时显示居中大卡片，不再依赖顶部小字提示。
- 通关面板新增两个按钮：
	- `下一关`：进入下一关（最后一关后按原逻辑回到第 1 关）；
	- `主菜单`：返回主菜单。
- 游戏内新增 `Esc` 快捷返回主菜单。
- 从主菜单重新进入任意关卡时，会调用关卡初始化流程，确保从该关初始状态开始。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（墙体落地 + P+P 融合实现）

### 变更摘要
- 关卡数据新增墙体布局（L1-L3），为后续关卡设计与交互验证提供基础地形。
- 接入 `P+P` 融合配方，并纳入触发区融合链路与结算显示（`执行信号` 里可显示 `P+P`）。
- `P+P` 规则实现：
	- 对相邻箱体执行两段推进；
	- 在第 0/1 段遇墙时可“穿过该墙再前进一段”；
	- 第 2 段之后遇墙不再追加效果（按常规阻挡停止）；
	- 前方受阻时会给出失败状态文案。

### 影响范围
- scripts/core/command_merge_service.gd
- scripts/core/push_flow_service.gd
- scripts/core/game_state.gd
- scripts/core/level_data.gd
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（发送引导强化 + Z撤销本回合信号）

### 变更摘要
- 指令区在技能按钮下新增更醒目的发送引导：
	- “点击图标发送信号”；
	- “A/B/P 只是信号缩写，不是按键”。
- 新增 `Z` 撤销功能：
	- 可删除“本回合已发送”的最近一条信号（攻击/击退/推箱）；
	- 按几次撤销几条；
	- 撤销后会返还该信号本回合发送次数。
- 原有每回合限次机制保持不变：撤销会立即影响按钮可用性（可再次发送时自动解灰）。

### 影响范围
- scripts/core/signal_queue.gd
- scripts/core/game_state.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（指令CD：每回合限次 + 快速通道双次发送）

### 变更摘要
- 新增“每回合每种信号发送次数上限”：
	- 正常通道：`A/B/P` 每种每回合最多发送 1 次；
	- 快速通道（辅助模式）：`A/B/P` 每种每回合最多发送 2 次。
- 次数会在进入下一回合下令阶段时自动恢复。
- 当某种信号达到当回合上限：
	- 对应按钮自动置灰；
	- 继续尝试发送会给出状态提示（提示下回合恢复）。
- 左侧模式面板文案强化“快速通道是辅助模式”定位，并补充 `Q` 切换引导与模式解释。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（快通道模式化 + 左侧模式面板 + 用词修正）

### 变更摘要
- 用词修正：
	- 回合无信号时改为“本回合未发送信号，可继续下令。”
	- 回合有信号时改为“执行信号：...”（不再使用“释放”）。
- 快通道重构为“全局辅助模式”而非次数/意图开关：
	- 按 `Q` 在“正常通道/快速通道”之间切换；
	- 快速通道下，发送的全部指令都会在下一回合执行；
	- 正常通道下，发送延迟仍由距离决定。
- 新增左侧独立模式 UI 面板（不再挤进顶部状态栏）：
	- 显示当前模式（快速/正常）；
	- 动态显示 `Q` 的切换提示（正常时显示“切换快速通道”，快速时显示“切换正常通道”）；
	- 显示快速通道解释；
	- 行动顺序说明从指令按钮区域迁移到该面板。
- 顶部状态栏移除“快通道”字段显示。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查上述脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（UI反馈修正：结算降噪 + 按钮文案 + HP回显 + 顺序说明）

### 变更摘要
- 回合结算状态改为“仅展示本回合释放的信号组合”，不再把融合/命中/失败细节直接展示给玩家：
	- 示例格式：`释放信号：A+P;B`。
- 指令文案统一为括号热键风格：
	- `攻击(A)`、`击退(B)`、`推箱(P)`（含按钮 tooltip 与轨道图例）。
- 恢复敌人 HP 可见性：
	- 敌人头顶标签重新显示，但只保留 `HP:x`，不再展示 `ST/ATK/SG` 等调试缩写。
- 提升玩家相关提示图标可读性：
	- 玩家身上 A/B/P 彩点和攻击/击退预览范围提亮，降低“太透明/太暗”问题。
	- 三个指令按钮图标底色提亮，并提高禁用态透明度。
- 在三枚指令按钮下方新增“每回合行动顺序”说明文本：
	- 玩家：移动 -> 响应信号 -> 敌人：移动 -> 攻击/推箱 -> 玩家：发送新的信号和下一轮移动指令。

### 影响范围
- scripts/core/game_state.gd
- scenes/ui/hud_layer.tscn
- scripts/ui/queue_timeline.gd
- scripts/ui/attack_icon_button.gd
- scripts/ui/bash_icon_button.gd
- scripts/ui/push_icon_button.gd
- scripts/core/player_indicator_service.gd
- scripts/entities/enemy_base.gd
- scenes/entities/enemy_melee.tscn
- scenes/entities/enemy_pusher.tscn
- devlog.md

### 验证方式
- `get_errors` 覆盖上述脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（UI最终向精简：4格轨道 + HUD减噪 + 敌人去调试化）

### 变更摘要
- 顶部 HUD 精简为“回合 / 阶段 / HP / 快通道概念 / 状态短句”：
	- 去掉关卡名显示；
	- 去掉“剩余：无限制”占位（仅有限时关卡显示剩余回合）；
	- 快通道字段保留概念但不显示数字。
- 清理快捷键噪声：
	- 开局状态短句不再包含 `X/C/Z` 键位说明；
	- 轻教程中的快通道提示不再直接提示按键。
- 敌人阶段总结改为结果式短句，移除“逼近/拉开/游走/待机”等内部术语。
- 信号轨道改为固定 4 格，并强化单格承载：
	- 单格可见图标上限提升；
	- 图例从字母标签改为“攻击 / 击退 / 推箱”；
	- 轨道说明文案改为玩家导向短句。
- 队列明细默认彻底收起，移除空白占位；轨道可见高度上调。
- 关闭敌人头顶调试缩写显示（`melee/ST/ATK/SG`），敌人场景默认不显示调试标签。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- scripts/ui/queue_timeline.gd
- scenes/ui/queue_panel_layer.tscn
- scripts/entities/enemy_base.gd
- scenes/entities/enemy_melee.tscn
- scenes/entities/enemy_pusher.tscn
- scripts/core/level_data.gd
- devlog.md

### 验证方式
- `get_errors` 检查上述脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（UI第二批：首关轻教程提示接入）

### 变更摘要
- 在首关接入轻教程提示（一次性触发，不刷屏）：
	- 首次进入下令阶段：提示“先下令再移动触发”；
	- 首次队列非空：提示“轨道最左侧是触发区”；
	- 满足延迟条件时：提示“Q 快通道可压缩到下一回合”。
- HUD 增加独立提示行（HintLabel），与状态短句分离，避免信息互相覆盖。
- 保持机制零改动：仅新增提示逻辑，不改变指令、敌人或战斗数值。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（UI第一批：结构化HUD + 队列明细折叠）

### 变更摘要
- 将顶部信息区从“长文本调试串”改为结构化 HUD：
	- 关卡 / 回合 / 阶段
	- HP 进度条 + 当前/最大生命
	- 快通道与剩余回合
	- 独立状态短句（超长自动截断）
- 队列区改为“玩家模式优先”：
	- 保留信号轨道 Timeline；
	- 队列明细文本默认隐藏；
	- 新增 `F3` 调试开关，可随时展开/收起队列明细。
- `game_state` 的 `_update_ui` 改为调用 HUD 结构化接口，不再拼接大段操作说明文本。

### 影响范围
- scripts/ui/hud.gd
- scenes/ui/hud_layer.tscn
- scripts/ui/queue_panel.gd
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors` 检查以上脚本与场景：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（pusher 推箱时序修正：去掉空转回合）

### 变更摘要
- 修复 pusher 在“贴箱远离到距离 2”后仍会额外空转 1 回合的问题。
- 现逻辑改为：当 pusher 在距离 1 分支远离后正好达到距离 2，会在同一回合直接置位 `push_intent` 与 `prepare_push`，确保下一回合立即执行推箱。

### 影响范围
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd`：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（pusher 准备态回归修复）

### 变更摘要
- 修复 pusher 在“贴箱后远离到距离 2”时不再产生推箱意图的问题。
- 根因是距离为 2 的准备态判定误用了空移动候选数组，导致可执行推箱计划被错误判定为不可执行。
- 现改为使用当前敌人移动候选参与准备态判定，恢复“距离 2 -> 准备 -> 下回合推箱”的循环。

### 影响范围
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd`：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（pusher 图标去方向化 + 卡墙死等修复）

### 变更摘要
- 调整 pusher 视觉语义，移除“箭头”误导：
	- 场景标识由右箭头改为无方向菱形；
	- 回合内 `push_intent` 头顶标由三角改为方形徽记。
- 修复 pusher 在“箱子不可继续远离目标（如贴墙）”时的死等问题：
	- 不再反复保持 `push_intent=true` 原地等待；
	- 当距离为 2 但下一回合无法合法执行推箱时，转为重定位移动；
	- 仅在可执行推箱时才进入“准备推箱”状态。

### 影响范围
- scripts/core/game_state.gd
- scenes/entities/enemy_pusher.tscn
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd` 与 `enemy_pusher.tscn`：无错误。
- Headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-19（推箱敌人接入：pusher）

### 变更摘要
- 接入 `pusher` 敌人类型到主流程：支持类型解析、场景实例化、数值分派（2 HP / 0 伤害 / 无连击增伤）。
- 在敌人阶段新增推箱行为链：
	- 距离箱子为 2 时进入“下回合推箱”准备；
	- 准备回合执行时，若可达推位则先移动再推箱；
	- 距离箱子为 1 时优先远离箱子，避免与箱子贴身停滞。
- 推箱语义与玩家一致：仅推动相邻箱子 1 格，目标格不可为墙/箱/敌人/玩家。
- 新增推箱意图黄标：`push_intent` 显示为敌人头顶黄色标识；近战红色攻击意图保持不变。
- 更新关卡 1：在 `enemy_spawns` 中加入 `pusher`（位置 `(4,2)`）。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/level_data.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd` 与 `level_data.gd`：无错误。
- 本地 headless 回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 可正常完成。

## 2026-04-18

### 变更摘要
- 初始化项目文档体系。
- 固化“即时移动 + 延迟行动”的核心规则。
- 建立分阶段开发计划和目录结构约定。

### 影响范围
- docs/game_design.md
- docs/development_plan.md
- docs/project_structure.md
- devlog.md

### 验证方式
- 文档可被直接用于后续实现。
- 规则描述与会话确认一致：每回合必须移动，行动可不下达，行动延迟结算。
- 目录结构定义可直接映射到 Godot 资源树。

## 2026-04-18（代码阶段）

### 变更摘要
- 新增主场景与核心脚本骨架，完成“移动即时 + 行动延迟 + 指令队列 + 快通道”闭环。
- 新增 3 个首版关卡数据（推箱运输，机关时序压力）。
- 新增 HUD 与队列面板，显示回合、阶段、队列执行顺序、快通道剩余次数。
- 配置 `run/main_scene` 指向新主场景。

### 影响范围
- scenes/main.tscn
- scripts/core/game_state.gd
- scripts/core/signal_queue.gd
- scripts/core/level_data.gd
- scripts/ui/hud.gd
- scripts/ui/queue_panel.gd
- project.godot
- devlog.md

### 验证方式
- 使用 Problems 扫描脚本与场景：无语法或配置错误。
- 核心规则已在代码中落地：
	- 每回合必须先移动。
	- 非移动行动进入延迟队列。
	- 删除指令也通过延迟执行。
	- 快通道按关卡固定次数生效。

## 2026-04-18（验证与计划同步）

### 变更摘要
- 将 docs/development_plan.md 勾选状态同步到当前真实进度（阶段 B-E 完成）。
- 尝试通过 Godot MCP 运行场景，记录到连接重置问题。
- 使用本地 Godot headless 模式进行替代加载验证。
- 修正文档结构清单，使其与当前实际文件一致，并标注后续拆分计划。
- 设置项目窗口尺寸为 1280x960，确保队列面板完整可见。

### 影响范围
- docs/development_plan.md
- docs/project_structure.md
- project.godot
- devlog.md

### 验证方式
- `get_errors` 扫描核心脚本与场景：无错误。
- Headless 启动项目无报错输出。
- MCP 运行异常已记录，可在后续恢复后再次做编辑器内回归。

## 2026-04-18（错误修复与文档清晰化）

### 变更摘要
- 修复 `game_state.gd` 中 `distance` 的类型推断报错，改为显式 `int`。
- 重构 `docs/development_plan.md` 的状态表达，新增图例与阶段快照，明确 `[x]/[>]/[ ]` 含义。
- 使用 Godot MCP 进行编辑器侧验证：停止已有运行实例后重新启动场景并确认运行中。

### 影响范围
- scripts/core/game_state.gd
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd`：无错误。
- MCP 调用：`stop_scene` -> `run_scene` -> `is_playing`，结果为 `playing: true`。

## 2026-04-18（渲染与布局基础修复）

### 变更摘要
- 为降低黑条闪烁风险，默认渲染方法切换为 `compatibility`，并显式启用 VSync。
- 重构主场景布局逻辑：棋盘区改为随窗口尺寸自动居中，HUD 与队列面板改为自适应宽度与底部停靠。
- 重新规划 `development_plan.md` 的阶段状态语义，区分“已实现”与“已验证”，避免误解为已全面完成。

### 影响范围
- project.godot
- scripts/core/game_state.gd
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查相关文件：无错误。
- Godot MCP 运行时检查：`clear_console_log` -> `run_scene` -> `mcp_get_errors` 返回 0 错误。
- 运行状态检查：`is_playing` 返回 `playing: true`。

## 2026-04-18（按建议回退驱动配置）

### 变更摘要
- 按用户建议移除 `project.godot` 中 `rendering_device/driver.windows="d3d12"` 强制配置，回退为引擎默认驱动路径。

### 影响范围
- project.godot
- devlog.md

### 验证方式
- `get_errors` 检查 `project.godot`：无错误。
- `grep_search` 确认配置已移除（仅保留 `renderer/rendering_method`）。
- Godot MCP 重新运行场景后 `mcp_get_errors` 返回 0 错误。

## 2026-04-18（推箱方向与UI基础重排）

### 变更摘要
- 推箱改为“仅按角色面朝方向推动”，不再在箱子附近四向任意推。
- 新增指令按钮区，当前仅保留一个方块按钮 `推箱`（后续再扩展其他按钮）。
- 重做窗口布局：棋盘区域按窗口自适应缩放并居中，右侧单列放置“指令按钮 + 队列面板”，减少下方面板占用。
- 队列文本改为显示“到达回合 + 剩余回合”，提高可读性。
- 项目增加拉伸模式设置（canvas_items + expand），用于窗口缩放适配。

### 影响范围
- scripts/core/game_state.gd
- scenes/main.tscn
- project.godot
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查脚本/场景/配置：无错误。
- Godot MCP：`run_scene` 后 `mcp_get_errors` 返回 0 错误，`is_playing` 返回 true。

## 2026-04-18（Variant 推断警告修复）

### 变更摘要
- 修复 `game_state.gd` 与 `signal_queue.gd` 中局部变量 `:=` 推断导致的“Variant 推断警告（按错误处理）”风险。
- 将相关局部变量统一改为显式类型声明（如 `Vector2`、`Vector2i`、`float`、`int`、`String`、`Dictionary`、`Array[Dictionary]`）。
- 保持既有玩法逻辑不变，仅做类型声明硬化，避免再次触发同类解析错误。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/signal_queue.gd
- devlog.md

### 验证方式
- `get_errors` 检查核心脚本：无错误。
- headless 启动：`Godot_v4.6.2-stable_win64.exe --headless --quit` 正常结束。
- Godot MCP 运行验证：`run_scene(res://scenes/main.tscn)` 后 `is_playing = true`，`mcp_get_errors = 0`。

## 2026-04-18（延迟手感文案澄清 + 取消回合上限）

### 变更摘要
- 将行动延迟反馈改为可直接理解的文字：
	- 0 回合：当前回合结算立刻执行。
	- 1 回合：再移动 1 次后执行。
- 队列 ETA 文案从“本回合/几回合后”改为“当前结算立刻执行/再移动 N 次后结算”。
- 回合上限改为可关闭，并将现有三关 `max_turns` 设为 `0`（无限制）。
- HUD 中“剩余回合”在无上限时显示为“无限制”。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/level_data.gd
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查相关脚本与文档：无错误。
- Godot MCP：`run_scene(res://scenes/main.tscn)` 后 `is_playing = true`。
- Godot MCP：`mcp_get_errors` 返回 `0 error(s)`。

## 2026-04-18（推箱交互修正 + 延迟规则改为配置驱动）

### 变更摘要
- 修正推箱指令语义：不再在下达时记录方向，改为“到达执行时检测相邻箱子并推动”。
- 推箱执行规则改为邻接交互：玩家只要在箱子旁边即可推动；若存在多个可推动目标则报“无法自动判定”。
- 延迟规则由“写死公式”改为“关卡配置驱动”：
	- 默认模式 `fixed`：使用 `fixed_delay_turns`。
	- 可选模式 `distance_table`：按距离映射表取延迟（细节待后续共同定案）。
- 文档同步：行动名改为 `PUSH_INTERACT`，并注明延迟规则已改为配置驱动。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/level_data.gd
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查核心脚本与文档：无错误。
- Godot MCP：`run_scene(res://scenes/main.tscn)` 后 `is_playing = true`。
- Godot MCP：`mcp_get_errors` 返回 `0 error(s)`。

## 2026-04-18（关卡去墙 + 黄色提示重做）

### 变更摘要
- 重构三关关卡数据：先移除所有墙体，降低路径阻塞，便于验证核心时序手感。
- 黄色标志改为“可推箱交互高亮”：不再显示面朝方向箭头，改为高亮当前可推动的相邻箱子。
- 推箱判定与渲染提示统一为同一套候选逻辑，避免“看得见和判定不一致”。
- HUD 提示同步更新为“黄色高亮=当前可推动箱子”。

### 影响范围
- scripts/core/level_data.gd
- scripts/core/game_state.gd
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查脚本与文档：无错误。
- Godot MCP：`run_scene(res://scenes/main.tscn)` 后 `mcp_get_errors` 返回 `0 error(s)`。
- 检索确认：三关 `walls` 均为空数组，且脚本存在 `_get_push_candidate_dirs` 统一候选逻辑。

## 2026-04-18（运行告警 5 项修复）

### 变更摘要
- 修复渲染红字：将 `project.godot` 的 `renderer/rendering_method` 从 `compatibility` 调整为 `forward_plus`，消除“compatibility 回退到 Forward+”提示。
- 修复 GDScript 未使用变量警告：移除 `_execute_command` 中未使用的局部变量 `payload`。
- 修复 GDScript 参数遮蔽警告：`_compute_delay(position)` 与 `_compute_delay_by_distance_table(position)` 的参数名改为 `source_cell`。
- 修复 GDScript 未使用参数警告：`_action_to_text` 的 `payload` 改为 `_payload`。

### 影响范围
- project.godot
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd` 与 `project.godot`：无错误。
- Godot MCP 清空日志后运行主场景：`mcp_get_errors(include_warnings=true)` 返回 0。
- 控制台确认渲染路径为 `Forward+`，未再出现 compatibility 回退红字。

## 2026-04-18（容器 Label 自动换行配置警告修复）

### 变更摘要
- 修复 Godot 节点配置警告：容器中的 Label 开启自动换行时缺少自定义最小尺寸。
- 在 `InfoLabel` 与 `QueueLabel` 上补充 `custom_minimum_size = Vector2(1, 0)`，满足容器布局约束。

### 影响范围
- scenes/main.tscn
- devlog.md

### 验证方式
- `get_errors` 检查 `main.tscn`：无错误。
- 文本检索确认两个 Label 都已配置 `custom_minimum_size`。
- Godot MCP 运行主场景后 `mcp_get_errors(include_warnings=true)` 返回 0。

## 2026-04-18（推箱高亮显示时机调整）

### 变更摘要
- 调整黄色高亮显示规则：不再“靠近箱子就显示”。
- 现在仅在“本回合存在到达并待执行的推箱指令”时，才显示黄色高亮。
- 且只有当前存在可推动目标时才绘制高亮，避免出现与实际执行不一致的提示。
- HUD 与状态文案同步更新为新规则说明。

### 影响范围
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd`：无错误。
- 检索确认新增 `_has_due_push_command_this_turn()` 且已接入 `_draw()` 判断。
- Godot MCP 运行主场景后 `mcp_get_errors(include_warnings=true)` 返回 0。

## 2026-04-18（全屏适配与主界面布局重排）

### 变更摘要
- 调整布局为“上方信息+指令、下方整行队列、中间棋盘”。
- 队列面板改为底部全宽，不再缩在右下角，方便后续扩展为一排队列显示。
- 棋盘计算区域改为夹在上方与下方区域之间，保证视觉居中。
- 放宽棋盘缩放上限（`MAX_TILE_SIZE` 提升），全屏/大窗口下棋盘可继续放大，不再卡在接近 1280x960 的观感。
- 项目配置增加 `window/size/resizable=true`，确保窗口尺寸变化时可正常触发布局与缩放。

### 影响范围
- scripts/core/game_state.gd
- scenes/main.tscn
- project.godot
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd`、`main.tscn`、`project.godot`：无错误。
- 运行时 `mcp_get_errors(include_warnings=true)` 返回 0。
- 检索确认：`queue_container` 改为底部全宽，`board_area_bottom` 使用队列顶部作为边界。

## 2026-04-18（阶梯延迟函数 + 图标轨道队列 + 全屏渲染修正）

### 变更摘要
- 按确认方案启用阶梯延迟函数（距离分段映射延迟），并切换三关 `delay_mode` 为 `stair`。
- 队列展示改为“图标轨道”形式：左侧触发区、每回合左移 1 格、进入触发区后本回合结算触发。
- 新增 `QueueTimelineView` 绘制大图标轨道（当前含推箱图标，删除图标兼容保留）。
- 轨道可视范围收敛为 8 格，提升图标尺寸与可读性。
- 保留底部明细文本作为开发期辅助读数，便于核对触发时机。
- 修正渲染配置：移除 `d3d12` 强制驱动，改为 `forward_plus`，用于排查全屏黑条异常。
- 记录已确认但待实现规则：单回合最多执行 2 条指令，按顺序执行，超额吞掉不顺延。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/level_data.gd
- scripts/ui/queue_panel.gd
- scripts/ui/queue_timeline.gd
- scenes/main.tscn
- project.godot
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查核心脚本与文档：无错误。
- Godot MCP 清空日志并运行主场景后：`mcp_get_errors(include_warnings=true)` 返回 0。
- 检索确认：新增 `_compute_delay_by_stair()` 与 `QueueTimelineView`，队列更新改为 `update_timeline()`。
- `project.godot` 已无 `d3d12` 强制项，渲染方式为 `forward_plus`。

## 2026-04-18（图标队列升级与渲染回归核查）

### 变更摘要
- 新增 `QueueTimelineView`（`Control` 绘制）用于显示大图标节奏轨道，不再依赖字母轨道文本。
- 主场景队列区改为 `QueueVBox` 结构：上方图标轨道、下方明细文本，便于后续继续扩展多指令图标。
- `GameState` 改为向队列面板传递结构化 timeline 数据（id/type/eta），并将轨道可视范围下调到 8 格。
- 延迟模式保持为阶梯函数，并在关卡配置中明确阶梯参数。
- 渲染配置回归核查：移除 `d3d12` 强制项，显式 `forward_plus`，用于减少全屏模式下黑条相关不确定因素。

### 影响范围
- scripts/ui/queue_timeline.gd
- scripts/ui/queue_panel.gd
- scenes/main.tscn
- scripts/core/game_state.gd
- scripts/core/level_data.gd
- project.godot
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查上述脚本/场景/配置/文档：无错误。
- Godot MCP：`mcp_get_errors(include_warnings=true)` 返回 0。
- 检索确认：`project.godot` 中仅保留 `renderer/rendering_method="forward_plus"`，无 `d3d12` 强制行。

## 2026-04-18（信号轨道细化 + 推箱按钮图标 + 明细可滚动）

### 变更摘要
- 推箱指令按钮改为图标按钮，样式与轨道中的推箱图标保持一致。
- 信号轨道触发区改为最左侧格位，去除触发区左侧的空白预留格。
- 队列明细区由 `Label` 改为 `RichTextLabel`，支持滚轮滚动查看长列表。
- 调整队列区布局占比：轨道固定展示高度，明细区可扩展，避免第三行内容被截断。
- 文档同步：将“节奏轨道”统一命名为“信号轨道”，并更新目录结构文档中的 UI 脚本清单。

### 影响范围
- scripts/ui/push_icon_button.gd
- scenes/main.tscn
- scripts/ui/queue_panel.gd
- scripts/ui/queue_timeline.gd
- scripts/core/game_state.gd
- docs/game_design.md
- docs/development_plan.md
- docs/project_structure.md
- devlog.md

### 验证方式
- `get_errors` 检查上述脚本与场景：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- Godot MCP：`mcp_get_errors(include_warnings=true)` 返回 `0 error(s)`。

## 2026-04-18（移动驱动回合 + 触发区融合框架 + 取消2条上限）

### 变更摘要
- 文档先行更新：回合顺序改为“移动 -> 结算历史信号 -> 下令”，并明确本回合下令最早下一回合触发。
- 快通道语义重定义：不再支持 0 回合立即执行，最短触发回合固定为下一回合。
- CD 策略同步：仅预留 CD 框架接口，当前不启用具体 CD 数值规则。
- 核心流程改造：行动阶段支持连续下达多条指令；方向键输入用于推进到下一回合，不再依赖手动跳过。
- 新增触发区融合框架：同回合到达且同类型指令在结算前聚合为融合容器（保留来源 ID 与层数），为后续“新技能配方”预留入口。
- 轨道显示移除“2 条封顶”的隐式限制：单格图标改为动态网格排布，支持显示更多同格指令并保留溢出计数。

### 影响范围
- docs/game_design.md
- docs/development_plan.md
- scripts/core/game_state.gd
- scripts/ui/queue_panel.gd
- scripts/ui/queue_timeline.gd
- devlog.md

### 验证方式
- `get_errors` 检查变更脚本与文档：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- Godot 编辑器侧：`run_scene(res://scenes/main.tscn)` 可正常启动场景。

## 2026-04-18（触发区最左格回显修复）

### 变更摘要
- 修复轨道观感问题：指令到达触发区后立即执行并出队，导致左侧触发格看不到图标。
- 在回合结算后新增“本回合已触发指令回显”条目：以 `eta=0` 回填到信号轨道触发格，确保玩家能看到指令确实进入最左格。
- 当玩家开始下达新指令时，回显条目清空，避免与下一批待触发队列混淆。

### 影响范围
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- Godot 编辑器侧：`run_scene(res://scenes/main.tscn)` 可正常启动场景。

## 2026-04-18（执行框语义修正：显示下一次移动后触发）

### 变更摘要
- 修正信号轨道显示语义：下令阶段最左格不再显示“已执行回显”，而是显示“下一次移动后将触发”的指令。
- 移除上一轮新增的“本回合已执行回显条目”，避免把已执行指令误显示在执行框中。
- 新增轨道 ETA 计算基准：下令阶段使用 `turn+1` 作为显示基准，使玩家在决策移动与下令时看到“下一步会执行什么”。
- 同步提示文案：HUD 与轨道标题均明确“最左格=下一次移动后触发”。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/queue_timeline.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd` 与 `queue_timeline.gd`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- 本轮未调用编辑器内场景运行，避免留下运行中的场景实例。

## 2026-04-18（信号轨道下令落点预览高亮）

### 变更摘要
- 在下令阶段新增“当前下令落点预览”：轨道使用独立颜色高亮“如果现在下令，指令会落入哪一格”。
- 落点预览与当前延迟/快通道意图联动：切换快通道后，高亮格位会即时更新。
- 轨道增加“当前下令落点”文字标注，提升可读性。
- 文档同步：在设计文档与开发计划中加入该可视化能力说明。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/queue_timeline.gd
- scripts/ui/queue_panel.gd
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查上述脚本与文档：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- 本轮未调用编辑器内场景运行，避免留下运行中的场景实例。

## 2026-04-18（queue_timeline 整数除法告警修复）

### 变更摘要
- 修复 `queue_timeline.gd` 中图标网格分行计算触发的 `INTEGER_DIVISION` 告警。
- 将 `row` 计算改为显式浮点除法后取整，避免隐式整数除法警告。

### 影响范围
- scripts/ui/queue_timeline.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `queue_timeline.gd`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。

## 2026-04-18（推箱执行动画 + 移动后短间隔）

### 变更摘要
- 新增推箱执行动画：推箱触发后先短暂停顿，再看到箱体滑动到目标格。
- 推箱执行链路改为动画驱动：结算阶段按“动画播放完成后再提交箱体坐标”的顺序推进，避免“玩家与箱子同步瞬移”的观感。
- 融合推箱（xN）按顺序逐次播放动画与结算结果，提升动作可读性。
- 文档同步：在设计文档与开发计划中加入“推箱执行动画”说明。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd`、`game_design.md`、`development_plan.md`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- 本轮未调用编辑器内场景运行，避免留下运行中的场景实例。

## 2026-04-18（推箱动画闪烁修复 + 融合推箱占位语义对齐）

### 变更摘要
- 修复推箱动画闪烁：将箱体坐标提交时机前移到动画结束判定内部，避免“动画结束到坐标提交”之间出现一帧原位置回闪。
- 清理动画结束状态：动画关闭时同步重置动画来源/目标缓存，减少残留状态影响。
- 对齐融合推箱占位语义：当同类型推箱融合触发时，当前先按“单次推箱”执行，等待后续定义真正融合技能效果。

### 影响范围
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- 本轮未调用编辑器内场景运行，避免留下运行中的场景实例。

## 2026-04-18（黄线时机修正 + queue_panel 参数报错修复）

### 变更摘要
- 修正黄线指示显示时机：仅在“下令阶段”启用，并且仅当触发区存在“下回合将触发的推箱指令”时显示。
- 避免黄线在移动/结算阶段出现，消除“推箱动画前偶发先亮黄线”的误导反馈。
- 修复 `queue_panel.gd` 静态检查报错（`update_timeline` 参数数量不一致）：改为先 3 参更新轨道，再单独设置预览 ETA。
- 在 `queue_timeline.gd` 新增 `set_preview_eta()`，用于兼容调用与明确职责。
- 同步 HUD 操作文案与设计文档中黄色指示的语义描述。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/queue_panel.gd
- scripts/ui/queue_timeline.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 全项目扫描后复检关键文件：
	- `scripts/core/game_state.gd` 无错误
	- `scripts/ui/queue_panel.gd` 无错误
	- `scripts/ui/queue_timeline.gd` 无错误
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- 本轮未调用编辑器内场景运行，避免留下运行中的场景实例。

## 2026-04-18（推箱提示从黄线改为玩家黄点）

### 变更摘要
- 修正推箱提示表现：当下令阶段判定区存在“下回合推箱指令”时，不再绘制“玩家到箱子连线”。
- 改为仅在玩家身上显示黄点，避免“本回合相邻才亮线、但下一回合必须先移动导致无法推箱”的误导。
- HUD 文案同步改为“玩家黄点=下回合推箱指示”。
- 设计文档同步更新黄色提示语义。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查 `game_state.gd` 与 `game_design.md`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- 本轮未调用编辑器内场景运行，避免留下运行中的场景实例。

## 2026-04-18（A/B 指令与首批融合配方实现）

### 变更摘要
- 新增攻击 `A` 与击退 `B` 指令下达入口（按钮 + 快捷键），并接入现有延迟队列。
- 融合框架从“同类型堆叠”扩展为“首批配方融合”，支持：`A+A`、`B+B`、`A+B`、`A+P`、`B+P`。
- 实现 `B+P` 直线推箱规则：随机选相邻箱子直推到撞墙；沿路撞敌不中断，并执行侧向挤压链与末端挤压死亡规则。
- 新增敌人基础数据与渲染，并将关卡目标改为双路径（推箱达成或清空敌人任一即可通关）。
- 新增 `A/B` 按钮图标脚本与轨道图标渲染，风格对齐现有推箱图标。
- 文档同步：设计文档更新行动集、首批融合配方、双路径通关；开发计划加入战斗化当前目标。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/level_data.gd
- scripts/ui/queue_timeline.gd
- scripts/ui/attack_icon_button.gd
- scripts/ui/bash_icon_button.gd
- scenes/main.tscn
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查上述脚本与场景：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常退出。
- 本轮未调用编辑器内场景运行，避免留下运行中的场景实例。

## 2026-04-18（明细语义修正 + 状态汇总 + 关卡地形清理）

### 变更摘要
- 队列明细 ETA 文案从“再左移 N 格后触发”改为“再经过 N 次回合推进后触发”，避免被理解成玩家位移。
- 轨道提示文案同步改为“进入新回合会向触发区推进”，统一语义。
- 修复结算状态覆盖：同回合触发多条（例如 `AA + AP`）时，状态栏改为汇总展示，不再只显示最后一条。
- 清理黄色警告来源：将 `len` 局部变量更名为 `axis_len`，并为若干 `mini/maxi` 结果添加显式 `int(...)` 转换；图标半径计算改用 `minf(...)`，消除缩窄转换告警。
- 删除第 2/3 关红色脉冲地形：`pulse_tiles` 置空并停用脉冲周期。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/queue_timeline.gd
- scripts/ui/bash_icon_button.gd
- scripts/core/level_data.gd
- devlog.md

### 验证方式
- `get_errors` 检查以上脚本：无错误。
- 文案检索：`再左移` / `每回合左移` 在脚本中无残留。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（融合顺序修正 + AP连线挤开 + 轨道可视化增强）

### 变更摘要
- 修复融合顺序：同回合指令改为按输入顺序两两判定配方，不再出现 `AAB -> A+B, A`；现为 `AAB -> A+A, B`。
- 新增 A+P 线性挤开语义：命中目标敌人时先沿玩家-目标连线方向挤开 1 格；若无法挤开则击败，再执行箱体挪位判定。
- 轨道新增组合技连线标记：被判定为同一组合技的两枚图标之间绘制连接线与中点标识，提升可读性。
- 新增 A/B/P 颜色图例（A 红、B 蓝、P 黄），并同步到 HUD 文字提示。
- 修复 B 图标在小格中的越界问题：箭头头部改为按图标尺寸比例缩放，避免超出蓝色底块。
- 文档记录“暂缓问题”：多敌人挤压专项回归关卡、B+P 调试开关。
- 设计文档同步：补充“按输入顺序两两配对”融合规则，并更新 A+P 连线挤开语义与轨道图例说明。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/queue_timeline.gd
- scripts/ui/bash_icon_button.gd
- docs/game_design.md
- docs/development_plan.md
- devlog.md

### 验证方式
- `get_errors` 检查关键脚本：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（AB 同向击退修正，消除 AB+BP 状态错配）

### 变更摘要
- 修复 `A+B` 在执行阶段的选目标方式：`B` 不再二次随机选向，改为沿 `A` 的同一方向结算（先打同侧再推同侧）。
- 修复由此引发的状态错配：在 `AB` 后接 `BP(无箱退化B)` 的场景中，状态文本与实际语义保持一致。
- 设计文档同步：将 `A+B` 描述明确为“先攻击，再沿同一方向执行击退”。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/core/game_state.gd` 与 `docs/game_design.md`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（AP 击杀语义回滚 + 玩家彩点指示 + B箭头外观修正）

### 变更摘要
- 修复 A+P 行为偏差：移除“连线挤开”分支，恢复为攻击命中即击败，再执行箱体挪位判定。
- 新增玩家身上的下回合触发提示彩点：
	- 仅有 A：红点；仅有 B：蓝点；仅有 P：黄点；
	- 同时存在多种指令时，改为多色小点分布显示（例如 A+B、A+P、A+B+P）。
- HUD 操作提示同步为“玩家彩点=下回合 A/B/P 指示”。
- 修复 B 图标观感：保持不越界前提下，将箭头线宽调回正常范围并恢复常规箭头形态。
- 设计文档同步：A+P 文案回滚为“先攻击，再挪箱”。

### 影响范围
- scripts/core/game_state.gd
- scripts/ui/bash_icon_button.gd
- scripts/ui/queue_timeline.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查关键脚本与文档：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（A/B 与组合技行动动画实装）

### 变更摘要
- 在主场景渲染链新增轻量行动特效层（生命周期驱动、按帧衰减、自动重绘）。
- 为单技与组合技接入动画触发：
	- `A` 红色斩击；`B` 蓝色击退冲击；
	- `A+A` 红色环斩波纹；`B+B` 蓝色 8 向击退波纹；
	- `A+B` 复合触发（先 A 后 B）；
	- `A+P` 攻击标记 + 推箱滑动；
	- `B+P` 推进轨迹 + 推箱滑动。
- 敌人被击败时统一追加受击爆闪，提高命中反馈可读性。
- 文档同步：在设计文档补充“当前版本行动动画映射”。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查关键脚本与文档：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（结算节奏间隔 + AB 冲锋击退升级）

### 变更摘要
- 新增“动作与动作之间”的结算节奏间隔：同回合多动作（如 `AA` 后接 `BP`）会有可读停顿。
- 新增 A+B 内部两步间隔：`A+B` 仍是一个动作，但“先打后推”两段之间加入独立短间隔。
- 升级 A+B 的 B 段：不再是一格击退，改为沿同方向执行冲锋击退，持续推敌到撞墙/阻挡。
- A+B 冲锋过程中若撞到其他敌人，复用现有侧向挤压链逻辑，不重复实现挤压判定。
- 设计文档同步：A+B 语义、玩家彩点提示、行动节奏间隔描述已更新。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/core/game_state.gd` 与 `docs/game_design.md`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（A+B 仅相邻敌人生效回调）

### 变更摘要
- 调整 A+B 的 B 段目标判定：从“同线最近敌人”回调为“仅相邻敌人生效”。
- 当前方相邻格无敌人时，B 段直接失败，不再跨格索敌。
- 保留已实现的冲锋连推与撞敌侧向挤压逻辑（命中后行为不变）。
- 同步更新设计文档中的 A+B 规则描述。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/core/game_state.gd`、`docs/game_design.md`、`devlog.md`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（动作间隔规则全局补全）

### 变更摘要
- 将“动作间隔”从示例场景扩展为全局规则：任意两个连续动作之间都加入节奏停顿。
- 同类叠加动作（攻击A xN、击退B xN、删除最早 xN）在循环内部补上逐步间隔，避免连播挤在同一帧段。
- A+P 组合技补上内部两段间隔（先攻后推），与 A+B 保持一致的分步可读性。
- 执行分发改为 await 对应栈执行函数，确保间隔在结算链上被严格串行执行。
- 设计文档同步更新“全局动作间隔 + 组合技分步间隔”说明。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/core/game_state.gd`、`docs/game_design.md`、`devlog.md`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（动作间隔调优：加长 + 条件判定）

### 变更摘要
- 提高结算节奏相关间隔参数，避免动作衔接过快导致观感不清。
- 保留“两个动作之间加间隔”的主规则，但改为条件判定：仅在战场可见动作之间插入间隔。
- 纯队列维护动作（`delete_oldest`）不再插入额外停顿，防止流程被无意义打断。
- 同类叠加步进（攻击A、击退B）使用独立步进间隔参数，便于后续单独调手感。
- 同步设计文档：补充“默认加间隔 + 例外规则”的描述。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查 `scripts/core/game_state.gd`、`docs/game_design.md`、`devlog.md`：无错误。
- Headless 启动校验：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本信息并退出。

## 2026-04-18（文档体系重构 + 交接快照）

### 变更摘要
- 重写 `docs/development_plan.md`：按“当前状态/已完成里程碑/优先级待办/执行约束”重新组织。
- 重写 `docs/project_structure.md`：按真实仓库结构更新目录树、模块职责、场景层级与数据流。
- 新增 `docs/project_handover_snapshot.md`：提供复杂任务前的冻结快照、恢复顺序、关键语义断言、验证清单。
- 整理 `docs/game_design.md`：修正 6.x 章节编号，补充交接文档入口提示。
- 同步约定：将“改动前后文档/日志联动更新”的协作习惯写入交接文档，便于新会话快速接管。

### 影响范围
- docs/development_plan.md
- docs/project_structure.md
- docs/project_handover_snapshot.md
- docs/game_design.md
- devlog.md

### 验证方式
- `get_errors` 检查上述文档与关键脚本：无错误。
- 文档一致性检查：关键规则（A+B 相邻生效、动作间隔策略、融合配方）在设计文档与交接快照中一致。

## 2026-04-18（重构会话计划备份 + 全项目范围确认）

### 变更摘要
- 将会话内重构计划落盘为 `docs/refactor_execution_plan_backup.md`，避免上下文丢失后无法恢复执行步骤。
- 在备份计划中明确“全项目总览重构”范围，强调不仅是 `game_state.gd`，还包含核心、UI、场景、配置、文档与工具兼容检查。
- 更新 `docs/project_handover_snapshot.md` 的恢复顺序，加入重构备份计划入口。
- 更新 `docs/project_structure.md`，将重构备份文档纳入目录树与文档职责说明。

### 影响范围
- docs/refactor_execution_plan_backup.md
- docs/project_handover_snapshot.md
- docs/project_structure.md
- devlog.md

### 验证方式
- `get_errors` 检查以上文档：无错误。
- 文档导航检查：交接快照可直接跳转到重构备份计划，结构文档已包含新文件。

## 2026-04-18（重构阶段C-1：融合/延迟/文案服务抽离）

### 变更摘要
- 新增 `scripts/core/command_merge_service.gd`：承接触发区融合、同类型堆叠与组合分组预测逻辑。
- 新增 `scripts/core/delay_rule_service.gd`：承接 fixed/stair/distance_table 延迟计算逻辑。
- 新增 `scripts/core/ui_text_service.gd`：承接阶段文案、行动文案与 ETA/延迟提示文案。
- `scripts/core/game_state.gd` 接入以上服务，并删除对应内联实现，降低主状态脚本耦合度。
- 解析兼容修复：在 `game_state.gd` 顶部加入显式 preload，确保 headless 解析阶段可稳定识别新模块。
- 文档同步：更新结构文档与交接快照，纳入新增服务模块。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/command_merge_service.gd
- scripts/core/delay_rule_service.gd
- scripts/core/ui_text_service.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors` 检查以上脚本与文档：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 行为对齐检查：融合入口、延迟入口、UI 文案入口均改为服务调用，未改变外部语义。

## 2026-04-18（重构阶段C-2：查询/映射/队列视图模型抽离 + 系统级场景拆分起步）

### 变更摘要
- 新增 `scripts/core/board_query_service.gd`：承接边界判定、列表查询、脉冲激活与基础拷贝逻辑。
- 新增 `scripts/core/input_mapping_service.gd`：承接按键到方向向量映射。
- 新增 `scripts/core/queue_view_model_service.gd`：承接轨道条目与队列明细文本组装。
- `scripts/core/game_state.gd` 接入上述服务，继续收敛为“阶段编排 + 依赖装配”。
- 系统级场景拆分第一步：
	- 新增 `scenes/ui/hud_layer.tscn`
	- 新增 `scenes/ui/queue_panel_layer.tscn`
	- `scenes/main.tscn` 改为实例化上述 UI 子场景（保持节点路径兼容）。
- 文档同步：结构文档与交接快照纳入新服务与新场景。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/board_query_service.gd
- scripts/core/input_mapping_service.gd
- scripts/core/queue_view_model_service.gd
- scenes/main.tscn
- scenes/ui/hud_layer.tscn
- scenes/ui/queue_panel_layer.tscn
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors` 检查以上脚本、场景与文档：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 兼容性检查：`game_state.gd` 的 HUD/QueuePanel 节点路径保持可用，按钮与队列面板可正常绑定。

## 2026-04-18（重构阶段C-2补丁：game_state 报错清零）

### 变更摘要
- 修复 `game_state.gd` 与新服务脚本在分析器中的报错：
	- 解决 `SHADOWED_GLOBAL_IDENTIFIER`（preload 常量与 class_name 同名）问题。
	- 解决队列视图服务调用的静态/实例识别冲突。
	- 解决 `delete_oldest` 分支的冗余 `await` 告警。
- 统一将相关 preload 常量改为 `*Script` 命名，避免与全局类名冲突。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/queue_view_model_service.gd
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。

## 2026-04-18（重构阶段C-3：行动特效服务抽离）

### 变更摘要
- 新增 `scripts/core/action_fx_service.gd`：承接行动特效生命周期推进与特效绘制分发。
- `scripts/core/game_state.gd` 接入 `ActionFxServiceScript`：
	- `_update_action_fx` 改为服务调用；
	- `_spawn_action_fx` 改为服务注册；
	- `_draw_action_fx` 改为服务统一绘制。
- 从 `game_state.gd` 删除特效私有绘制实现（`_draw_fx_*`、`_fx_progress`、`_cell_center`），主状态脚本进一步收敛为编排层。

### 影响范围
- scripts/core/action_fx_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1671 行降至 1500 行。

## 2026-04-18（重构阶段C-4：玩家彩点提示服务抽离）

### 变更摘要
- 新增 `scripts/core/player_indicator_service.gd`：承接下回合触发区 A/B/P 判定与玩家身上彩点绘制。
- `scripts/core/game_state.gd` 接入 `PlayerIndicatorServiceScript`：
	- `_draw` 中改为服务计算触发标记并绘制提示点；
	- 删除 `_get_next_turn_trigger_command_flags` 与 `_draw_player_trigger_indicator` 内联实现。
- 主状态脚本继续收敛为“阶段编排 + 渲染调度”。

### 影响范围
- scripts/core/player_indicator_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1500 行降至 1432 行。

## 2026-04-18（重构阶段C-5：推箱动画服务抽离）

### 变更摘要
- 新增 `scripts/core/push_animation_service.gd`：承接推箱动画状态启动、逐帧推进与插值进度计算。
- `scripts/core/game_state.gd` 接入 `PushAnimationServiceScript`：
	- 推箱动画状态改为统一 `Dictionary` 存储；
	- `_start_push_animation`、`_update_push_animation`、`_push_anim_progress` 改为服务调用；
	- 推箱动画等待条件与绘制读取统一从 `_push_anim` 状态字典取值。
- 主状态脚本进一步收敛，减少动画细节内联逻辑。

### 影响范围
- scripts/core/push_animation_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1432 行降至 1420 行。

## 2026-04-18（重构阶段C-6：战场渲染服务抽离）

### 变更摘要
- 新增 `scripts/core/board_render_service.gd`：承接战场主层渲染（网格底图、地块、敌人、箱体、玩家）。
- `scripts/core/game_state.gd` 接入 `BoardRenderServiceScript`：
	- `_draw` 主体改为服务调用；
	- 删除 `_grid_to_pixel`、`_draw_cell_fill`、`_draw_cell_outline`、`_draw_box_at_pixel` 内联绘制工具函数。
- 保持现有玩法语义不变，仅迁移渲染职责。

### 影响范围
- scripts/core/board_render_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1420 行降至 1368 行。

## 2026-04-18（重构阶段C-7：战术规则服务抽离）

### 变更摘要
- 新增 `scripts/core/board_tactics_service.gd`：承接方向与战术判定公共逻辑。
- `scripts/core/game_state.gd` 接入 `BoardTacticsServiceScript`：
	- A+B/A+P/B+P 的选向与邻箱判定改为服务调用；
	- B+B 的八方向集合改为服务提供；
	- 侧向挤压中的左右方向换算改为服务调用；
	- 删除 `_pick_axis_target_with_a_rule`、`_all_dirs_8`、`_get_adjacent_box_dirs`、`_can_move_box_to_cell`、`_left_of`、`_right_of` 内联实现。
- 保持机制语义不变，仅迁移战术规则职责。

### 影响范围
- scripts/core/board_tactics_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1368 行降至 1290 行。

## 2026-04-18（重构阶段C-8：敌人交互服务抽离）

### 变更摘要
- 新增 `scripts/core/enemy_interaction_service.gd`：承接敌人交互公共流程。
- `scripts/core/game_state.gd` 接入 `EnemyInteractionServiceScript`：
	- A+B 冲锋直推改为服务驱动，并回填击杀特效；
	- B+P 侧向挤压改为服务驱动，并回填击杀特效；
	- `_hit_enemy_at`、`_enemy_index_at`、`_try_push_enemy_one_step_from_cell` 改为服务调用；
	- 删除 `_drive_enemy_until_block`、`_is_enemy_move_target_free`、`_squeeze_enemy_for_box_path`、`_try_chain_push_enemy` 内联实现。
- 在 `enemy_interaction_service.gd` 增加零向量防护，避免极端情况下侧向链推出现自递归。
- 保持玩法语义不变，仅迁移敌人交互职责。

### 影响范围
- scripts/core/enemy_interaction_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1290 行降至 1179 行。

## 2026-04-18（重构阶段C-9：行动执行服务抽离）

### 变更摘要
- 新增 `scripts/core/action_execution_service.gd`：承接行动执行主链逻辑。
- `scripts/core/game_state.gd` 接入 `ActionExecutionServiceScript`：
	- `攻击A`/`击退B` 堆叠执行改为服务调用；
	- `A+A`、`B+B`、`A+B` 组合技执行改为服务调用；
	- 单次 `攻击A`、单次 `击退B`、定向 `B`、`A+B` 冲锋执行改为服务调用。
- 修复服务内部参数命名冲突（`SHADOWED_VARIABLE`）并完成全量回归。
- 保持玩法语义不变，仅迁移行动执行职责。

### 影响范围
- scripts/core/action_execution_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1179 行降至 1123 行。

## 2026-04-18（重构阶段C-10：推箱流程服务抽离）

### 变更摘要
- 新增 `scripts/core/push_flow_service.gd`：承接推箱相关流程编排。
- `scripts/core/game_state.gd` 接入 `PushFlowServiceScript`：
	- `A+P`、`B+P` 组合技执行改为服务调用；
	- 推箱堆叠结算 `_execute_push_stack` 改为服务调用；
	- 新增 `_is_push_anim_active` 与 `_wait_next_frame` 作为服务回调，统一动画等待入口。
- 保持玩法语义不变，仅迁移推箱流程职责。

### 影响范围
- scripts/core/push_flow_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1123 行降至 1071 行。

## 2026-04-18（重构阶段C-11：回合结算服务抽离）

### 变更摘要
- 新增 `scripts/core/turn_resolution_service.gd`：承接结算后处理公共逻辑。
- `scripts/core/game_state.gd` 接入 `TurnResolutionServiceScript`：
	- `_process_pulse_tiles` 改为服务驱动，统一返回失败状态与失败文案；
	- `_check_win_condition` 改为服务驱动，统一目标模式判定；
	- `_go_next_level_or_restart` 改为服务计算切换计划，主脚本仅执行切关与文案回填。
- 保持玩法语义不变，仅迁移回合结算职责。

### 影响范围
- scripts/core/turn_resolution_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1071 行降至 1057 行。

## 2026-04-18（重构阶段C-12：占位查询服务抽离）

### 变更摘要
- 新增 `scripts/core/board_occupancy_service.gd`：承接占位与可行走查询逻辑。
- `scripts/core/game_state.gd` 接入 `BoardOccupancyServiceScript`：
	- `_try_move` 改为服务判定玩家可行走；
	- `_try_push_box` 与 `_try_push_adjacent_box_animated` 改为服务判定箱体可落位；
	- `_try_push_adjacent_box` 与 `_try_push_adjacent_box_animated` 的候选方向改为服务计算；
	- `_box_index_at` 改为服务调用；
	- 删除 `_is_walkable_for_player`、`_is_walkable_for_box`、`_get_push_candidate_dirs` 内联实现。
- 保持玩法语义不变，仅迁移占位查询职责。

### 影响范围
- scripts/core/board_occupancy_service.gd
- scripts/core/game_state.gd
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（单文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。
- 体量对比：`game_state.gd` 从 1057 行降至 1026 行。

## 2026-04-18（战斗数值阶段C-13：HP与伤害链路 V1）

### 变更摘要
- 在 `game_state.gd` 增加战斗数值常量与生命状态：玩家 HP=10、敌人初始 HP=5。
- HUD 信息区新增玩家生命显示（当前/最大）；战场渲染新增敌人头顶 HP 数字（低血量弱提示色）。
- 将“命中即移除”改为“统一扣血入口”：A=1，A+A=2，A+P 攻击段=2，A+B 攻击段=2。
- 新增挤压伤害事件链：
	- 箱子挤开敌人时，被挤开的敌人每次成功位移受 1 伤害。
	- 敌人挤开敌人时，每次成功位移双方各受 1 伤害。
- 保留角落特例：无法挤开且不可重合时，触发立即击杀；并通过回调保证敌人位置与 HP 数组同步移除。
- 文档同步：更新 `game_design`、`project_structure`、`project_handover_snapshot` 的战斗语义说明。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/board_render_service.gd
- scripts/core/enemy_interaction_service.gd
- scripts/core/action_execution_service.gd
- scripts/core/push_flow_service.gd
- docs/game_design.md
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（改动文件 + 全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。

## 2026-04-19（A+P 动画顺序调整 + 判定区攻击范围预览）

### 变更摘要
- 调整 `A+P` 组合技执行顺序：由“先攻击后推箱”改为“先推箱动画后攻击结算”。
- 为 `A+P` 增加重叠保护：推箱后若目标敌人仍存活，箱子回位，避免敌人与箱子同格。
- 新增“判定区攻击范围预览”：仅在下令阶段显示“下回合触发区”指令范围。
	- `AA`（A+A）显示红色 8 邻域范围。
	- `BB`（B+B）显示蓝色 8 邻域范围。
	- 其他攻击技能按十字范围显示（方向在下一回合结算时抽取）。
- 主绘制链改造：复用同一份队列快照同时绘制范围与玩家彩点提示。
- 文档同步：更新 `game_design` 与 `project_handover_snapshot` 的 `A+P` 语义与范围预览说明。

### 影响范围
- scripts/core/push_flow_service.gd
- scripts/core/player_indicator_service.gd
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（改动文件）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。

## 2026-04-19（移动后结算准备延迟 + 目标锁定预览）

### 变更摘要
- 新增“移动后到动作执行前”的结算准备延迟，避免动作在移动后瞬发导致看不清过程。
- 新增结算阶段范围保留：在新回合移动完成后，会先显示本回合待执行动作的范围提示，再开始执行动作。
- 新增“目标锁定预览”：对需要抽取方向的攻击/击退动作，先把范围收束到选中单格并短暂停留，再执行攻击/击退。
- 8 向动作（AA/BB）不做单格锁定，但会在新回合结算准备阶段正常显示其范围。
- 动作开始时范围提示会自动隐藏，避免与动作特效叠加干扰。
- 兼容链路同步：`A+P` 目标预览接入；`B+P` 无箱退化分支改为 `await`，兼容异步目标预览的 `B` 执行链。

### 影响范围
- scripts/core/game_state.gd
- scripts/core/player_indicator_service.gd
- scripts/core/action_execution_service.gd
- scripts/core/push_flow_service.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（改动文件）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。

## 2026-04-19（地图信号圈层可视化）

### 变更摘要
- 新增“信号圈层”地图可视化：按当前关卡延迟规则，从原点计算每个地格的传播时间并绘制到地面。
- 可视化形式采用“分层地面颜色 + 每格小号延迟数字”，优先保证一眼可读。
- 圈层计算与队列延迟规则保持同源（复用 `DelayRuleService.compute_delay`），避免出现“显示与实际不一致”。
- 圈层绘制位于战场底层，保留原点/墙体/目标格/实体等既有视觉层级。
- 文档同步：更新 `game_design`、`project_structure`、`project_handover_snapshot`。

### 影响范围
- scripts/core/board_render_service.gd
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（改动文件）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常输出版本并退出。

## 2026-04-19（信号圈层视觉优化：分区标注 + 离散四色 + 边界增强）

### 变更摘要
- 按反馈重做信号圈层渲染风格：由“渐变 + 每格数字”改为“离散 4 色 + 连通区域稀疏数字”。
- 数字密度控制：每个同延迟连通区域仅显示 1 个数字，减少遮挡与视觉噪声。
- 区域边界增强：仅在相邻格延迟值不同处绘制边界高亮线，提升圈层边界辨识度。
- 亮度与干扰平衡：整体颜色亮度上调，同时保持较低透明度，避免抢占实体与动作特效注意力。
- 一致性保持：继续复用 `DelayRuleService.compute_delay` 计算圈层，不改变任何实际延迟规则。

### 影响范围
- scripts/core/board_render_service.gd
- docs/game_design.md
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/board_render_service.gd`）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常结束（无报错输出）。

## 2026-04-19（圈层标签可见性修复 + 顶部 UI 遮挡修复）

### 变更摘要
- 修复“第 4 层数字偶发不可见”问题：圈层标签选点新增遮挡规避，优先避开原点、墙体、目标格、机关格、敌人、箱子与玩家所在格。
- 当某个圈层区域可选格都被占用时，保留原有回退策略，仍会在该区域选择一个最优格显示数字，避免缺失标注。
- 修复“顶部 UI 轻微压住棋盘”问题：棋盘安全区不再仅依赖理论 offset，而是基于 InfoPanel/CommandPanel 的实际渲染高度计算。
- 在 HUD 文案更新后即时触发布局重排，确保文本变化后棋盘位置同步下移，不与上方 UI 重叠。

### 影响范围
- scripts/core/board_render_service.gd
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/board_render_service.gd`、`scripts/core/game_state.gd`）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常结束（无报错输出）。

## 2026-04-19（近战敌人场景化底座 + enemy_spawns 数据结构）

### 变更摘要
- 新增敌人实体场景与脚本：
	- `enemy_base.tscn` + `enemy_base.gd`（通用节点骨架、调试标签、运行时状态刷新接口）。
	- `enemy_melee.tscn` + `enemy_melee.gd`（近战默认参数：5 血、基础伤害 1、连击步进 1）。
- 主场景新增 `EnemyLayer` 节点，作为敌人实例统一挂载层，提升远程树调试可见性。
- 关卡配置扩展 `enemy_spawns`（位置 + 类型），并保留旧 `enemies` 字段兼容读取。
- `game_state.gd` 新增敌人运行时数据结构与节点同步链路：
	- 状态字段：`enemy_id`、`enemy_type`、`hp/max_hp`、`base_damage`、`consecutive_hit_streak`、`streak_bonus_step`、`last_hit_turn`。
	- 加载流程：关卡解析 -> 运行时状态构建 -> 场景实例化 -> 每帧同步节点位置与调试状态。
	- 删除/受伤流程统一为“位置数组 + HP 数组 + 状态数组 + 节点数组”同步移除，避免索引错位。
- 本轮明确边界：仅完成数据结构与节点化底座，近战敌人行为逻辑暂未接入。

### 影响范围
- scenes/main.tscn
- scenes/entities/enemy_base.tscn
- scenes/entities/enemy_melee.tscn
- scripts/entities/enemy_base.gd
- scripts/entities/enemy_melee.gd
- scripts/core/game_state.gd
- scripts/core/level_data.gd
- docs/game_design.md
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（改动文件）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- 运行时结构检查：主场景可见 `EnemyLayer`，敌人节点按 `Enemy_Type_ID` 命名并进入 `enemies` 分组。
- 语义检查：近战敌人初始参数固定为 5 血、基础伤害 1、连击步进 1；连击字段只落数据未启用行为。

## 2026-04-19（近战敌人移动逻辑：加权随机 + 敌人相位动画）

### 变更摘要
- 接入敌人移动阶段：回合结算链路改为“玩家到期指令结算 -> 敌人移动 -> 机关/胜负判定 -> 下令”。
- 近战敌人新增加权随机移动决策（逼近/拉开/游走三模式），其中逼近权重最高，避免“永远追人”的单调行为。
- 敌人移动加入节奏间隔：移动前间隔、敌人之间分步间隔、移动后间隔。
- 敌人位移改为 Tween 插值，从格心滑动到格心，避免瞬移观感。
- 新增敌人移动规划与占位避让：敌人不会移动到墙体、箱子、玩家或其他敌人占用格。
- 战场渲染新增开关：关闭底图内置敌人直绘，改由 EnemyLayer 场景节点承担敌人实体表现与动画。
- 更新文档：同步设计文档、结构文档与交接快照，明确“本轮已完成移动，攻击待实现”。

### 影响范围
- scripts/entities/enemy_base.gd
- scripts/entities/enemy_melee.gd
- scripts/core/game_state.gd
- scripts/core/board_render_service.gd
- docs/game_design.md
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/game_state.gd`、`scripts/core/board_render_service.gd`、`scripts/entities/enemy_base.gd`、`scripts/entities/enemy_melee.gd`）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常结束（无报错输出）。

## 2026-04-19（移动显示时序修正：先玩家后敌人）

### 变更摘要
- 修复玩家反馈的时序观感问题：原先在“移动输入后”可能先看到停顿与敌人动作，再看到玩家位置变化。
- 调整移动触发链路：玩家移动成功后，先刷新 UI 与棋盘并等待 1 帧，让玩家新位置先可见，再进入 `_resolve_turn`。
- 保持规则顺序不变：仍然是“玩家移动 -> 玩家到期指令结算 -> 敌人行动 -> 下令”。

### 影响范围
- scripts/core/game_state.gd
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/game_state.gd`）检查：无错误。

## 2026-04-19（近战敌人攻击相位接入：距离2触发 + 连击增伤 + 预警）

### 变更摘要
- 敌人阶段从“仅移动”升级为“移动 -> 攻击预警 -> 攻击结算”。
- 接入近战攻击触发：当敌人与玩家距离为 2 且存在一步可达攻击位时，敌人本回合会在移动后发动攻击。
- 攻击无 CD：满足条件即可每回合攻击。
- 接入攻击预警表现：攻击前显示目标格高亮、敌人到目标的连线，以及“伤害 N”文本。
- 接入近战连击增伤：连续命中时伤害逐次递增；未命中则断连并回到基础伤害 1。
- 接入“贴近后下次远离权重增强”：敌人与玩家贴近后，会在下一次移动决策中提升远离权重，降低持续贴脸概率。
- 补充失败保护：玩家生命降为 0 后立即标记失败并终止后续敌人攻击结算。
- 同步文档：更新设计文档、结构文档、交接快照到“攻击已上线”的当前状态。

### 影响范围
- scripts/core/game_state.gd
- scripts/entities/enemy_melee.gd
- scripts/entities/enemy_base.gd
- docs/game_design.md
- docs/project_structure.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path . --quit` 正常结束。

## 2026-04-19（敌人攻击可见性增强：相邻直攻 + 预警强化 + 命中停顿）

### 变更摘要
- 近战攻击触发由“仅距离 2 的移动后攻击”扩展为：
	- 与玩家相邻时可直接攻击。
	- 距离 2 且可一步贴近时执行移动后攻击。
- 提高攻击表现可读性：
	- 延长攻击预警停留时间。
	- 增加命中后短停顿，确保玩家能看清“被打到”的瞬间。
	- 强化预警绘制（高亮更明显、连线更粗、目标提示更醒目）。
	- 命中时追加攻击环特效，和斩击特效叠加显示。
- 同步文档：更新设计文档与交接快照，反映最新攻击触发语义和表现节奏。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/game_state.gd`）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束。

## 2026-04-19（敌人攻击改为“蓄力一回合后执行”+ 固定伤害 + 攻击后僵直）

### 变更摘要
- 重构敌人攻击状态机，移除“同回合移动后立即攻击”的行为：
	- 普通回合：先移动，再判定是否进入攻击蓄力。
	- 蓄力回合：只写入攻击意图，玩家可提前看到头顶攻击图标与十字范围。
	- 执行回合：固定按逼近策略移动后执行一次攻击（命中优先玩家，打不到则十字随机空挥）。
- 新增攻击后僵直：敌人每次执行攻击后进入 1 回合僵直，僵直期间不能移动和攻击。
- 移除敌人伤害递增机制：近战敌人命中玩家固定造成 1 点伤害。
- 强化可读性：保留攻击预警并提高攻击阶段停顿，避免“看到特效时已结算”的割裂感。
- 调试可见性增强：敌人调试标签新增攻击意图与僵直回合字段。
- 文档同步：更新设计文档与交接快照，统一新攻击规则口径。

### 影响范围
- scripts/core/game_state.gd
- scripts/entities/enemy_base.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束（ExitCode=0）。

## 2026-04-19（距离2攻击意图修复：确定触发 + 同回合强制逼近）

### 变更摘要
- 修复“敌人完全不攻击”的根因：攻击意图不再依赖随机移动结果。
- 调整蓄力判定为“敌人回合开始时距离玩家为2，且存在一步可贴近路径”即确定触发攻击意图。
- 一旦本回合触发攻击意图，敌人本回合移动固定为逼近，不再随机退后/游走。
- 保持既有三态流程不变：蓄力（可见提示）-> 下回合执行攻击 -> 攻击后僵直1回合。
- 同步文档，明确距离2语义与确定触发规则。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/game_state.gd`）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束（ExitCode=0）。

## 2026-04-19（攻击意图时机修正：改为敌人移动结束后判定）

### 变更摘要
- 修复“敌人仍然没有攻击意图”的时机偏差：
	- 原逻辑在敌人回合开始前判定蓄力，导致与玩家预期不一致。
	- 新逻辑改为“敌人本回合移动完成后”判定是否写入攻击意图。
- 新蓄力条件：
	- 敌人移动后与玩家距离为 2。
	- 且按当前占位估算，下回合存在一步可贴近到距离 1 的路径。
- 蓄力成立后仅写入意图，不会本回合立即攻击；下回合按既有流程执行攻击并在攻击后僵直。
- 同步文档：更新设计文档与交接快照中的蓄力时机描述。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/game_state.gd`）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束（ExitCode=0）。

## 2026-04-19（蓄力条件修正：移动后距离1或2都可产生攻击意图）

### 变更摘要
- 处理实测中“前几次能攻击，随后长期不攻击”的现象。
- 调整攻击意图判定：敌人本回合移动结束后，若与玩家距离为 1 或 2，则可产生下回合攻击意图。
- 对距离为 2 的情况保留路径约束：仍需满足“下回合存在一步可贴近到距离1的路径”。
- 保持攻击后僵直规则不变：无论命中与否，执行攻击后都进入 1 回合僵直。
- 同步设计文档与交接快照，修正文档口径。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束（ExitCode=0）。

## 2026-04-19（执行回合顺序修正：有意图也必须先移动再攻击）

### 变更摘要
- 修复“敌人贴脸原地直接攻击”的时序问题。
- 攻击执行回合新增硬约束：敌人必须先成功移动，才允许执行攻击。
- 当敌人有攻击意图但本回合无法移动时：
	- 本回合不会出手攻击。
	- 保持原有蓄力/执行/僵直体系不变。
- 同步文档：补充“执行回合必须先移动”的规则描述。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/game_state.gd`）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束（ExitCode=0）。

## 2026-04-19（意图执行分支防卡死：无法逼近时回退常规移动）

### 变更摘要
- 修复“敌人带攻击意图时，玩家贴脸后敌人不动也不攻击”的卡死问题。
- 在攻击执行分支中新增回退逻辑：
	- 先尝试固定逼近。
	- 若本回合无法继续逼近，则回退到常规加权移动决策（贴近时远离权重更高）。
- 仍保留“必须先移动才能攻击”的约束：
	- 有合法移动后才会执行本回合攻击。
	- 完全无法移动时，本回合不出手。
- 同步文档，补充防卡死规则描述。

### 影响范围
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/game_state.gd`）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束（ExitCode=0）。

## 2026-04-19（A+P 挤敌修复 + B+P 挤压链复核）

### 变更摘要
- 修复 A+P 在“目标格有敌人”时箱子不动、敌人原地的问题。
- A+P 现改为：
	- 箱子先移动到目标格。
	- 若目标格有敌人，先复用 `squeeze_enemy_for_box_path` 做侧向挤压链处理。
	- 再结算 A+P 攻击段伤害。
	- 若敌人仍占目标格，箱子才回位（避免重合）。
- 复核 B+P：仍通过 `squeeze_enemy_for_box_path` 执行沿路挤敌逻辑，状态文案与命中统计链路保持有效。
- 同步文档：更新设计文档与交接快照中的 A+P 语义描述。

### 影响范围
- scripts/core/push_flow_service.gd
- scripts/core/game_state.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/push_flow_service.gd`、`scripts/core/game_state.gd`）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束（ExitCode=0）。

## 2026-04-19（A+P 顺序修正：先伤害再挤压）

### 变更摘要
- 调整 A+P 的执行顺序为“先攻击段 2 伤害，再对存活敌人执行挤压链”。
- A+P 新顺序细节：
	- 箱子先挪到目标格。
	- 先结算攻击段伤害（2）。
	- 若敌人仍在目标格，则调用 `squeeze_enemy_for_box_path` 执行侧向挤压。
	- 若挤压无路，沿用挤压链特例击杀逻辑。
	- 若敌人仍卡位则箱子回位，避免敌箱重叠。
- 同步状态文案，区分“挤压击败 / 挤开 / 仍卡位回箱”。
- 复核 A+B：`execute_combo_attack_bash` 仍为先攻击再冲锋挤压，符合同一语义。

### 影响范围
- scripts/core/push_flow_service.gd
- docs/game_design.md
- docs/project_handover_snapshot.md
- devlog.md

### 验证方式
- `get_errors`（`scripts/core/push_flow_service.gd`、`scripts/core/action_execution_service.gd`）检查：无错误。
- `get_errors`（全项目）检查：无错误。
- Headless 启动回归：`D:\Godot\Godot_v4.6.2-stable_win64.exe --headless --path d:\mygodot\ld-59-signal --quit` 正常结束（ExitCode=0）。

---

## 日志模板

### 日期
- YYYY-MM-DD

### 变更摘要
- 本次改了什么

### 影响范围
- 受影响文件清单

### 验证方式
- 如何确认本次改动有效
