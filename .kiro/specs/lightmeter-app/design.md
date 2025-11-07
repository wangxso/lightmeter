# 设计文档

## 概述

LightMeter应用是一个基于鸿蒙HarmonyOS NEXT的测光表应用，使用ArkTS语言开发。应用通过设备摄像头采集光线数据，计算EV值，并根据用户输入的参数（ISO、光圈或快门速度）计算出正确的曝光设置。

### 技术栈

- **开发语言**: ArkTS (TypeScript的超集)
- **UI框架**: ArkUI声明式开发范式
- **目标平台**: HarmonyOS NEXT (API 12+)
- **核心能力**: 
  - Camera Kit (摄像头访问)
  - Preferences (数据持久化)

## 架构

### 整体架构

应用采用MVVM (Model-View-ViewModel) 架构模式：

```
┌─────────────────────────────────────────┐
│              View Layer                  │
│         (ArkUI Components)               │
│  - CameraPreview                         │
│  - ControlPanel                          │
│  - ResultDisplay                         │
└──────────────┬──────────────────────────┘
               │ Data Binding
┌──────────────▼──────────────────────────┐
│          ViewModel Layer                 │
│  - LightMeterViewModel                   │
│    • 状态管理                             │
│    • 业务逻辑协调                         │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│           Model Layer                    │
│  - CameraService (摄像头管理)            │
│  - ExposureCalculator (曝光计算)         │
│  - SettingsManager (设置管理)            │
└─────────────────────────────────────────┘
```

### 模块划分

1. **UI模块** (`pages/` 和 `components/`)
   - MainPage: 主页面，包含摄像头预览和控制面板
   - CameraPreview: 摄像头预览组件
   - ControlPanel: 参数输入和模式切换组件
   - ResultDisplay: 计算结果显示组件

2. **服务模块** (`services/`)
   - CameraService: 封装摄像头操作
   - ExposureCalculator: 曝光计算逻辑
   - SettingsManager: 设置持久化管理

3. **模型模块** (`models/`)
   - ExposureSettings: 曝光参数数据模型
   - CalculationMode: 计算模式枚举

## 组件和接口

### 1. CameraService

负责摄像头的初始化、预览和光线数据采集。

```typescript
interface ICameraService {
  // 初始化摄像头
  initialize(): Promise<void>;
  
  // 开始预览
  startPreview(surfaceId: string): Promise<void>;
  
  // 停止预览
  stopPreview(): void;
  
  // 获取当前光线强度 (返回EV值)
  getCurrentEV(): number;
  
  // 释放资源
  release(): void;
}
```

**实现要点**:
- 使用 `@ohos.multimedia.camera` 模块
- 通过摄像头的ISO和曝光时间计算EV值
- 使用定时器每200ms采集一次数据并平滑处理

### 2. ExposureCalculator

实现曝光三角（ISO、光圈、快门速度）的计算逻辑。

```typescript
interface IExposureCalculator {
  // 根据EV、ISO和光圈计算快门速度
  calculateShutterSpeed(ev: number, iso: number, aperture: number): number;
  
  // 根据EV、ISO和快门速度计算光圈
  calculateAperture(ev: number, iso: number, shutterSpeed: number): number;
  
  // 将快门速度转换为标准档位
  toStandardShutter(speed: number): string;
  
  // 将光圈值转换为标准档位
  toStandardAperture(aperture: number): string;
}
```

**曝光计算公式**:
```
EV = log2(N² / t) - log2(ISO / 100)

其中:
- N = 光圈值 (f-number)
- t = 快门速度 (秒)
- ISO = 感光度
```

**标准档位**:
- 光圈: f/1.4, f/2, f/2.8, f/4, f/5.6, f/8, f/11, f/16, f/22
- 快门: 1/8000, 1/4000, 1/2000, 1/1000, 1/500, 1/250, 1/125, 1/60, 1/30, 1/15, 1/8, 1/4, 1/2, 1, 2, 4, 8, 15, 30

### 3. SettingsManager

管理用户设置的持久化存储。

```typescript
interface ISettingsManager {
  // 保存设置
  saveSettings(settings: ExposureSettings): Promise<void>;
  
  // 加载设置
  loadSettings(): Promise<ExposureSettings>;
  
  // 保存计算模式
  saveMode(mode: CalculationMode): Promise<void>;
  
  // 加载计算模式
  loadMode(): Promise<CalculationMode>;
}
```

**实现要点**:
- 使用 `@ohos.data.preferences` 进行数据持久化
- 使用防抖机制，避免频繁写入

### 4. LightMeterViewModel

