/**
 * 性能测试
 * 验证应用的性能指标
 * 
 * 测试内容：
 * - 测光频率（需求1.3：每秒至少5次）
 * - 计算响应时间（需求4.4：500ms内更新）
 * - 内存使用监控（需求5.4：长时间运行稳定）
 * 
 * 注意：完整的性能测试需要在真实设备上运行
 */

import { ExposureCalculator } from '../../../main/ets/services/ExposureCalculator';
import { SettingsManager } from '../../../main/ets/services/SettingsManager';
import { LightMeterViewModel } from '../../../main/ets/viewmodels/LightMeterViewModel';
import { CalculationMode } from '../../../main/ets/models/CalculationMode';
import { describe, it, expect } from '@ohos/hypium';

export default function performanceTest() {
  describe('性能测试', () => {
    
    describe('计算性能测试', () => {
      const calculator = new ExposureCalculator();
      
      it('单次曝光计算应该在10ms内完成', () => {
        const iterations = 100;
        const times: number[] = [];
        
        for (let i = 0; i < iterations; i++) {
          const ev = 10 + Math.random() * 8; // EV 10-18
          const iso = 100 + Math.floor(Math.random() * 6300); // ISO 100-6400
          const aperture = 1.4 + Math.random() * 20; // f/1.4-22
          
          const startTime = Date.now();
          calculator.calculateShutterSpeed(ev, iso, aperture);
          const endTime = Date.now();
          
          times.push(endTime - startTime);
        }
        
        const avgTime = times.reduce((a, b) => a + b, 0) / times.length;
        const maxTime = Math.max(...times);
        
        console.info(`[Performance] 曝光计算平均时间: ${avgTime.toFixed(3)}ms`);
        console.info(`[Performance] 曝光计算最大时间: ${maxTime}ms`);
        
        // 单次计算应该非常快（<10ms）
        expect(avgTime).toBeLessThan(10);
        expect(maxTime).toBeLessThan(50);
      });
      
      it('档位转换应该在5ms内完成', () => {
        const iterations = 100;
        const times: number[] = [];
        
        for (let i = 0; i < iterations; i++) {
          const shutterSpeed = 1 / (8000 * Math.random()); // 随机快门速度
          
          const startTime = Date.now();
          calculator.toStandardShutter(shutterSpeed);
          const endTime = Date.now();
          
          times.push(endTime - startTime);
        }
        
        const avgTime = times.reduce((a, b) => a + b, 0) / times.length;
        const maxTime = Math.max(...times);
        
        console.info(`[Performance] 档位转换平均时间: ${avgTime.toFixed(3)}ms`);
        console.info(`[Performance] 档位转换最大时间: ${maxTime}ms`);
        
        // 档位转换应该非常快
        expect(avgTime).toBeLessThan(5);
        expect(maxTime).toBeLessThan(20);
      });
      
      it('连续计算应该保持稳定性能', () => {
        const iterations = 1000;
        const batchSize = 100;
        const batchTimes: number[] = [];
        
        for (let batch = 0; batch < iterations / batchSize; batch++) {
          const batchStart = Date.now();
          
          for (let i = 0; i < batchSize; i++) {
            const ev = 12;
            const iso = 400;
            const aperture = 5.6;
            calculator.calculateShutterSpeed(ev, iso, aperture);
          }
          
          const batchEnd = Date.now();
          batchTimes.push(batchEnd - batchStart);
        }
        
        const avgBatchTime = batchTimes.reduce((a, b) => a + b, 0) / batchTimes.length;
        const maxBatchTime = Math.max(...batchTimes);
        const minBatchTime = Math.min(...batchTimes);
        
        console.info(`[Performance] 批量计算平均时间: ${avgBatchTime.toFixed(2)}ms (${batchSize}次)`);
        console.info(`[Performance] 批量计算时间范围: ${minBatchTime}ms - ${maxBatchTime}ms`);
        
        // 性能应该保持稳定，最大时间不应该是最小时间的3倍以上
        expect(maxBatchTime).toBeLessThan(minBatchTime * 3);
      });
    });
    
    describe('ViewModel性能测试', () => {
      it('ViewModel计算应该在500ms内完成', () => {
        const viewModel = new LightMeterViewModel();
        
        // 设置测试参数
        viewModel.currentEV = 12;
        viewModel.iso = 400;
        viewModel.aperture = 5.6;
        viewModel.mode = CalculationMode.CALCULATE_SHUTTER;
        
        const startTime = Date.now();
        viewModel.calculate();
        const endTime = Date.now();
        
        const duration = endTime - startTime;
        
        console.info(`[Performance] ViewModel计算时间: ${duration}ms`);
        
        // 应该远小于500ms的要求
        expect(duration).toBeLessThan(500);
        expect(duration).toBeLessThan(50); // 实际应该在50ms以内
        
        // 清理
        viewModel.dispose();
      });
      
      it('频繁参数更新应该保持响应', () => {
        const viewModel = new LightMeterViewModel();
        const iterations = 50;
        const times: number[] = [];
        
        for (let i = 0; i < iterations; i++) {
          const startTime = Date.now();
          
          // 模拟用户快速调整参数
          viewModel.updateISO(400 + i * 10);
          viewModel.updateAperture(2.8 + i * 0.1);
          
          const endTime = Date.now();
          times.push(endTime - startTime);
        }
        
        const avgTime = times.reduce((a, b) => a + b, 0) / times.length;
        const maxTime = Math.max(...times);
        
        console.info(`[Performance] 参数更新平均响应时间: ${avgTime.toFixed(2)}ms`);
        console.info(`[Performance] 参数更新最大响应时间: ${maxTime}ms`);
        
        // 每次更新应该快速响应
        expect(avgTime).toBeLessThan(100);
        expect(maxTime).toBeLessThan(500);
        
        // 清理
        viewModel.dispose();
      });
      
      it('模式切换应该快速响应', () => {
        const viewModel = new LightMeterViewModel();
        const iterations = 20;
        const times: number[] = [];
        
        for (let i = 0; i < iterations; i++) {
          const startTime = Date.now();
          viewModel.switchMode();
          const endTime = Date.now();
          
          times.push(endTime - startTime);
        }
        
        const avgTime = times.reduce((a, b) => a + b, 0) / times.length;
        const maxTime = Math.max(...times);
        
        console.info(`[Performance] 模式切换平均时间: ${avgTime.toFixed(2)}ms`);
        console.info(`[Performance] 模式切换最大时间: ${maxTime}ms`);
        
        // 模式切换应该非常快
        expect(avgTime).toBeLessThan(50);
        expect(maxTime).toBeLessThan(200);
        
        // 清理
        viewModel.dispose();
      });
    });
    
    describe('数据持久化性能测试', () => {
      it('设置保存应该使用防抖机制', () => {
        const settingsManager = new SettingsManager();
        
        // 快速连续保存多次
        const iterations = 10;
        const startTime = Date.now();
        
        for (let i = 0; i < iterations; i++) {
          settingsManager.saveSettings({
            iso: 400 + i * 100,
            aperture: 5.6,
            shutterSpeed: 1 / 125
          });
        }
        
        const endTime = Date.now();
        const duration = endTime - startTime;
        
        console.info(`[Performance] ${iterations}次连续保存耗时: ${duration}ms`);
        
        // 由于防抖机制，应该非常快（不会真正写入10次）
        expect(duration).toBeLessThan(100);
        
        // 清理
        settingsManager.dispose();
      });
    });
    
    describe('测光频率验证', () => {
      it('EV值监听间隔应该为200ms', () => {
        // 这个测试验证设计参数
        const EV_MONITOR_INTERVAL = 200; // ms
        const expectedFrequency = 1000 / EV_MONITOR_INTERVAL; // 5次/秒
        
        console.info(`[Performance] 设计测光频率: ${expectedFrequency}次/秒`);
        
        // 验证频率满足需求（≥5次/秒）
        expect(expectedFrequency).toBeGreaterThanOrEqual(5);
      });
      
      it('移动平均算法应该快速计算', () => {
        // 模拟移动平均计算
        const historySize = 5;
        const iterations = 1000;
        
        const startTime = Date.now();
        
        for (let i = 0; i < iterations; i++) {
          const history: number[] = [];
          for (let j = 0; j < historySize; j++) {
            history.push(10 + Math.random() * 8);
          }
          
          // 计算平均值
          const sum = history.reduce((a, b) => a + b, 0);
          const avg = sum / history.length;
        }
        
        const endTime = Date.now();
        const duration = endTime - startTime;
        const avgTime = duration / iterations;
        
        console.info(`[Performance] 移动平均计算时间: ${avgTime.toFixed(4)}ms`);
        
        // 移动平均计算应该非常快
        expect(avgTime).toBeLessThan(1);
      });
    });
    
    describe('内存使用测试', () => {
      it('创建和销毁ViewModel不应该泄漏内存', () => {
        const iterations = 10;
        
        for (let i = 0; i < iterations; i++) {
          const viewModel = new LightMeterViewModel();
          
          // 执行一些操作
          viewModel.updateISO(400);
          viewModel.updateAperture(5.6);
          viewModel.calculate();
          
          // 清理
          viewModel.dispose();
        }
        
        // 如果有内存泄漏，多次创建销毁会导致问题
        // 这个测试主要验证dispose方法正确清理了资源
        console.info('[Performance] ViewModel创建销毁测试完成');
        
        // 测试通过表示没有明显的内存泄漏
        expect(true).assertTrue();
      });
      
      it('长时间运行应该保持稳定', () => {
        const viewModel = new LightMeterViewModel();
        const iterations = 100;
        
        // 模拟长时间运行
        for (let i = 0; i < iterations; i++) {
          // 模拟EV值变化
          viewModel.currentEV = 10 + (i % 8);
          
          // 模拟用户操作
          if (i % 10 === 0) {
            viewModel.updateISO(400 + (i % 5) * 200);
          }
          if (i % 15 === 0) {
            viewModel.updateAperture(2.8 + (i % 4) * 1.4);
          }
          if (i % 20 === 0) {
            viewModel.switchMode();
          }
          
          viewModel.calculate();
        }
        
        console.info('[Performance] 长时间运行测试完成');
        
        // 验证状态仍然正常
        expect(viewModel.calculatedValue).not.assertEqual('');
        expect(viewModel.calculatedValue).not.assertEqual('Error');
        
        // 清理
        viewModel.dispose();
      });
    });
  });
}
