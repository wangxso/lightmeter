/**
 * CameraService集成测试
 * 
 * 注意：此测试需要真实设备和摄像头权限
 * 由于涉及硬件和权限，建议在真实设备上手动测试
 */

import { CameraService } from '../../../main/ets/services/CameraService';
import { describe, it, expect, beforeAll, afterAll } from '@ohos/hypium';

export default function cameraServiceTest() {
  describe('CameraService', () => {
    let cameraService: CameraService;

    beforeAll(() => {
      // 注意：在真实测试中需要提供UIAbilityContext
      cameraService = new CameraService();
    });

    afterAll(async () => {
      if (cameraService) {
        await cameraService.release();
      }
    });

    describe('初始化测试', () => {
      it('应该能够创建CameraService实例', () => {
        expect(cameraService).assertInstanceOf(CameraService);
      });

      it('初始状态下getCurrentEV应该返回0', () => {
        const ev = cameraService.getCurrentEV();
        expect(ev).assertEqual(0);
      });

      it('初始状态下isRunning应该返回false', () => {
        const running = cameraService.isRunning();
        expect(running).assertFalse();
      });
    });

    describe('EV值计算测试', () => {
      it('getCurrentEV应该返回数值类型', () => {
        const ev = cameraService.getCurrentEV();
        expect(typeof ev).assertEqual('number');
      });

      it('EV值应该在合理范围内（-5到20）', () => {
        const ev = cameraService.getCurrentEV();
        expect(ev).toBeGreaterThanOrEqual(-5);
        expect(ev).toBeLessThanOrEqual(20);
      });
    });

    describe('状态管理测试', () => {
      it('isRunning应该正确反映运行状态', () => {
        const initialState = cameraService.isRunning();
        expect(typeof initialState).assertEqual('boolean');
      });
    });
  });
}