协调各个服务，管理应用状态。

```typescript
class LightMeterViewModel {
  // 可观察状态
  @State currentEV: number = 0;
  @State iso: number = 400;
  @State aperture: number = 5.6;
  @State shutterSpeed: number = 1/125;
  @State mode: CalculationMode = CalculationMode.CALCULATE_SHUTTER;
  @State calculatedValue: string = "";
  @State isWarning: boolean = false;
  
  // 初始化
  async initialize(): Promise<void>;
  
  // 切换计算模式
  switchMode(): void;
  
  // 更新参数
  updateISO(value: number): void;
  updateAperture(value: number): void;
  updateShutterSpeed(value: number): void;
  
  // 执行计算
  calculate(): void;
  
  // 清理资源
  dispose(): void;
}
```

## 数据模型

### ExposureSettings

```typescript
interface ExposureSettings {
  iso: number;           // ISO值 (50-6400)
  aperture: number;      // 光圈值 (1.4-22)
  shutterSpeed: number;  // 快门速度 (秒)
}
```

### CalculationMode

```typescript
enum CalculationMode {
  CALCULATE_SHUTTER = 'shutter',  // 计算快门速度
  CALCULATE_APERTURE = 'aperture' // 计算光圈
}
```

## 用户界面设计

### 主界面布局

```
┌─────────────────────────────────┐
│      [摄像头预览区域]             │
│                                   │
│         EV: 12.5                  │
│                                   │
└─────────────────────────────────┘
┌─────────────────────────────────┐
│  模式: [计算快门] [计算光圈]      │
├─────────────────────────────────┤
│  ISO:     [400  ▼]               │
│  光圈:    [f/5.6 ▼]              │
│  快门:    [显示区域]              │
├─────────────────────────────────┤
│  计算结果: 1/125s                 │
└─────────────────────────────────┘
```

### 交互流程

1. **启动流程**:
   - 请求摄像头权限 → 加载保存的设置 → 初始化摄像头 → 开始测光

2. **计算快门模式**:
   - 用户输入ISO和光圈 → 实时测光获取EV → 计算快门速度 → 显示结果

3. **计算光圈模式**:
   - 用户输入ISO和快门 → 实时测光获取EV → 计算光圈 → 显示结果

4. **模式切换**:
   - 点击模式按钮 → 切换输入/输出字段 → 保存模式设置 → 重新计算

## 错误处理

### 权限错误

- **场景**: 用户拒绝摄像头权限
- **处理**: 显示权限说明对话框，引导用户到设置页面开启权限

### 摄像头错误

- **场景**: 摄像头初始化失败或被占用
- **处理**: 显示错误提示，提供重试按钮

### 计算超出范围

- **场景**: 计算结果超出标准档位范围
- **处理**: 
  - 显示最接近的标准档位
  - 显示警告图标和提示文字
  - 建议调整其他参数

### 数据持久化错误

- **场景**: 设置保存或加载失败
- **处理**: 使用默认值，记录错误日志，不影响主要功能

## 测试策略

### 单元测试

- **ExposureCalculator**: 测试各种EV、ISO、光圈、快门组合的计算准确性
- **SettingsManager**: 测试数据保存和加载的正确性
- **档位转换**: 测试标准档位的转换逻辑

### 集成测试

- **ViewModel与Service交互**: 测试状态更新和计算流程
- **数据持久化流程**: 测试完整的保存和恢复流程

### UI测试

- **模式切换**: 验证界面元素的显示和隐藏
- **参数输入**: 验证输入控件的响应
- **实时更新**: 验证计算结果的实时显示

### 性能测试

- **测光频率**: 确保每秒至少5次采样
- **计算响应**: 确保500ms内更新显示
- **内存占用**: 监控长时间运行的内存使用

## 技术考虑

### 摄像头EV值获取

鸿蒙Camera Kit不直接提供EV值，需要通过以下方式计算：
- 获取摄像头当前的ISO和曝光时间
- 使用公式计算: `EV = log2((ISO * exposureTime) / (aperture² * 100))`
- 对多次采样结果进行平滑处理（移动平均）

### 性能优化

- 使用防抖机制减少计算频率
- 缓存标准档位数组，避免重复计算
- 使用异步操作避免阻塞UI线程

### 兼容性

- 目标API Level: 12+
- 支持不同屏幕尺寸的自适应布局
- 处理不同设备摄像头能力差异

## 开发规范

- 遵循鸿蒙应用开发规范
- 使用ArkTS严格模式
- 代码注释使用中文
- 变量命名使用驼峰命名法
- 组件文件使用PascalCase命名
