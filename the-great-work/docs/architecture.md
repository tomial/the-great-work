# The Great Work - 架构文档

## 项目概述

**The Great Work** 是一款使用 Godot 4.5 构建的 3D 第一人称恐怖探索游戏。玩家探索一座鬼屋，发现炼金配方，制作物品（火焰棒、贤者之石），并躲避超自然阴影。

- **引擎**: Godot 4.5 (GL Compatibility)
- **分辨率**: 1920x1080
- **目标帧率**: 60

---

## 目录结构

```
the-great-work/
├── project.godot          # 项目配置
├── scripts/               # GDScript 源代码
│   ├── globals/           # 自动加载单例
│   ├── classes/           # 共享类定义
│   ├── triggers/          # 触发器脚本
│   ├── utils/             # 工具脚本
│   └── music_manager.gd   # 音乐管理
├── scenes/                # 游戏场景
│   ├── ui/                # UI 元素
│   ├── layers/            # 覆盖层
│   ├── player/            # 玩家相关场景
│   ├── shadow/            # 阴影实体
│   ├── props/              # 交互道具
│   ├── interactable/       # 交互对象
│   ├── house/             # 房屋结构
│   ├── alchemy/           # 炼金系统
│   └── fx/                # 视觉效果
├── assets/                # 游戏资源
│   ├── images/            # 纹理和图像
│   ├── sounds/            # 音频文件
│   ├── videos/            # 视频文件
│   └── ui/                # UI 资源
├── addons/                # Godot 插件
└── docs/                  # 文档
```

---

## 核心系统

### 1. 游戏状态管理 (GameManager)

**路径**: `scripts/globals/game_manager.gd`

`GameManager` 是控制游戏流程的核心自动加载节点:

- **游戏状态**: `MAIN_MENU`、`PAUSED`、`PLAYING`、`CUTSCENE`、`DIALOG`、`STATIC`
- **进度变量**:
  - `philosopher_stone_recipe_read` - 贤者之石配方已读
  - `alchemy_recipe_read` - 炼金配方已读
  - `flare_recipe_read` - 火焰棒配方已读
  - `flare_already_made` - 已制作火焰棒
  - `lamp_in_hand` - 已获得灯笼

- **关键方法**:
  - `_on_new_game_requested()`: 通过开场动画开始新游戏
  - `spawn_random_shadow()`: 生成阴影实体
  - `reset_progress()`: 重置游戏进度

### 2. 事件系统 (Events)

**路径**: `scripts/globals/events.gd`

用于系统间解耦通信的中央事件总线。

### 3. 对话系统

**路径**: `scripts/globals/dialog_manager.gd`

管理游戏内对话和字幕。

**相关类**:
- `scripts/classes/dialog.gd`
- `scripts/classes/dialog_piece.gd`
- `scripts/classes/dialog_component.gd`

### 4. 音频系统

**路径**:
- `scripts/globals/sfx_manager.gd` - 音效
- `scripts/music_manager.gd` - 背景音乐
- `addons/ovani player/OvaniPlayer.gd` - 音乐播放插件

### 5. 过渡系统

**路径**: `scripts/globals/transition_manager.gd`

处理场景过渡和加载画面。

---

## 玩家系统

### 角色控制器

**路径**: `scenes/player/player_character.gd`

基于 Ultimate Character Controller 插件的 `UCharacterBody3D` 构建。

**功能**:
- 行走、冲刺、蹲伏
- 头部摆动
- 跳跃
- 第一人称视角

**输入操作**:
| 操作 | 按键 |
|------|------|
| move_left/right | A/D |
| move_forward/backward | W/S |
| action_sprint | Shift |
| action_crouch | Ctrl |
| interact | E |
| light | F |
| drop | Q |
| pause | Esc |

### HUD

**路径**: `scenes/player/hud_layer.gd`

显示准星和交互提示。

---

## 炼金系统

### 成分类

**路径**: `scripts/classes/ingredient.gd`

核心炼金组件，包含转化逻辑:

**成分类型**:
- 基础: 水银、硫磺、金、银、盐
- 衍生: 精炼水银、精炼朱砂
- 成品: 火焰棒、贤者之石

**合成配方**:
```
火焰棒:
  黄色液体 + 磷 → 火焰棒
  香蕉 + 钾 → 钾粉 → 火焰棒

贤者之石:
  水银 → 精炼水银 → 朱砂
  硫磺 → 精炼硫磺 → 朱砂
  朱砂 → 朱砂粉 →  Nigredo
  金 + Nigredo → Albedo
  盐 + Albedo → 贤者之石
```

### 分配器系统

**路径**: `scripts/classes/dispenser_component.gd`

生成成分的分配器节点。

### 炼金台

**路径**: `scenes/alchemy/`

| 场景 | 用途 |
|------|------|
| `cauldron.tscn` | 合成容器 |
| `furnace.tscn` | 加热 |
| `mortar.tscn` | 研磨 |
| `still_v2.tscn` | 蒸馏 |

