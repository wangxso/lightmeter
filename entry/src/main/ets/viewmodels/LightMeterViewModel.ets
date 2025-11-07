/**
 * 测光表ViewModel
 * 协调各个服务，管理应用状态
 */

import { CameraService } from '../services/CameraService';
import { ExposureCalculator, CalculationResult } from '../services/ExposureCalculator';
import { SettingsManager } from '../services/SettingsManager';
import { CalculationMode } from '../models/CalculationMode';
import { ExposureSettings } from '../models/ExposureSettings';
import common from '@ohos.app.ability.common';

/**
 * 测光表ViewModel类
 * 使用MVVM模式管理应用状态和业务逻辑
 */
export class LightMeterViewModel {
  // 服务实例
  private cameraService: CameraService;
  private exposureCalculator: ExposureCalculator;
  private settingsManager: SettingsManager;
  private context?: common.UIAbilityContext;
  
  // 状态变量（需要在组件中使用@State装饰器绑定）
  currentEV: number = 0;
  iso: number = 400;
  aperture: number = 5.6;
  shutterSpeed: number = 1 / 125;
  mode: CalculationMode = CalculationMode.CALCULATE_SHUTTER;
  calculatedValue: string = '';
  isWarning: boolean = false;
  
  // EV值监听定时器
  private evMonitorTimer?: number;
  private readonly EV_MONITOR_INTERVAL = 200; // 200ms监听一次
  
  /**
   * 构造函数
   * @param context - UIAbility上下文
   */
  constructor(context?: common.UIAbilityContext) {
    this.context = context;
    this.cameraService = new CameraService(context);
    this.exposureCalculator = new ExposureCalculator();
    this.settingsManager = new SettingsManager();
  }
  
  /**
   * 初始化ViewModel
   * 初始化各个服务并加载保存的设置
   */
  async initialize(): Promise<void> {
    try {
      // 初始化设置管理器（不抛出错误，使用默认值）
      if (this.context) {
        await this.settingsManager.initialize(this.context);
      }
      
      // 加载保存的设置（失败时使用默认值）
      try {
        const savedSettings = await this.settingsManager.loadSettings();
        this.iso = savedSettings.iso;
        this.aperture = savedSettings.aperture;
        this.shutterSpeed = savedSettings.shutterSpeed;
        
        // 加载保存的计算模式
        this.mode = await this.settingsManager.loadMode();
        
        console.info('[LightMeterViewModel] 已加载保存的设置:', {
          iso: this.iso,
          aperture: this.aperture,
          shutterSpeed: this.shutterSpeed,
          mode: this.mode
        });
      } catch (error) {
        console.warn('[LightMeterViewModel] 加载设置失败，使用默认值', error);
        // 继续使用默认值，不影响应用启动
      }
      
      // 初始化摄像头服务（这个必须成功）
      await this.cameraService.initialize();
      
      // 开始监听EV值变化
      this.startEVMonitoring();
      
      console.info('[LightMeterViewModel] 初始化完成');
      
    } catch (error) {
      console.error('[LightMeterViewModel] 初始化失败:', error);
      throw error;
    }
  }
  
  /**
   * 更新ISO值
   * @param value - 新的ISO值
   */
  updateISO(value: number): void {
    this.iso = value;
    console.info(`[LightMeterViewModel] ISO updated to ${value}`);
    
    // 触发计算
    this.calculate();
    
    // 保存设置
    this.saveCurrentSettings();
  }
  
  /**
   * 更新光圈值
   * @param value - 新的光圈值
   */
  updateAperture(value: number): void {
    this.aperture = value;
    console.info(`[LightMeterViewModel] Aperture updated to f/${value}`);
    
    // 触发计算
    this.calculate();
    
    // 保存设置
    this.saveCurrentSettings();
  }
  
  /**
   * 更新快门速度
   * @param value - 新的快门速度（秒）
   */
  updateShutterSpeed(value: number): void {
    this.shutterSpeed = value;
    console.info(`[LightMeterViewModel] Shutter speed updated to ${value}s`);
    
    // 触发计算
    this.calculate();
    
    // 保存设置
    this.saveCurrentSettings();
  }
  
  /**
   * 保存当前设置
   * 使用防抖机制，避免频繁写入
   */
  private saveCurrentSettings(): void {
    const settings: ExposureSettings = {
      iso: this.iso,
      aperture: this.aperture,
      shutterSpeed: this.shutterSpeed
    };
    
    this.settingsManager.saveSettings(settings);
  }
  
