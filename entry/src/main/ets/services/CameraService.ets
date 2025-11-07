/**
 * 摄像头服务
 * 负责摄像头的初始化、预览和光线数据采集
 */

import camera from '@ohos.multimedia.camera';
import { BusinessError } from '@ohos.base';
import abilityAccessCtrl, { Permissions } from '@ohos.abilityAccessCtrl';
import common from '@ohos.app.ability.common';

/**
 * 摄像头服务类
 * 封装摄像头操作，提供测光功能
 */
export class CameraService {
  private cameraManager?: camera.CameraManager;
  private cameraDevice?: camera.CameraDevice;
  private cameraInput?: camera.CameraInput;
  private previewOutput?: camera.PreviewOutput;
  private captureSession?: camera.CaptureSession;
  private context?: common.UIAbilityContext;
  
  // EV值采集相关
  private currentEV: number = 0;
  private evHistory: number[] = [];
  private readonly EV_HISTORY_SIZE = 5; // 移动平均窗口大小
  private samplingTimer?: number;
  private readonly SAMPLING_INTERVAL = 200; // 采样间隔（毫秒）

  /**
   * 构造函数
   * @param context - UIAbility上下文，用于权限请求
   */
  constructor(context?: common.UIAbilityContext) {
    this.context = context;
  }

  /**
   * 检查并请求摄像头权限
   * @returns Promise<boolean> - 是否已授权
   */
  async checkAndRequestPermission(): Promise<boolean> {
    if (!this.context) {
      console.error('[CameraService] Context is not set');
      return false;
    }

    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const permission: Permissions = 'ohos.permission.CAMERA';
      
      // 检查权限状态
      const grantStatus = await atManager.checkAccessToken(
        this.context.applicationInfo.accessTokenId,
        permission
      );

      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        console.info('[CameraService] Camera permission already granted');
        return true;
      }

      // 请求权限
      const requestResult = await atManager.requestPermissionsFromUser(
        this.context,
        [permission]
      );

