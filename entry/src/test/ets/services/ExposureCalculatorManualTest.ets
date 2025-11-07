/**
 * ExposureCalculator手动验证脚本
 * 用于验证曝光计算的准确性
 */

import { ExposureCalculator } from '../../../main/ets/services/ExposureCalculator';

/**
 * 运行手动测试
 */
export function runManualTests() {
  const calculator = new ExposureCalculator();
  
  console.log('=== ExposureCalculator 手动测试 ===\n');
  
  // 测试1: 标准场景 - EV12, ISO400, f/5.6
  console.log('测试1: 标准场景');
  console.log('输入: EV=12, ISO=400, 光圈=f/5.6');
  const shutter1 = calculator.calculateShutterSpeed(12, 400, 5.6);
  console.log(`计算快门速度: ${shutter1.toFixed(6)}s (约${(1/shutter1).toFixed(0)}分之一秒)`);
  const result1 = calculator.toStandardShutter(shutter1);
  console.log(`标准档位: ${result1.displayName}, 超出范围: ${result1.isOutOfRange}\n`);
  
  // 测试2: 反向计算 - 使用相同参数计算光圈
  console.log('测试2: 反向计算验证');
  console.log('输入: EV=12, ISO=400, 快门=1/125s');
  const aperture2 = calculator.calculateAperture(12, 400, 1/125);
  console.log(`计算光圈: f/${aperture2.toFixed(2)}`);
  const result2 = calculator.toStandardAperture(aperture2);
  console.log(`标准档位: ${result2.displayName}, 超出范围: ${result2.isOutOfRange}\n`);
  
  // 测试3: 低光场景
  console.log('测试3: 低光场景');
  console.log('输入: EV=5, ISO=400, 光圈=f/2.8');
  const shutter3 = calculator.calculateShutterSpeed(5, 400, 2.8);
  console.log(`计算快门速度: ${shutter3.toFixed(4)}s`);
  const result3 = calculator.toStandardShutter(shutter3);
  console.log(`标准档位: ${result3.displayName}, 超出范围: ${result3.isOutOfRange}\n`);
  
  // 测试4: 高光场景
  console.log('测试4: 高光场景');
  console.log('输入: EV=16, ISO=100, 光圈=f/16');
  const shutter4 = calculator.calculateShutterSpeed(16, 100, 16);
  console.log(`计算快门速度: ${shutter4.toFixed(6)}s (约${(1/shutter4).toFixed(0)}分之一秒)`);
  const result4 = calculator.toStandardShutter(shutter4);
  console.log(`标准档位: ${result4.displayName}, 超出范围: ${result4.isOutOfRange}\n`);
  
  // 测试5: 超出范围 - 快门太快
  console.log('测试5: 超出范围测试 - 快门太快');
  const result5 = calculator.toStandardShutter(1/10000);
  console.log(`输入: 1/10000s`);
  console.log(`标准档位: ${result5.displayName}, 超出范围: ${result5.isOutOfRange}\n`);
  
  // 测试6: 超出范围 - 光圈太大
  console.log('测试6: 超出范围测试 - 光圈太大');
  const result6 = calculator.toStandardAperture(1.0);
  console.log(`输入: f/1.0`);
  console.log(`标准档位: ${result6.displayName}, 超出范围: ${result6.isOutOfRange}\n`);
  
  // 测试7: ISO倍增关系
  console.log('测试7: ISO倍增关系验证');
  console.log('输入: EV=12, 光圈=f/5.6');
  const shutterISO400 = calculator.calculateShutterSpeed(12, 400, 5.6);
  const shutterISO800 = calculator.calculateShutterSpeed(12, 800, 5.6);
  console.log(`ISO 400: ${(1/shutterISO400).toFixed(0)}分之一秒`);
  console.log(`ISO 800: ${(1/shutterISO800).toFixed(0)}分之一秒`);
  console.log(`比例: ${(shutterISO800/shutterISO400).toFixed(2)} (应该约为0.5)\n`);
  
  console.log('=== 测试完成 ===');
}
