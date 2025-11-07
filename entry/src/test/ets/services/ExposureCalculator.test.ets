/**
 * ExposureCalculator单元测试
 * 测试曝光计算的准确性和档位转换的正确性
 */

import { ExposureCalculator } from '../../../main/ets/services/ExposureCalculator';
import { describe, it, expect } from '@ohos/hypium';

export default function exposureCalculatorTest() {
  describe('ExposureCalculator', () => {
    const calculator = new ExposureCalculator();

    describe('calculateShutterSpeed', () => {
      it('应该正确计算快门速度 - 标准场景', () => {
        // EV=12, ISO=400, f/5.6 应该得到约1/125s
        const result = calculator.calculateShutterSpeed(12, 400, 5.6);
        // 允许小的浮点误差
        expect(Math.abs(result - 1/125) < 0.001).assertTrue();
      });

      it('应该正确计算快门速度 - 高ISO场景', () => {
        // EV=10, ISO=1600, f/2.8
        const result = calculator.calculateShutterSpeed(10, 1600, 2.8);
        expect(result).toBeGreaterThan(0);
        expect(result).toBeLessThan(1);
      });

      it('应该正确计算快门速度 - 低光场景', () => {
        // EV=5, ISO=400, f/4
        const result = calculator.calculateShutterSpeed(5, 400, 4);
        expect(result).toBeGreaterThan(0.1);
      });
    });

    describe('calculateAperture', () => {
      it('应该正确计算光圈 - 标准场景', () => {
        // EV=12, ISO=400, 1/125s 应该得到约f/5.6
        const result = calculator.calculateAperture(12, 400, 1/125);
        expect(Math.abs(result - 5.6) < 0.5).assertTrue();
      });

      it('应该正确计算光圈 - 快快门场景', () => {
        // EV=14, ISO=400, 1/1000s
        const result = calculator.calculateAperture(14, 400, 1/1000);
        expect(result).toBeGreaterThan(1);
        expect(result).toBeLessThan(22);
      });

      it('应该正确计算光圈 - 慢快门场景', () => {
        // EV=8, ISO=100, 1/30s
        const result = calculator.calculateAperture(8, 100, 1/30);
        expect(result).toBeGreaterThan(1);
      });
    });

    describe('toStandardShutter', () => {
      it('应该将快门速度转换为最接近的标准档位', () => {
        const result = calculator.toStandardShutter(1/120);
        expect(result.standardValue).assertEqual(1/125);
        expect(result.displayName).assertEqual('1/125s');
        expect(result.isOutOfRange).assertFalse();
      });

      it('应该正确识别超出范围的快门速度 - 太快', () => {
        const result = calculator.toStandardShutter(1/10000);
        expect(result.isOutOfRange).assertTrue();
        expect(result.standardValue).assertEqual(1/8000);
      });

      it('应该正确识别超出范围的快门速度 - 太慢', () => {
        const result = calculator.toStandardShutter(60);
        expect(result.isOutOfRange).assertTrue();
        expect(result.standardValue).assertEqual(30);
      });

      it('应该正确处理标准档位值', () => {
        const result = calculator.toStandardShutter(1/250);
        expect(result.standardValue).assertEqual(1/250);
        expect(result.displayName).assertEqual('1/250s');
        expect(result.isOutOfRange).assertFalse();
      });
    });

    describe('toStandardAperture', () => {
      it('应该将光圈转换为最接近的标准档位', () => {
        const result = calculator.toStandardAperture(5.5);
        expect(result.standardValue).assertEqual(5.6);
        expect(result.displayName).assertEqual('f/5.6');
        expect(result.isOutOfRange).assertFalse();
      });

      it('应该正确识别超出范围的光圈 - 太大', () => {
        const result = calculator.toStandardAperture(1.2);
        expect(result.isOutOfRange).assertTrue();
        expect(result.standardValue).assertEqual(1.4);
      });

      it('应该正确识别超出范围的光圈 - 太小', () => {
        const result = calculator.toStandardAperture(32);
        expect(result.isOutOfRange).assertTrue();
        expect(result.standardValue).assertEqual(22);
      });

      it('应该正确处理标准档位值', () => {
        const result = calculator.toStandardAperture(8.0);
        expect(result.standardValue).assertEqual(8.0);
        expect(result.displayName).assertEqual('f/8');
        expect(result.isOutOfRange).assertFalse();
      });
    });

    describe('曝光等价性测试', () => {
      it('相同EV值下不同参数组合应该等价', () => {
        const ev = 12;
        const iso = 400;
        
        // 组合1: f/5.6, 计算快门
        const shutter1 = calculator.calculateShutterSpeed(ev, iso, 5.6);
        
        // 组合2: 使用计算出的快门，反算光圈应该得到f/5.6
        const aperture = calculator.calculateAperture(ev, iso, shutter1);
        expect(Math.abs(aperture - 5.6) < 0.1).assertTrue();
      });

      it('ISO加倍应该使快门速度减半', () => {
        const ev = 12;
        const aperture = 5.6;
        
        const shutter400 = calculator.calculateShutterSpeed(ev, 400, aperture);
        const shutter800 = calculator.calculateShutterSpeed(ev, 800, aperture);
        
        // ISO加倍，快门应该约为一半
        expect(Math.abs(shutter800 / shutter400 - 0.5) < 0.01).assertTrue();
      });
    });
  });
}
