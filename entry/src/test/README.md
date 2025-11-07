# 测试文档

本目录包含测光表应用的所有测试代码和测试指南。

## 目录结构

```
test/
├── ets/
│   ├── services/              # 服务层单元测试
│   │   ├── ExposureCalculator.test.ets
│   │   ├── SettingsManager.test.ets
│   │   ├── ExposureCalculatorManualTest.ets
│   │   └── CameraServiceManualTest.ets
│   ├── e2e/                   # 端到端测试
│   │   └── EndToEndTest.ets
│   ├── performance/           # 性能测试
│   │   └── PerformanceTest.ets
│   └── manual/                # 手动测试指南
│       └── ManualTestGuide.md
├── List.test.ets              # 测试套件入口
└── README.md                  # 本文件
```

## 测试类型

### 1. 单元测试

**位置**：`ets/services/`

**说明**：测试独立的服务类和工具函数

**包含**：
- `ExposureCalculator.test.ets`：曝光计算逻辑测试
- `SettingsManager.test.ets`：设置管理测试

**运行方式**：
```bash
# 在DevEco Studio中右键点击测试文件，选择"Run"
# 或使用命令行
hvigorw test
```

**特点**：
- 不需要真实设备
- 可以在模拟器或真机上运行
- 快速执行
- 验证核心计算逻辑

### 2. 端到端测试

**位置**：`ets/e2e/`

**说明**：测试完整的用户流程和业务逻辑

**包含**：
- `EndToEndTest.ets`：完整用户流程测试

**运行方式**：
```bash
# 在DevEco Studio中运行
hvigorw test
```

**测试内容**：
- 启动流程
- 参数更新流程
- 计算流程
- 模式切换
- 数据持久化
- 边界条件处理

**特点**：
- 测试业务逻辑完整性
- 验证组件间交互
- 部分测试需要真实context

### 3. 性能测试

**位置**：`ets/performance/`

**说明**：验证应用性能指标

**包含**：
- `PerformanceTest.ets`：性能基准测试

**运行方式**：
```bash
hvigorw test
```

**测试指标**：
- 计算性能（单次计算时间）
- 档位转换性能
- ViewModel响应时间
- 数据持久化性能
- 内存使用稳定性

**性能基准**：
| 指标 | 目标值 |
|-----|-------|
| 单次曝光计算 | <10ms |
| 档位转换 | <5ms |
| ViewModel计算 | <50ms |
| 参数更新响应 | <100ms |
| 模式切换 | <50ms |

### 4. 手动测试

**位置**：`ets/manual/ManualTestGuide.md`

**说明**：需要在真实设备上手动执行的测试

**必须手动测试的功能**：
- 摄像头功能
- 测光频率验证
- 不同光照条件下的准确性
- 长时间运行稳定性
- 权限处理
- 错误处理

**详细指南**：请参阅 [ManualTestGuide.md](./ets/manual/ManualTestGuide.md)

## 快速开始

### 运行所有自动化测试

1. 打开DevEco Studio
2. 连接真实设备或启动模拟器
3. 右键点击 `List.test.ets`
4. 选择 "Run 'List.test.ets'"

### 运行单个测试文件

1. 打开要测试的文件
2. 右键点击文件
3. 选择 "Run"

### 查看测试结果

测试结果会显示在DevEco Studio的"Run"窗口中：
- ✓ 绿色：测试通过
- ✗ 红色：测试失败
- 显示执行时间和详细日志

## 测试覆盖率

### 当前测试覆盖

| 模块 | 单元测试 | 集成测试 | E2E测试 | 手动测试 |
|-----|---------|---------|---------|---------|
| ExposureCalculator | ✓ | - | ✓ | - |
| SettingsManager | ✓ | - | ✓ | - |
| CameraService | - | - | - | ✓ |
| LightMeterViewModel | - | - | ✓ | ✓ |
| UI Components | - | - | - | ✓ |

### 需求覆盖

