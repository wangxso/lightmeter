# 测光表应用 (LightMeter App)

基于HarmonyOS NEXT的测光表应用，使用ArkTS开发。

## 项目结构

```
lightmeter/
├── AppScope/                          # 应用全局配置
│   ├── app.json5                      # 应用配置文件
│   └── resources/                     # 全局资源
├── entry/                             # 主模块
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── entryability/         # 应用入口
│   │   │   │   └── EntryAbility.ets
│   │   │   ├── models/               # 数据模型
│   │   │   ├── services/             # 业务服务
│   │   │   ├── viewmodels/           # 视图模型
│   │   │   ├── components/           # UI组件
│   │   │   └── pages/                # 页面
│   │   ├── resources/                # 模块资源
│   │   │   └── base/
│   │   │       ├── element/          # 字符串、颜色等资源
│   │   │       └── profile/          # 配置文件
│   │   └── module.json5              # 模块配置（包含权限声明）
│   ├── build-profile.json5           # 模块构建配置
│   ├── hvigorfile.ts                 # 模块构建脚本
│   └── oh-package.json5              # 模块依赖配置
├── build-profile.json5               # 项目构建配置
├── hvigorfile.ts                     # 项目构建脚本
└── oh-package.json5                  # 项目依赖配置
```

## 权限配置

应用已在 `entry/src/main/module.json5` 中声明摄像头权限：

```json
"requestPermissions": [
  {
    "name": "ohos.permission.CAMERA",
    "reason": "$string:camera_permission_reason",
    "usedScene": {
      "abilities": ["EntryAbility"],
      "when": "inuse"
    }
  }
]
```

## 开发环境

- **IDE**: DevEco Studio
- **API Level**: 12+
- **语言**: ArkTS
- **UI框架**: ArkUI

## 开始开发

1. 使用DevEco Studio打开项目
2. 配置HarmonyOS SDK
3. 连接设备或启动模拟器
4. 点击运行按钮构建并安装应用

## 下一步

按照 `.kiro/specs/lightmeter-app/tasks.md` 中的任务列表继续实现功能。
