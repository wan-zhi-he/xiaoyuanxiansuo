# 迷雾档案——旧图书馆谜案

> 基于 HarmonyOS ArkTS / ArkUI 的悬疑线索推理与多结局探索应用

## 一、项目简介

《迷雾档案》是一款以旧图书馆失窃案为舞台的离线文字推理游戏。玩家从“新的开始”进入案件，在借阅大厅、书库夹层、馆员休息室三个场景中搜查物品、询问管理员、输入抽屉密码、联想线索并作出最终判断。

故事从一本常读的书被借走开始。玩家在与管理员的交谈中发现端倪，逐步获得九条线索，并通过证据组合解锁三个不同结局。

项目使用纯 ArkTS / ArkUI 实现，不依赖在线服务器或 AI 生成剧情。

## 二、功能

### 1. 场景探索

- **借阅大厅**：与管理员交谈、查看地面、前往书库夹层。
- **书库夹层**：翻找书架、查看角落木盒、前往休息室或返回大厅。
- **馆员休息室**：查看桌面、观察窗台、尝试打开抽屉、提交推理或返回书库夹层。

场景使用三张 1080×1920 的原创暗色插画作为背景，交互热点覆盖在对应物体上。

### 2. 线索收集与线索板

- 共 **9 条线索**：6 条基础线索（褪色便签、破损书签、半杯凉茶、抽屉日记、窗边录音笔、藏书印章）和 3 条件推理/对话线索（线索A、线索B、线索C）。
- 获得线索时弹出全屏插画与名称，可在**线索板**中查看缩略图、名称和完整描述。
- 线索板会显示“已收集 X 条”；线索不足时可看到空状态提示。

### 3. 线索联想

- 线索板右上角提供“联想”按钮，进入联想模式后可点击线索进行多选，选好后再次点击“联想”进行判定。
- **线索A**：同时选择`破损书签`、`窗边录音笔`、`半杯凉茶`，得到：

  > 种种迹象表明，是临时工偷走了手稿，但管理员在其中扮演了什么身份呢？

- **线索B**：同时选择`藏书印章`、`褪色便签`、`抽屉日记`，得到：

  > 看来是老馆员不愿作品被商业出版，昨天偷偷拿走了手稿。

- 不包含上述任一完整组合的选择会联想失败，并提示重新思考；已经得到的联想线索不会重复加入或重复增加进度。

### 4. 管理员对话与密码抽屉

- 首次询问管理员会得到案件信息，解锁大厅的“查看地面”热点，并增加一次进度。
- `褪色便签`内容为`抽#的##1234`，其中包含抽屉的四位密码。
- 没有褪色便签时尝试打开抽屉，只会提示`上面有个密码锁，但我还不知道密码`，不会进入密码输入。
- 拥有便签后，输入密码`1234`可以打开抽屉并获得“抽屉日记”；输错会显示“密码错误”，不会改变进度或线索。
- 获得**线索A**后再次与管理员对话，会触发管理员的坦白并自动获得**线索C**；该线索只发放一次。

### 5. 推理与多结局

顶部会实时显示调查进度`n/10`、当前场景名，并在可以联想时给出“似乎可以进行联想。”的提示。

| 结局 | 解锁条件 | 结果 |
|---|---|---|
| 公开真相 | 拥有线索A | 上报馆方，找回遗稿 |
| 善意隐瞒 | 拥有线索B | 尊重老馆员，保守秘密 |
| 自首 | 拥有线索C | 管理员自首，和临时工一起进了监狱 |

- 结局选择界面只会提供当前已经解锁的选项。
- 尚未收齐关键线索时提交推理，会先弹出确认框“似乎还有线索没有收集，确定要结案吗？”；可以继续调查，也可以确定结案。
- 进入结局后可点击“重新开始”，或在游戏过程中重新调查。

### 6. 存档与开始流程

- 开始页提供“新的开始”和“读取存档”两个入口。
- 使用 HarmonyOS Preferences 持久化游戏状态，保存进度、当前场景、已获得线索、接受调查状态、管理员对话标记、抽屉状态、结局状态等。
- 开场介绍后点击“开始调查”按钮才会进入调查；该接受调查状态会写入存档，若在开场页结束进程，重新读取存档后仍会继续显示开场页。
- 获得线索、使用密码、联想、管理员对话、切换场景等状态变化都会自动保存；重新启动应用后点击“读取存档”可恢复进度。
- 顶部提供“删除存档”入口并带有二次确认；删除后返回开始页。
- 使用 ArkUI `@State`、`@Prop` 和自定义组件管理界面状态，业务规则集中在 `GameLogic.ets` 中。

