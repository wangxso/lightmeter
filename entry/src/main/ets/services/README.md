# Services 模块

## ExposureCalculator - 曝光计算服务

### 功能概述

ExposureCalculator 提供了完整的曝光三角计算功能，支持：
- 根据 EV 值、ISO 和光圈计算快门速度
- 根据 EV 值、ISO 和快门速度计算光圈
- 将计算结果转换为标准摄影档位
- 识别超出标准范围的参数

### 使用示例

```typescript
import { ExposureCalculator } from './services';

const calculator = new ExposureCalculator();

// 计算快门速度
// 场景: EV=12, ISO=400, 光圈=f/5.6
const shutterSpeed = calculator.calculateShutterSpeed(12, 400, 5.6);
console.log(`快门速度: ${shutterSpeed}s`); // 约 0.008s (1/125s)

// 转换为标准档位
const result = calculator.toStandardShutter(shutterSpeed);
console.log(`标准档位: ${result.displayName}`); // "1/125s"
console.log(`是否超出范围: ${result.isOutOfRange}`); // false

// 计算光圈
// 场景: EV=12, ISO=400, 快门=1/125s
const aperture = calculator.calculateAperture(12, 400, 1/125);
const apertureResult = calculator.toStandardAperture(aperture);
console.log(`光圈: ${apertureResult.displayName}`); // "f/5.6"
```

### 曝光计算公式

基础公式：
```
EV = log2(N² / t) - log2(ISO / 100)
```

其中：
- EV: 曝光值
- N: 光圈值 (f-number)
- t: 快门速度（秒）
- ISO: 感光度

推导公式：
- 快门速度: `t = (N² × 100) / (ISO × 2^EV)`
- 光圈: `N = sqrt(t × ISO × 2^EV / 100)`

### API 文档

#### calculateShutterSpeed(ev, iso, aperture)
根据 EV 值、ISO 和光圈计算快门速度。

**参数:**
- `ev: number` - 曝光值
- `iso: number` - ISO 感光度 (50-6400)
- `aperture: number` - 光圈值 (f-number)

**返回:** `number` - 快门速度（秒）

#### calculateAperture(ev, iso, shutterSpeed)
根据 EV 值、ISO 和快门速度计算光圈。

**参数:**
- `ev: number` - 曝光值
- `iso: number` - ISO 感光度 (50-6400)
- `shutterSpeed: number` - 快门速度（秒）

**返回:** `number` - 光圈值 (f-number)

#### toStandardShutter(speed)
将快门速度转换为最接近的标准档位。

**参数:**
- `speed: number` - 快门速度（秒）

**返回:** `CalculationResult` - 包含标准档位信息的结果对象

#### toStandardAperture(aperture)
将光圈值转换为最接近的标准档位。

**参数:**
- `aperture: number` - 光圈值 (f-number)

**返回:** `CalculationResult` - 包含标准档位信息的结果对象

### CalculationResult 接口

```typescript
interface CalculationResult {
  value: number;           // 原始计算值
  standardValue: number;   // 标准档位值
  displayName: string;     // 显示名称 (如 "1/125s" 或 "f/5.6")
  isOutOfRange: boolean;   // 是否超出标准范围
}
```

### 标准档位范围

**光圈档位:** f/1.4, f/2, f/2.8, f/4, f/5.6, f/8, f/11, f/16, f/22

**快门档位:** 1/8000s 至 30s
- 1/8000, 1/4000, 1/2000, 1/1000, 1/500, 1/250, 1/125, 1/60
- 1/30, 1/15, 1/8, 1/4, 1/2, 1s, 2s, 4s, 8s, 15s, 30s
