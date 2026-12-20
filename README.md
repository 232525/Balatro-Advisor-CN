# Balatro Advisor CN

《小丑牌》简体中文决策助手 · **5.0.0-cn.2** · [English](README.en.md) · [算法与实测](README.zh-CN.md)

这是基于 [Frye 的 Balatro Advisor](https://github.com/fryezero/balatro-advisor) 独立维护的社区版本。在游戏内比较出牌和弃牌方案，也可以查看盲注、商店、消耗牌和补充包建议。计算在本地完成，无需模型或 API 密钥。

## 这一手怎么打

打开简体中文界面，先看右侧栏顶部的建议。可以换牌时，表格最多给出三组方案。每行依次显示**弃哪些牌、换后均分、过关率或达标率**。均分只看下一手，过关率还会考虑本轮剩余的出牌机会。

| 想做什么 | 手柄 | 键盘或鼠标 |
| --- | --- | --- |
| 预选助手推荐的下一步 | 短按右摇杆 `R3` | 按 `1` 或点击推荐按钮 |
| 切换并预选弃牌组合 | 短按左摇杆 `L3` 循环切换 | `Tab` 下一组，`Shift + Tab` 上一组，或点击表格行 |
| 执行已预选的操作 | 短按 `R3` 确认 | 按空格或点击显示「[空格]」的按钮 |
| 收起或展开侧栏 | 长按 `L3` 0.8 秒 | 按 `H` |
| 开始或停止自动操作 | 长按 `R3` 0.8 秒 | 按键盘 `A` 或点击右侧独立按钮 |

手柄操作时，垂直按下摇杆直到听到或感觉到咔哒一声。想照推荐打就短按两次 `R3`，第一次预选，看到绿色确认按钮后再按一次执行。如果已经用 `L3` 选好弃牌，只需按一次 `R3`。长按生效后松手不会再触发短按。

点击表格行只会把对应手牌抬起，金色标出当前方案。开启自动操作后，助手会按推荐执行出牌、弃牌、购买等操作。若 Steam 占用 `Shift + Tab`，可用 `Tab` 循环切换。

## 安装到 Windows Steam 版

先退出游戏，备份存档及已有的 Mod。下载 [源码 ZIP](https://github.com/232525/Balatro-Advisor-CN/archive/refs/heads/main.zip) 并解压，在含 `scripts` 的目录打开 PowerShell。也可以使用 Git 获取源码。

```powershell
git clone https://github.com/232525/Balatro-Advisor-CN.git
cd Balatro-Advisor-CN
```

**已安装 Lovely、Steamodded 和 Divvy’s Preview** 的玩家建议只更新助手。脚本会备份已有 Advisor 的顶层文件并保留 `config.lua`。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -OnlyMod
```

**首次安装**可运行完整脚本。它会下载并安装依赖，替换已有的 Steamodded、Divvy’s Preview 和 Advisor 目录，应用兼容补丁，并将 Steamodded 的成就设置改为 2。已有自定义 Mod 的玩家请先确认备份。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

重新启动游戏，语言选简体中文。若侧栏没有出现，请在 `%APPDATA%\Balatro\Mods\lovely\log` 最新日志中搜索 `Balatro Advisor CN v5.0.0-cn.2 loaded`。此版沿用上游的 Mod ID，避免与原版同时启用。

## 搜索与验证

普通局面最多初筛 20 组弃牌，入围方案各模拟 200 次。最后一次出牌无法直接过关时增加到 500 次。只剩一次弃牌且只补一张等条件满足时，遍历剩余牌。所有概率均为局面估算，特殊规则和其他 Mod 可能影响实际结算。

中文侧栏主要在 Windows 桌面环境验证。其他平台的安装方式见 [英文说明](README.en.md)。[中文技术说明](README.zh-CN.md) 包含测试命令、性能数据和已知限制。

## 来源与许可

- 基于 [fryezero/balatro-advisor 的 610188d](https://github.com/fryezero/balatro-advisor/tree/610188db127ca63063e9187811c188860b43eed4)，保留 Frye 的 [MIT 许可](LICENSE)。
- 本仓库的 Steamodded 兼容补丁及其中的上游代码单独说明，详见 [第三方声明](THIRD_PARTY_NOTICES.md)。
- 本项目为社区 Mod，需自备《小丑牌》。仓库不含游戏本体或存档。