      if (requestResult.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        console.info('[CameraService] Camera permission granted');
        return true;
      } else {
        console.warn('[CameraService] Camera permission denied');
        return false;
      }
    } catch (error) {
      const err = error as BusinessError;
      console.error(`[CameraService] Permission check failed: ${err.code}, ${err.message}`);
      return false;
    }
  }

  /**
   * 初始化摄像头管理器和设备
   */
  async initialize(): Promise<void> {
    try {
      // 检查权限
      const hasPermission = await this.checkAndRequestPermission();
      if (!hasPermission) {
        const error = new Error('摄像头权限未授予，请在设置中开启权限');
        console.error('[CameraService] Permission denied');
        throw error;
      }

      // 获取摄像头管理器
      this.cameraManager = camera.getCameraManager(this.context);
      console.info('[CameraService] Camera manager created');

      // 获取摄像头设备列表
      const cameras = this.cameraManager.getSupportedCameras();
      if (cameras.length === 0) {
        const error = new Error('未找到可用的摄像头设备');
        console.error('[CameraService] No camera device found');
        throw error;
      }

      // 选择后置摄像头
      this.cameraDevice = cameras.find(cam => 
        cam.cameraPosition === camera.CameraPosition.CAMERA_POSITION_BACK
      );

      if (!this.cameraDevice) {
        // 如果没有后置摄像头，使用第一个可用摄像头
        this.cameraDevice = cameras[0];
        console.warn('[CameraService] Back camera not found, using first available camera');
      }

      console.info(`[CameraService] Selected camera: ${this.cameraDevice.cameraId}`);

      // 创建摄像头输入
      this.cameraInput = this.cameraManager.createCameraInput(this.cameraDevice);
      await this.cameraInput.open();
      console.info('[CameraService] Camera input opened');

    } catch (error) {
      const err = error as BusinessError;
      console.error(`[CameraService] Initialize failed: ${err.code}, ${err.message}`);
      
      // 提供更友好的错误信息
      if (err.code === 7400101) {
        throw new Error('摄像头服务异常，请重启应用后重试');
      } else if (err.code === 7400201) {
        throw new Error('摄像头设备被占用，请关闭其他使用摄像头的应用');
      } else {
        throw new Error(`摄像头初始化失败: ${err.message || '未知错误'}`);
      }
    }
  }

  /**
   * 开始摄像头预览
   * @param surfaceId - XComponent提供的surface ID
   */
  async startPreview(surfaceId: string): Promise<void> {
    try {
      if (!this.cameraManager || !this.cameraInput) {
        throw new Error('摄像头未初始化，请重新启动应用');
      }

      // 获取支持的预览配置
      const previewProfiles = this.cameraManager.getSupportedOutputCapability(
        this.cameraDevice!
      ).previewProfiles;

      if (previewProfiles.length === 0) {
        throw new Error('设备不支持摄像头预览功能');
      }

      // 选择合适的预览配置（选择第一个可用配置）
      const previewProfile = previewProfiles[0];
      console.info(`[CameraService] Preview profile: ${previewProfile.size.width}x${previewProfile.size.height}`);

      // 创建预览输出
      this.previewOutput = this.cameraManager.createPreviewOutput(
        previewProfile,
        surfaceId
      );
      console.info('[CameraService] Preview output created');

      // 创建会话
      this.captureSession = this.cameraManager.createCaptureSession();
      console.info('[CameraService] Capture session created');

      // 开始配置会话
      this.captureSession.beginConfig();

      // 添加输入和输出
      this.captureSession.addInput(this.cameraInput);
      this.captureSession.addOutput(this.previewOutput);

      // 提交配置
      await this.captureSession.commitConfig();
      console.info('[CameraService] Session config committed');

      // 开始预览
      await this.captureSession.start();
      console.info('[CameraService] Preview started');

      // 开始采集测光数据
      this.startSampling();

    } catch (error) {
      const err = error as BusinessError;
      console.error(`[CameraService] Start preview failed: ${err.code}, ${err.message}`);
      
      // 提供更友好的错误信息
      if (err.code === 7400103) {
        throw new Error('摄像头会话配置失败，请重试');
      } else if (err.code === 7400201) {
        throw new Error('摄像头设备被占用，请关闭其他应用后重试');
      } else {
        throw new Error(`启动预览失败: ${err.message || '未知错误'}`);
      }
    }
  }

  /**
   * 停止摄像头预览
   */
  stopPreview(): void {
    try {
      // 停止采样
      this.stopSampling();

      // 停止会话
      if (this.captureSession) {
        this.captureSession.stop();
        console.info('[CameraService] Preview stopped');
      }
    } catch (error) {
      const err = error as BusinessError;
      console.error(`[CameraService] Stop preview failed: ${err.code}, ${err.message}`);
    }
  }

  /**
   * 释放摄像头资源
   */
  async release(): Promise<void> {
    try {
      // 停止采样
      this.stopSampling();

      // 释放会话
      if (this.captureSession) {
        await this.captureSession.release();
        this.captureSession = undefined;
        console.info('[CameraService] Capture session released');
      }

      // 释放预览输出
      if (this.previewOutput) {
        await this.previewOutput.release();
        this.previewOutput = undefined;
        console.info('[CameraService] Preview output released');
      }

      // 关闭并释放摄像头输入
      if (this.cameraInput) {
        await this.cameraInput.close();
        this.cameraInput = undefined;
        console.info('[CameraService] Camera input closed');
      }

      // 清空设备引用
      this.cameraDevice = undefined;
      this.cameraManager = undefined;

      console.info('[CameraService] All resources released');
    } catch (error) {
      const err = error as BusinessError;
      console.error(`[CameraService] Release failed: ${err.code}, ${err.message}`);
    }
  }

  /**
   * 开始定时采集测光数据
   */
  private startSampling(): void {
    if (this.samplingTimer) {
      return; // 已经在采集中
    }

    console.info('[CameraService] Start sampling');
    
    // 立即采集一次
    this.sampleEV();

    // 设置定时器，每200ms采集一次
    this.samplingTimer = setInterval(() => {
      this.sampleEV();
    }, this.SAMPLING_INTERVAL);
  }

  /**
   * 停止采集测光数据
   */
  private stopSampling(): void {
    if (this.samplingTimer) {
      clearInterval(this.samplingTimer);
      this.samplingTimer = undefined;
      console.info('[CameraService] Sampling stopped');
    }
  }

  /**
   * 采集一次EV值
   */
  private sampleEV(): void {
    try {
      if (!this.cameraInput) {
        return;
      }

      // 获取当前曝光状态
      const exposureValue = this.cameraInput.getExposureValue();
      
      // 计算EV值
      // 注意：HarmonyOS的exposureValue已经是EV值，不需要额外计算
      // 如果API返回的是ISO和曝光时间，则需要使用公式计算
      const ev = exposureValue;

      // 添加到历史记录
      this.evHistory.push(ev);
      if (this.evHistory.length > this.EV_HISTORY_SIZE) {
        this.evHistory.shift(); // 移除最旧的数据
      }

      // 计算移动平均
      this.currentEV = this.calculateMovingAverage();

      console.debug(`[CameraService] EV sampled: ${ev.toFixed(2)}, smoothed: ${this.currentEV.toFixed(2)}`);
    } catch (error) {
      const err = error as BusinessError;
      console.error(`[CameraService] Sample EV failed: ${err.code}, ${err.message}`);
    }
  }

  /**
   * 计算移动平均值
   * @returns 平滑后的EV值
   */
  private calculateMovingAverage(): number {
    if (this.evHistory.length === 0) {
      return 0;
    }

    const sum = this.evHistory.reduce((acc, val) => acc + val, 0);
    return sum / this.evHistory.length;
  }

  /**
   * 获取当前EV值
   * @returns 当前测得的EV值（经过移动平均平滑处理）
   */
  getCurrentEV(): number {
    return this.currentEV;
  }

  /**
   * 检查摄像头是否正在运行
   * @returns 是否正在运行
   */
  isRunning(): boolean {
    return this.samplingTimer !== undefined;
  }
}
