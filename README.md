# LoongArch OpenCV 交叉编译工具

本项目包含用于将 OpenCV 4.10.0 交叉编译并部署到 Loongson 2k300 (LoongArch64) 开发板的脚本和工具。

## 功能特性

- **自动下载与编译**: 自动下载 OpenCV 4.10.0 源码并配置交叉编译环境。
- **针对 2k300 优化**: 禁用了不支持的 LSX 指令集，确保在 Loongson 2k300 上稳定运行。
- **一键部署验证**: 提供脚本将库文件和测试程序自动部署到开发板并运行验证。
- **V4L2 支持**: 开启了 V4L2 支持，适合摄像头应用开发。

## 文件说明

- `build_opencv.sh`: 主编译脚本。下载源码，配置 CMake，编译并打包生成的库文件。
- `loongarch64.toolchain.cmake`: CMake 交叉编译配置文件。
- `test_opencv.cpp`: C++ 测试程序源码，用于验证 OpenCV 库是否正常工作（画圆并保存图片）。
- `build_test.sh`: 编译测试程序的脚本。
- `deploy_and_verify.sh`: 部署脚本。将编译好的包和测试程序上传到开发板，设置环境变量并运行测试。

## 使用方法

### 1. 环境准备

确保你的主机环境已经安装了 `cmake` 和 `loongarch64-linux-gnu-gcc` 交叉编译工具链。

### 2. 编译 OpenCV

运行以下命令开始编译：

```bash
./build_opencv.sh
```

编译完成后，会在当前目录下生成 `opencv-loongarch64.tar.gz` 压缩包。

### 3. 编译测试程序

```bash
./build_test.sh
```

这将生成 `test_opencv_app` 可执行文件。

### 4. 部署与验证

将开发板连接到网络，并确保可以通过 SSH 访问（默认用户 root）。

```bash
# 用法: ./deploy_and_verify.sh <开发板IP>
./deploy_and_verify.sh 192.168.214.82
```

脚本会自动：
1. 上传 OpenCV 库包和测试程序。
2. 在开发板上解压库文件。
3. 设置 `LD_LIBRARY_PATH`。
4. 运行测试程序。
5. 检查是否生成 `test_output.jpg`。

## 常见问题

- **LSX 错误**: 如果遇到 "Missing support for required CPU baseline features (LSX)"，请确保使用了本项目中更新过的 `build_opencv.sh`，其中已设置 `-DCPU_BASELINE=""`。
- **tar 错误**: 2k300 上的 BusyBox tar 可能不支持某些参数，部署脚本已针对此进行了兼容性处理。