  /**
   * 执行曝光计算
   * 根据当前模式计算快门速度或光圈值
   */
  calculate(): void {
    try {
      let result: CalculationResult;
      
      if (this.mode === CalculationMode.CALCULATE_SHUTTER) {
        // 计算快门速度模式
        const shutterSpeed = this.exposureCalculator.calculateShutterSpeed(
          this.currentEV,
          this.iso,
          this.aperture
        );
        result = this.exposureCalculator.toStandardShutter(shutterSpeed);
        
        console.debug(`[LightMeterViewModel] Calculated shutter: ${result.displayName}`);
      } else {
        // 计算光圈模式
        const aperture = this.exposureCalculator.calculateAperture(
          this.currentEV,
          this.iso,
          this.shutterSpeed
        );
        result = this.exposureCalculator.toStandardAperture(aperture);
        
        console.debug(`[LightMeterViewModel] Calculated aperture: ${result.displayName}`);
      }
      
      // 更新计算结果
      this.calculatedValue = result.displayName;
      this.isWarning = result.isOutOfRange;
      
      if (result.isOutOfRange) {
        console.warn(`[LightMeterViewModel] Result out of range: ${result.displayName}`);
      }
      
    } catch (error) {
      console.error('[LightMeterViewModel] Calculate failed:', error);
      this.calculatedValue = 'Error';
      this.isWarning = true;
    }
  }
  
  /**
   * 切换计算模式
   * 在"计算快门"和"计算光圈"模式之间切换
   */
  switchMode(): void {
    // 切换模式
    if (this.mode === CalculationMode.CALCULATE_SHUTTER) {
      this.mode = CalculationMode.CALCULATE_APERTURE;
    } else {
      this.mode = CalculationMode.CALCULATE_SHUTTER;
    }
    
    console.info(`[LightMeterViewModel] Mode switched to ${this.mode}`);
    
    // 保存模式设置
    this.settingsManager.saveMode(this.mode);
    
    // 重新计算
    this.calculate();
  }
  
  /**
   * 开始监听EV值变化
   * 定时从CameraService获取最新EV值并触发计算
   */
  private startEVMonitoring(): void {
    if (this.evMonitorTimer) {
      return; // 已经在监听中
    }
    
    console.info('[LightMeterViewModel] Start EV monitoring');
    
    // 立即获取一次EV值
    this.updateEVValue();
    
    // 设置定时器，每200ms检查一次EV值
    this.evMonitorTimer = setInterval(() => {
      this.updateEVValue();
    }, this.EV_MONITOR_INTERVAL);
  }
  
  /**
   * 停止监听EV值变化
   */
  private stopEVMonitoring(): void {
    if (this.evMonitorTimer) {
      clearInterval(this.evMonitorTimer);
      this.evMonitorTimer = undefined;
      console.info('[LightMeterViewModel] EV monitoring stopped');
    }
  }
  
  /**
   * 更新EV值并触发计算
   */
  private updateEVValue(): void {
    const newEV = this.cameraService.getCurrentEV();
    
    // 只有当EV值发生变化时才更新和计算
    if (newEV !== this.currentEV) {
      this.currentEV = newEV;
      console.debug(`[LightMeterViewModel] EV updated to ${newEV.toFixed(2)}`);
      
      // 自动触发计算
      this.calculate();
    }
  }
  
  /**
   * 启动摄像头预览
   * @param surfaceId - XComponent提供的surface ID
   */
  async startPreview(surfaceId: string): Promise<void> {
    try {
      await this.cameraService.startPreview(surfaceId);
      console.info('[LightMeterViewModel] 预览已启动');
    } catch (error) {
      console.error('[LightMeterViewModel] 启动预览失败:', error);
      throw error;
    }
  }
  
  /**
   * 停止摄像头预览
   */
  stopPreview(): void {
    try {
      this.cameraService.stopPreview();
      console.info('[LightMeterViewModel] 预览已停止');
    } catch (error) {
      console.error('[LightMeterViewModel] 停止预览失败:', error);
      // 不抛出错误，允许应用继续运行
    }
  }
  
  /**
   * 清理资源
   * 释放所有服务和定时器
   */
  async dispose(): Promise<void> {
    try {
      // 停止EV监听
      this.stopEVMonitoring();
      
      // 释放摄像头资源
      await this.cameraService.release();
      
      // 清理设置管理器
      this.settingsManager.dispose();
      
      console.info('[LightMeterViewModel] 资源已释放');
    } catch (error) {
      console.error('[LightMeterViewModel] 释放资源失败:', error);
      // 不抛出错误，确保清理过程继续
    }
  }
}
