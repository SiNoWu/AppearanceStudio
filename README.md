# Appearance Studio（外观工作室）

AppearanceTools 的独立发行版，插件 ID 为 `appearance-studio.tools`。项目保留上游作者署名，以 AGPL-3.0-only 发布。原版代码和辅助头来自 Cabbird 1.5.1，独立构建使用 Cabbird 1.6.1 SDK。nlohmann/json 的许可证随插件包提供。

## 构建

使用 PowerShell 7、MSVC x64、Windows SDK 和 CMake。准备 Cabbird 1.6.1 SDK 与同版本 Tools 中的 `cabbird-plugin.exe`。可以用官方发布的 SDK 和 Tools，也可以从已配置并编译的 Cabbird 源码中使用 `cmake --install <构建目录> --config RelWithDebInfo --component SDK --prefix <SDK目录>` 安装 SDK。

在本仓库根目录执行以下命令，将 SDK 路径和生成器换成实际值。VS 2026 需要 CMake 4.1 或更新。VS 2022 使用 `Visual Studio 17 2022`。

```powershell
cmake -S . -B .build -G 'Visual Studio 18 2026' -A x64 '-DCabbirdSDK_DIR=D:/SDK/lib/cmake/CabbirdSDK'
cmake --build .build --config RelWithDebInfo
cmake --install .build --config RelWithDebInfo --component PluginRuntime --prefix .build/stage
```

安装后的包位于 `.build/stage/Cabbird/plugins/AppearanceStudio`。DLL 的 ID、版本、英文名称和作者来自 `manifest.json`，中文显示名在 `locales/` 中维护。

## 发布到 GitHub

1. 在 Cabbird 按 **Insert**，打开 **插件 → 第三方插件**，添加 [Appearance Studio 插件源](https://github.com/SiNoWu/AppearanceStudio/releases/latest/download/pluginmaster.json)。刷新后从 **可用** 安装，再在 **已安装** 启用并验证功能。

