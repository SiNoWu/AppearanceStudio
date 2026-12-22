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

1. 新建一个公开 GitHub 仓库，以上传本目录中的源码、构建文件和许可证。生成目录 `.build/` 与 `dist/` 由 Git 忽略。
2. 用实际的 `用户名/仓库名` 生成 Release 附件。

   ```powershell
   ./New-ReleaseAssets.ps1 `
       -PackagePath ./.build/stage/Cabbird/plugins/AppearanceStudio `
       -ValidatorPath 'D:/Tools/cabbird-plugin.exe' `
       -Repository 'SiNoWu/AppearanceStudio'
   ```

3. 在 GitHub 仓库的 **Releases → Draft a new release** 新建标签。标签使用脚本输出的版本，例如 `v1.1.0`，并选中对应的源码提交。
4. 把 `dist` 中的 `appearance-studio.tools-1.1.0.zip` 和 `pluginmaster.json` 同时上传为附件，发布为正式 Release。ZIP 文件名需要与生成的目录一致。
5. 在 Cabbird 按 **Insert**，打开 **插件 → 第三方插件**，添加 [Appearance Studio 插件源](https://github.com/SiNoWu/AppearanceStudio/releases/latest/download/pluginmaster.json)。刷新后从 **可用** 安装，再在 **已安装** 启用并验证功能。

发布更新时只需递增 `manifest.json` 的版本，重新构建并发布同版本标签和附件。保持插件 ID 稳定，原设置和更新记录会继续归属这个独立插件。原 AppearanceTools 的设置属于旧 ID，首次安装独立版会使用自己的配置目录。