## 三、界面截图

以下截图均来自本地 HarmonyOS 手机模拟器（API 17）中实际运行的应用，已裁去系统状态栏和底部导航条。

| 开始页 | 借阅大厅 | 书库夹层 |
|:---:|:---:|:---:|
| ![开始页](docs/screenshots/01_start_screen.jpg) | ![借阅大厅](docs/screenshots/02_hall.jpg) | ![书库夹层](docs/screenshots/03_stack.jpg) |
| **馆员休息室** | **管理员对话** | **管理员坦白** |
| ![馆员休息室](docs/screenshots/04_restroom.jpg) | ![管理员对话](docs/screenshots/05_admin_dialogue.jpg) | ![管理员坦白](docs/screenshots/06_admin_confession.jpg) |
| **获得线索展示** | **抽屉密码验证** | **线索板** |
| ![获得线索展示](docs/screenshots/07_clue_reveal.jpg) | ![抽屉密码验证](docs/screenshots/08_password_dialog.jpg) | ![线索板](docs/screenshots/09_clue_board.jpg) |
| **线索联想** | **结局选择** | **自首结局** |
| ![线索联想](docs/screenshots/10_association.jpg) | ![结局选择](docs/screenshots/11_ending_choices.jpg) | ![自首结局](docs/screenshots/12_ending_surrender.jpg) |

## 运行录屏

[点击查看或下载项目运行录屏](docs/video/demo.mp4)

> 录屏文件约 147 MB，使用 Git LFS 存储。若克隆仓库后视频文件只有几百字节，请安装 Git LFS 并执行 `git lfs pull`。

## 四、开发环境

| 项目 | 版本／说明 |
|---|---|
| 开发工具 | DevEco Studio 5.0.13.240 |
| 目标平台 | HarmonyOS |
| 目标 SDK／兼容 SDK | 5.0.5(17) |
| 开发语言 | ArkTS |
| UI 框架 | ArkUI（Stage 模型） |
| 构建工具 | Hvigor 5.17.6（DevEco Studio 自带） |
| 自带 Node.js | v18.20.1 |
| 持久化 | Preferences（`@kit.ArkData`） |
| 测试框架 | `@ohos/hypium` 1.0.21、`@ohos/hamock` 1.0.0 |
| 运行验证 | 本地 phone 模拟器，API 17 |
| 应用包名 | `com.example.myapplication` |

## 五、运行方法

### 方式一：在 DevEco Studio 中运行（推荐）

1. 安装并打开 **DevEco Studio 5.0.13** 或兼容版本。
2. 打开本项目目录 `MyApplication`，等待项目同步完成；若依赖未安装，可先执行 Sync 或 `ohpm install`。
3. 启动 **Device Manager → Local Emulator** 中的 Phone 模拟器（API 17），或连接 HarmonyOS 设备。
4. 打开 **File → Project Structure → Signing Configs** 配置签名。真机运行需要本人华为账号自动签名；本地模拟器按 DevEco Studio 提示完成配置即可。
5. 运行配置选择 `entry`，运行目标选择已启动的模拟器／设备，点击 **Run**。
6. 应用启动后进入开始页：
   - 点击“新的开始”阅读开场，再点击“开始调查”进入借阅大厅；
   - 中途退出或重新启动后，点击“读取存档”恢复进度。

> 仓库中的 `build-profile.json5` 没有固定 `signingConfigs`。因此命令行直接打包会生成未签名 HAP，只适合构建检查；安装到模拟器／真机请使用 DevEco Studio 的自动签名运行。

### 方式二：命令行构建 HAP

在项目根目录打开 PowerShell，执行以下命令（若 DevEco Studio 安装路径不同，请调整前三行）：

```powershell
$env:DEVECO_SDK_HOME = "D:\huawei\DevEco Studio\sdk"
$env:JAVA_HOME = "D:\huawei\DevEco Studio\jbr"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"

& "D:\huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" --mode module -p module=entry@default -p product=default -p requiredDeviceType=phone assembleHap --no-daemon
```

