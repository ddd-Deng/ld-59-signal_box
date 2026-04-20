# 场景化关卡编辑工作流（第一版）

本项目已支持通过场景文件定义关卡，并自动转换为运行时关卡数据。

## 1. 新建场景关卡
1. 在 Godot 中新建场景，根节点使用 `Node2D`。
2. 挂载脚本：`res://scripts/levels/level_scene_definition.gd`。
3. 保存到：`res://scenes/levels/` 目录（例如 `level_02_scene.tscn`）。

运行时会自动扫描 `res://scenes/levels/` 下的 `.tscn` 作为关卡来源。

根节点脚本会在编辑器中实时绘制：
- 大范围网格线（可在 Inspector 调 `editor_grid_half_span` 扩大范围）；
- 可行走范围预览（蓝色半透明）；
- 默认矩形提示框（黄色边框，来自 `board_hint_size`）。

## 2. 通过子场景摆放元素
在场景中实例化以下标记子场景（都在 `res://scenes/level_markers/`）：
- `player_marker.tscn`：玩家起点
- `enemy_marker.tscn`：敌人（可在 Inspector 设置 `enemy_type` 与 `enemy_hp`）
- `box_marker.tscn`：箱子
- `goal_marker.tscn`：目标格
- `origin_marker.tscn`：信号原点
- `wall_marker.tscn`：墙
- `playable_cell_marker.tscn`：可行走边界格

所有标记默认会吸附到网格（64 像素）。
标记默认以“格子中心”方式绘制，位置坐标仍使用网格交点，便于数值与视觉同时对齐。

## 3. 边界编辑规则
- 若 **没有放置** `playable_cell_marker`：
  - 自动按 `board_hint_size` 生成矩形边界。
- 若 **放置了** `playable_cell_marker`：
  - 边界将只包含这些格子（非矩形可用）。
  - 玩家/敌人/箱子/目标/墙/原点所在格会自动补入边界，避免关卡不可用。

推荐做法：
- 先摆 `playable_cell_marker` 选出关卡范围；
- 再在这个范围内摆玩家/敌人/箱子/目标/墙。

补充说明：
- 这套方式本身就是“非矩形关卡边界”方案；
- 关卡加载时会自动把已选格子归一化到紧凑边界，减少因摆放坐标偏移带来的缩放问题。

## 4. 运行与兼容
- 新系统会优先加载场景关卡。
- 当 `res://scenes/levels/` 下存在至少一个场景关卡时：
  - 只使用场景关卡列表（新增/删除会立即生效）。
- 当场景关卡目录为空时：
  - 自动回退到 `level_data.gd` 旧关卡。
- 不需要手动注册到主菜单。

关卡顺序：
- 场景关卡按 `level_order` 升序排列；
- 若 `level_order` 相同，则按场景路径名排序；
- 旧关卡会在场景关卡之后作为兼容回退。

## 5. 当前版本限制（第一批）
- 边界“涂抹”目前通过手动摆放 `playable_cell_marker` 实现。
- 尚未提供独立 EditorPlugin 画笔面板（后续迭代）。
- `playable_cell_marker` 建议在一个单独容器节点下管理，便于批量复制与清理。
