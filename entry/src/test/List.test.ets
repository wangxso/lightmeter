/**
 * 测试套件入口
 * 导出所有测试模块
 */

import exposureCalculatorTest from './ets/services/ExposureCalculator.test';
import settingsManagerTest from './ets/services/SettingsManager.test';
import endToEndTest from './ets/e2e/EndToEndTest';
import performanceTest from './ets/performance/PerformanceTest';

export default function testsuite() {
  // 单元测试
  exposureCalculatorTest();
  settingsManagerTest();
  
  // 端到端测试
  endToEndTest();
  
  // 性能测试
  performanceTest();
}