| 需求 | 测试方式 | 测试文件 |
|-----|---------|---------|
| 1.1 摄像头权限 | 手动测试 | ManualTestGuide.md |
| 1.2 摄像头预览 | 手动测试 | ManualTestGuide.md |
| 1.3 测光频率≥5次/秒 | 手动测试 + 性能测试 | ManualTestGuide.md, PerformanceTest.ets |
| 1.4 EV值计算 | 手动测试 | ManualTestGuide.md |
| 1.5 实时显示EV | 手动测试 | ManualTestGuide.md |
| 2.1-2.5 快门计算 | 单元测试 + E2E | ExposureCalculator.test.ets, EndToEndTest.ets |
| 3.1-3.4 光圈计算 | 单元测试 + E2E | ExposureCalculator.test.ets, EndToEndTest.ets |
| 4.1-4.5 用户界面 | 手动测试 | ManualTestGuide.md |
| 4.4 响应时间≤500ms | 性能测试 + 手动测试 | PerformanceTest.ets, ManualTestGuide.md |
| 5.1-5.4 数据持久化 | 单元测试 + E2E + 手动 | SettingsManager.test.ets, EndToEndTest.ets, ManualTestGuide.md |

## 测试最佳实践

### 1. 测试前准备

- 确保设备已连接并授权
- 清理应用数据（测试数据持久化时）
- 检查设备存储空间
- 准备不同光照环境（手动测试）

### 2. 测试执行顺序

**推荐顺序**：
1. 单元测试（快速验证核心逻辑）
2. 性能测试（验证性能基准）
3. 端到端测试（验证业务流程）
4. 手动测试（验证真实设备功能）

### 3. 测试失败处理

**如果测试失败**：
1. 查看详细错误信息
2. 检查日志输出
3. 验证测试环境
4. 重现问题
5. 修复代码
6. 重新运行测试

### 4. 添加新测试

**添加单元测试**：
```typescript
import { describe, it, expect } from '@ohos/hypium';

export default function myTest() {
  describe('我的测试套件', () => {
    it('应该做某事', () => {
      // 测试代码
      expect(result).assertEqual(expected);
    });
  });
}
```

**添加到测试套件**：
在 `List.test.ets` 中导入并调用新测试：
```typescript
import myTest from './ets/path/to/myTest';

export default function testsuite() {
  myTest();
}
```

## 性能监控

### 使用DevEco Studio Profiler

1. **CPU Profiler**：
   - 监控计算密集型操作
   - 识别性能瓶颈

2. **Memory Profiler**：
   - 监控内存使用
   - 检测内存泄漏

3. **Network Profiler**：
   - 本应用不涉及网络操作

### 性能测试建议

- 在真实设备上测试
- 测试不同设备型号
- 长时间运行测试（≥30分钟）
- 监控内存和CPU使用
- 记录性能数据

## 持续集成

### CI/CD集成

自动化测试可以集成到CI/CD流程中：

```yaml
# 示例：GitLab CI配置
test:
  stage: test
  script:
    - hvigorw clean
    - hvigorw test
  artifacts:
    reports:
      junit: test-results/*.xml
```

### 测试报告

测试完成后会生成报告：
- 位置：`build/test-results/`
- 格式：JUnit XML
- 包含：测试结果、执行时间、错误信息

## 常见问题

### Q1：测试无法运行
**A**：检查以下项目：
- DevEco Studio版本是否正确
- 设备是否正确连接
- 测试框架是否正确配置
- 依赖是否正确安装

### Q2：摄像头相关测试失败
**A**：摄像头测试必须在真实设备上运行，模拟器不支持。

### Q3：性能测试结果不稳定
**A**：
- 关闭其他应用
- 确保设备不在充电
- 多次运行取平均值
- 在相同条件下对比

### Q4：如何调试失败的测试
**A**：
1. 在测试代码中添加断点
2. 使用Debug模式运行测试
3. 查看变量值和调用栈
4. 检查日志输出

## 测试维护

### 定期维护任务

- [ ] 每周运行完整测试套件
- [ ] 每月更新测试用例
- [ ] 每季度审查测试覆盖率
- [ ] 新功能必须添加测试
- [ ] Bug修复必须添加回归测试

### 测试代码质量

- 保持测试代码简洁
- 使用描述性的测试名称
- 避免测试间的依赖
- 及时清理测试资源
- 添加必要的注释

## 参考资料

- [HarmonyOS测试框架文档](https://developer.harmonyos.com/cn/docs/documentation/doc-guides/ohos-test-framework-0000001263160453)
- [ArkTS单元测试指南](https://developer.harmonyos.com/cn/docs/documentation/doc-guides/arkts-unit-test-0000001478341185)
- [DevEco Studio测试工具](https://developer.harmonyos.com/cn/docs/documentation/doc-guides/ide-test-0000001053822397)

## 联系方式

如有测试相关问题，请联系：
- 开发团队
- 测试团队
- 或提交Issue

---

**最后更新**：2024年
**维护者**：开发团队