构建成功后，产物位于：

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

## 六、玩法流程

1. 开始页点击“新的开始”，阅读开场后点击“开始调查”进入借阅大厅。
2. 点击“管理员”，首次对话后解锁“查看地面”，点击获得`褪色便签`。
3. 前往书库夹层，翻找书架获得`破损书签`，查看角落木盒获得`藏书印章`。
4. 前往馆员休息室，查看桌面获得`半杯凉茶`；观察窗台获得`窗边录音笔`。
5. 点击“尝试打开抽屉”，输入密码`1234`，打开抽屉获得`抽屉日记`。
6. 打开线索板，点击“联想”：
   - 选择`破损书签`、`窗边录音笔`、`半杯凉茶`，联想得到线索A；
   - 选择`藏书印章`、`褪色便签`、`抽屉日记`，联想得到线索B。
7. 回到借阅大厅询问管理员，听到坦白并获得线索C。
8. 回到馆员休息室，点击“提交推理，做出判断”，从已解锁的结局中选择一个。
9. 想重新体验时，可在结局页点击“重新开始”，或在顶部“删除存档”后回到开始页。

## 七、自动化测试

本地单元测试位于 `entry/src/test/LocalUnit.test.ets`，使用 `@ohos/hypium`，共 **12 条**，不依赖模拟器或界面，主要覆盖：

- 正常获得线索增加进度；重复获得同一线索不重复增加进度；
- 没有便签或密码错误时不能打开抽屉；
- 管理员首次对话、重复对话、获得线索A后的坦白、坦白后不重复获得线索C；
- 线索A、线索B的联想，且选择顺序不影响结果；
- 错误组合联想失败、少于两条线索不能联想、已获得的联想线索不重复加入或增加进度。

运行方式：在 DevEco Studio 中打开 `entry/src/test/LocalUnit.test.ets`，右键选择 **Run 'LocalUnit.test.ets'**，或点击测试套件旁的绿色运行按钮。选择 **Local Test** 后，在底部 Run／Test 面板即可查看通过数量与每条用例结果。

只检查测试代码能否编译，可在项目根目录执行：

```powershell
& "D:\huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" --mode module -p module=entry@default -p "unit.test.replace.page=../../../.test/testability/pages/Index" -p product=default -p pageType=page -p isLocalTest=true -p unitTestMode=true -p buildRoot=.test UnitTestBuild --no-daemon
```

`UnitTestBuild` 只编译测试；要得到实际的通过／失败测试报告，请在 DevEco Studio 中运行测试套件。

## 八、项目结构

```text
MyApplication
├── AppScope/                             # 应用级配置、名称与图标
├── entry/
│   ├── build-profile.json5               # 模块构建配置
│   └── src/
│       ├── main/
│       │   ├── module.json5              # EntryAbility 与模块配置
│       │   ├── ets/
│       │   │   ├── entryability/         # 应用入口
│       │   │   ├── model/
│       │   │   │   ├── GameTypes.ets     # 状态、线索、结果接口与常量
│       │   │   │   ├── GameLogic.ets     # 收集、对话、密码、联想、结局等纯逻辑
│       │   │   │   ├── GameStorage.ets   # Preferences 存档、读取、重置与校验
│       │   │   │   └── ClueArt.ets       # 线索插画资源映射
│       │   │   ├── commponent/           # ClueBoard、ClueReveal、Dialogs 组件
│       │   │   └── pages/Index.ets       # 开始页、游戏场景、HUD 与交互
│       │   └── resources/rawfile/
│       │       ├── beijing/              # 借阅大厅、书库夹层、馆员休息室背景
│       │       └── clue/                 # 六张基础线索插画
│       ├── test/LocalUnit.test.ets       # 12 条本地逻辑单元测试
│       └── ohosTest/                     # 设备侧测试入口（模板）
├── docs/screenshots/                     # README 使用的真实运行截图
├── build-profile.json5                   # 工程级构建配置
├── oh-package.json5                      # 依赖配置
└── README.md
```

## 九、版本与说明

- 存档仅保存在本机应用数据中，不上传网络。
- 截图展示的进度为实际完整流程运行得到的 `10/10`，线索A、线索B、线索C均已获得，因此结局选择页同时显示三个选项。
- 若清除应用数据或卸载应用，本地存档会一并丢失。
