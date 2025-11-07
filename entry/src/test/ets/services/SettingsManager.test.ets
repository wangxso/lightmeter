/**
 * SettingsManager单元测试
 * 测试设置管理的数据保存、加载和默认值处理
 */

import { SettingsManager } from '../../../main/ets/services/SettingsManager';
import { ExposureSettings } from '../../../main/ets/models/ExposureSettings';
import { CalculationMode } from '../../../main/ets/models/CalculationMode';
import { describe, it, expect, beforeEach } from '@ohos/hypium';

export default function settingsManagerTest() {
  describe('SettingsManager', () => {
    let settingsManager: SettingsManager;

    beforeEach(() => {
      settingsManager = new SettingsManager();
    });

    describe('loadSettings - 默认值处理', () => {
      it('应该在未初始化时返回默认设置', async () => {
        const settings = await settingsManager.loadSettings();
        
        expect(settings.iso).assertEqual(400);
        expect(settings.aperture).assertEqual(5.6);
        expect(settings.shutterSpeed).assertEqual(1 / 125);
      });
    });

    describe('loadMode - 默认值处理', () => {
      it('应该在未初始化时返回默认计算模式', async () => {
        const mode = await settingsManager.loadMode();
        
        expect(mode).assertEqual(CalculationMode.CALCULATE_SHUTTER);
      });
    });

    describe('防抖机制', () => {
      it('saveSettings应该是同步方法（使用防抖）', () => {
        const settings: ExposureSettings = {
          iso: 800,
          aperture: 2.8,
          shutterSpeed: 1 / 500
        };
        
        // 调用saveSettings不应该抛出错误，即使未初始化
        expect(() => {
          settingsManager.saveSettings(settings);
        }).not.toThrow();
      });

      it('saveMode应该是同步方法（使用防抖）', () => {
        // 调用saveMode不应该抛出错误，即使未初始化
        expect(() => {
          settingsManager.saveMode(CalculationMode.CALCULATE_APERTURE);
        }).not.toThrow();
      });
    });

    describe('dispose', () => {
      it('应该正确清理资源', () => {
        expect(() => {
          settingsManager.dispose();
        }).not.toThrow();
      });

      it('应该在dispose后仍能调用方法而不崩溃', () => {
        settingsManager.dispose();
        
        expect(() => {
          settingsManager.saveSettings({
            iso: 400,
            aperture: 5.6,
            shutterSpeed: 1 / 125
          });
        }).not.toThrow();
      });
    });

    describe('数据验证', () => {
      it('应该接受有效的ISO范围', () => {
        const settings: ExposureSettings = {
          iso: 100,
          aperture: 5.6,
          shutterSpeed: 1 / 125
        };
        
        expect(() => {
          settingsManager.saveSettings(settings);
        }).not.toThrow();
      });

      it('应该接受有效的光圈范围', () => {
        const settings: ExposureSettings = {
          iso: 400,
          aperture: 16,
          shutterSpeed: 1 / 125
        };
        
        expect(() => {
          settingsManager.saveSettings(settings);
        }).not.toThrow();
      });

      it('应该接受有效的快门速度', () => {
        const settings: ExposureSettings = {
          iso: 400,
          aperture: 5.6,
          shutterSpeed: 1 / 1000
        };
        
        expect(() => {
          settingsManager.saveSettings(settings);
        }).not.toThrow();
      });
    });
  });
}