---

## 阴影/恐怖系统

### 阴影实体

**路径**: `scenes/shadow/shadow.gd`

追逐玩家的敌对实体。

**组件**:
- `scenes/shadow/darkness.gd` - 生成点控制器
- `scenes/shadow/eyes.gd` - 视觉指示器
- `scenes/shadow/shadow_orbit.gd` - 移动模式

### 恐惧系统

**路径**: `scenes/player/fear_effect.gd`

阴影靠近时的视觉效果。

### 触发器

**路径**: `scripts/triggers/`

| 脚本 | 用途 |
|------|------|
| `basement_trigger.gd` | 区域触发器 |
| `get_lamp.gd` | 灯笼拾取 |
| `shadow_crawl.gd` | 阴影爬行事件 |
| `shadow_crawl_animation.gd` | 动画触发 |

---

## 交互系统

### 交互对象

**路径**: `scenes/interactable/`

| 场景 | 脚本 |
|------|------|
| `door_scene.tscn` | `door_scene.gd` |
| `drawer.gd` | 抽屉控制器 |
| `interactive_highlight.gd` | 高亮效果 |

### 交互组件

**路径**: `scripts/classes/interaction_component.gd`

用于交互对象的可复用组件。

---

## UI 系统

### 主菜单

**路径**: `scenes/ui/main_menu.gd`

### 暂停菜单

**路径**: `scenes/ui/pause_layer.gd`

### 设置

**路径**: `scenes/ui/settings.gd`

### 对话层

**路径**: `scenes/ui/dialog_layer.gd`

### 文本/字幕层

- `scenes/ui/text_layer.gd` - 书页
- `scenes/ui/subtitle_layer.gd` - 字幕

---

## 世界系统

### 房屋环境

**路径**: `scenes/house/house.gd`

### 道具

**路径**: `scenes/props/`

- 书籍 (`book.gd`, `page.gd`)
- 蜡烛 (`candle.gd`)
- 家具

---

## 着色器

### 自定义着色器

| 着色器 | 用途 |
|--------|------|
| `pixelize.gdshader` | 复古像素效果 |
| `palette_shader.gdshader` | 调色板 |
| `_dither_shader.gdshader` | 抖动效果 |
| `sky_clouds.gdshader` | 天空云彩 |

---

## 全局组

在 `project.godot` 中定义:

- `player` - 玩家实体
- `ingredient` - 可收集物品
- `shadow_spawn_points` - 阴影生成点
- `flare` - 火焰棒对象
- `shadow` - 阴影实体
- `darkness` - 黑暗区域
- `dispenser` - 成分分配器
- `candle` - 光源

---

## 物理层

### 3D 渲染层
1. Geometry - 几何体
2. FPS_items - 第一人称物品
3. Lights - 光源
4. Shadows - 阴影
5. Ignore Light Source - 忽略光源
6. Dynamic - 动态对象

### 3D 物理层
1. Static - 环境几何体
2. Player - 玩家碰撞
3. Items - 可拾取物品
4. Interactibles - 交互对象
5. Flare - 火焰棒碰撞
6. Darkness - 黑暗区域
7. Triggers - 区域触发器
8. Shadow - 阴影碰撞
9. Furniture - 家具碰撞

---

## 自动加载节点

| 名称 | 路径 |
|------|------|
| GameManager | `scripts/globals/game_manager.gd` |
| Events | `scripts/globals/events.gd` |
| SfxManager | `scripts/globals/sfx_manager.gd` |
| MusicManager | `scripts/music_manager.gd` |
| DialogManager | `scripts/globals/dialog_manager.gd` |
| TransitionManager | `scripts/globals/transition_manager.gd` |
| Shaker | `addons/shaker/src/Shaker.gd` |

---

## 插件

| 插件 | 用途 |
|------|------|
| `ultimate_character` | FPS 角色控制器 |
| `shaker` | 相机震动效果 |
| `Todo_Manager` | TODO 跟踪 |
| `label_font_auto_sizer` | 动态字体大小 |
| `blender_godot_pipeline` | 资源管线 |
| `AutoFootStepsPlugin` | 脚步声 |
| `ovani player` | 音乐播放 |

---

## 游戏流程

```
主菜单
    ↓ (新游戏)
开场动画
    ↓
主场景 (PLAYING)
    ↓
    ├─ 探索房屋
    ├─ 寻找配方 (书籍)
    ├─ 制作物品 (炼金)
    └─ 躲避阴影
    ↓
游戏结束 (好/坏结局)
    ↓
主菜单
```

---

## 关键进度里程碑

1. **开始**: 阅读贤者之石配方 → 游戏开始，迷雾加深
2. **火焰棒制作**: `flare_already_made = true`，黑暗减少
3. **贤者之石**: 4 阶段过程，最终完成游戏

---

*基于项目分析生成*
