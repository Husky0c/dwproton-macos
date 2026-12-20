# DWProton macOS

DWProton macOS 是面向 Intel macOS 的 Wine 运行时，基于 DWProton 11.0-17 使用的 Wine 源码。可在 Heroic 中作为自定义运行时启动 32 位和 64 位 Windows 程序。

## 系统要求

- Intel x86_64 处理器。
- macOS 部署目标为 14.0。
- Vulkan 程序依赖 1401 NVIDIA NVK 驱动提供的 `/Library/GPUBundles/nvmtl/libvulkan.1.dylib`。[NVK 驱动文档](https://github.com/HighDelay/nvidia-macos-driver-nvk)

## 安装

1. 下载 `dwproton-x64-macos-11.0.6.tar.gz` 和 `SHA256SUMS`。[预览版下载](https://github.com/Husky0c/dwproton-macos/releases) · [版本说明](CHANGELOG.md)
2. 在下载目录校验并解压。

   ```sh
   shasum -a 256 -c --ignore-missing SHA256SUMS &&
     tar -xzf dwproton-x64-macos-11.0.6.tar.gz
   ```

3. 将解压得到的 `dwproton-x64-macos-11.0.6.app` 放入 `~/Library/Application Support/heroic/tools/wine/`。
4. 重启 Heroic，在游戏设置的 Wine 版本中选择 **DWProton macOS x64 - 11.0.6**。

安装后可从终端检查运行时版本。

```sh
"$HOME/Library/Application Support/heroic/tools/wine/dwproton-x64-macos-11.0.6.app/Contents/Resources/wine/bin/wine" --version
```

Heroic 显示 macOS 发行版本 `11.0.6`。从发行标签构建的 `wine --version` 显示 `v11.0.6 (CachyOS)`，Wine 基线版本为 `11.0`。

## 输出设备与性能选项

游戏选择系统默认播放设备或 `macOS Default Output` 时，声音跟随 macOS 默认输出。蓝牙耳机断开后，声音可能转到扬声器。重新连接后，若系统仍选用扬声器，请在 macOS 声音设置中选择耳机。需要固定输出时，直接在游戏里选具体设备。此功能适用于播放，不切换麦克风。

64 位 Vulkan 动态状态和直接绘制批处理默认开启。可在 Heroic 中设置 `DWPROTON_VK_BATCH_DRAWS=0` 单独关闭绘制批处理，或用 `DWPROTON_VK_BATCH_STATE=0` 关闭两者。使用 GameController 原始鼠标输入时，默认短暂缓存窗口命中结果，可用 `DWPROTON_MAC_RAW_MOUSE_TARGET_CACHE=0` 关闭。原始鼠标输入仍需单独启用。

## MSync

在 Heroic 的游戏环境变量里添加 `WINEMSYNC=1`，即可启用 macOS 的 Mach 同步后端。MSync 默认关闭。切换设置前，先退出同一 Wine 容器里的所有程序并停止该容器的 wineserver。启动日志出现 `msync: up and running.` 表示已启用。

命令行可对目标容器执行以下命令，再用所需的 `WINEMSYNC` 设置启动程序。

```sh
WINEPREFIX=/path/to/prefix /path/to/dwproton-x64-macos-11.0.6.app/Contents/Resources/wine/bin/wineserver -k
```

## 兼容性

验证环境为 macOS 26.7.3、Intel Core i5-12600KF 和 NVIDIA GeForce RTX 5060。主分支构建通过了 32 位和 64 位 Windows 程序的基础运行测试。Apple Silicon 和其他显卡的兼容性待验证。

NIKKE 已在开发构建中通过官方启动器进入大厅。测试时在游戏的 Wine 容器中单独配置了 DXVK。运行时内置 FFmpeg 和 GStreamer，并在 macOS 上为 NIKKE 自动使用软件视频帧，恢复登录和招募页面的 H.264 MP4 背景。游戏的 D3D11 渲染仍可使用 DXVK。若官方启动器的内嵌浏览器无法显示，可在 Heroic 的 NIKKE 条目中设置以下环境变量。

```sh
export DWPROTON_NIKKE_BROWSER_ARGS='--disable-gpu --disable-gpu-compositing --disable-software-rasterizer --use-gl=disabled --in-process-gpu --disable-features=ForceSWDCompWhenDCompFallbackRequired'
```

使用 WebView2 的应用可设置 `DWPROTON_WEBVIEW2_GDI=1`，启用 macOS 对跨进程 WebView2 软件绘制窗口的合成。`DWPROTON_WEBVIEW2_BROWSER_ARGS` 为 WebView2 浏览器主进程追加参数。

鸣潮国服的验证配置使用关闭了 WPF 透明窗口的启动器 `3.1.0.1`，并在独立 Wine 容器中配置 WebView2 `158.0.4370.33`。将 `msedgewebview2.exe` 的兼容模式设为 Windows 10，并在启动器的环境中添加以下变量。Wine 更新容器后，应重新确认兼容模式。

```sh
export DOTNET_SYSTEM_GLOBALIZATION_USENLS=1
export WEBVIEW2_BROWSER_EXECUTABLE_FOLDER='C:\Program Files (x86)\Microsoft\EdgeCore\158.0.4370.33'
export WEBVIEW2_USER_DATA_FOLDER='C:\users\steamuser\AppData\Local\WutheringWavesWebView2'
export DWPROTON_WEBVIEW2_GDI=1
export DWPROTON_WEBVIEW2_BROWSER_ARGS='--disable-gpu --disable-gpu-compositing --disable-software-rasterizer --use-gl=disabled --in-process-gpu --disable-features=ForceSWDCompWhenDCompFallbackRequired'
```

### 战网登录窗口

在 Heroic 中，将 Windows 版战网安装到该条目使用的 Wine 容器，然后启动这个容器里的 `Battle.net.exe`。如果登录窗口只显示外框，在该条目的「高级」设置中找到「游戏参数（在命令后运行）」，输入以下参数。DWProton macOS 11.0.2 在本机用这组参数显示了战网登录表单。

```text
--disable-gpu-compositing --from-launcher --in-process-gpu --use-gl=swiftshader
```

这些参数让战网的内嵌浏览器使用软件合成，游戏仍可使用自己的图形后端。国服验证还使用了 `--detected-region=CN --detected-country=CN`，以及原国服客户端保存的地区和登录地址。迁移旧容器时，检查战网保存的上次登录地区是否仍指向其他区服。

如果战网日志同时报告 `Agent.exe` 的 `0x800B0100` 签名错误，请检查容器中的 `C:\ProgramData\Battle.net\Agent\Agent.exe` 是否完整，并用官方安装程序修复该容器。

### 守望先锋 DX11

如果游戏日志显示 `NVIDIA GeForce 6800` 和 `Selected graphics API is not supported`，可在守望先锋的 Wine 容器中安装同一版本的 64 位 DXVK `d3d11.dll` 和 `dxgi.dll`。在 `HKCU\Software\Wine\AppDefaults\Overwatch.exe\DllOverrides` 中将 `d3d11` 和 `dxgi` 设为 `native,builtin`。

本机的 RTX 5060 使用 NVK 时，还需要在 `_retail_/dxvk.conf` 中设置 `dxvk.enableDescriptorBuffer = False` 才能显示主菜单的背景和图标。已使用 DWProton macOS 11.0.2 从国服战网启动到游戏主菜单。[NVK 的 DXVK 配置说明](https://github.com/HighDelay/nvidia-macos-driver-nvk/tree/main/nvk/wine-macos)

需要通过 GameController 读取相对鼠标位移时，可在该容器的 `HKCU\Software\Wine\AppDefaults\Overwatch.exe\Mac Driver` 中添加字符串 `UseGameControllerMouse`，值设为 `y`。该选项默认关闭。若要恢复 AppKit 的默认输入路径，删除该设置。

## 从源码构建

```sh
git clone https://github.com/Husky0c/dwproton-macos.git
cd dwproton-macos
```

仓库包含完整的 Wine 源码。构建文档列出了 Intel macOS 所需的工具链、依赖和命令。[构建指南](BUILD.md)

预览版的 Release 附有对应的源码包。当前源码基于 Dawn Winery 的 Wine 提交 `a45ed99`。[DWProton](https://dawn.wine/dawn-winery/dwproton) · [上游 Wine 源码](https://dawn.wine/dawn-winery/wine-dwproton/commit/a45ed99f3b9898eaec1303458bf40d082a6565b7)

## 许可证

Wine 及本项目的移植改动采用 LGPL-2.1-or-later。随运行时分发的第三方组件保留各自的许可证。[Wine 许可证](COPYING.LIB) · [第三方组件](THIRD_PARTY.md)
