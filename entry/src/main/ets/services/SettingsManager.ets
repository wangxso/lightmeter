import { preferences } from '@kit.ArkData';
import { ExposureSettings } from '../models/ExposureSettings';
import { CalculationMode } from '../models/CalculationMode';

/**
 * 设置管理服务
 * 负责应用设置的持久化存储和加载
 */
export class SettingsManager {
  private static readonly PREFERENCES_NAME = 'lightmeter_settings';
  private static readonly KEY_ISO = 'iso';
  private static readonly KEY_APERTURE = 'aperture';
  private static readonly KEY_SHUTTER_SPEED = 'shutter_speed';
  private static readonly KEY_MODE = 'calculation_mode';
  
  // 默认设置值
  private static readonly DEFAULT_ISO = 400;
  private static readonly DEFAULT_APERTURE = 5.6;
  private static readonly DEFAULT_SHUTTER_SPEED = 1 / 125;
  private static readonly DEFAULT_MODE = CalculationMode.CALCULATE_SHUTTER;
  
  private preferencesStore: preferences.Preferences | null = null;
  private saveTimer: number | null = null;
  private static readonly DEBOUNCE_DELAY = 1000; // 1秒防抖延迟
  
  /**
   * 初始化Preferences存储
   */
  async initialize(context: Context): Promise<void> {
    try {
      this.preferencesStore = await preferences.getPreferences(context, SettingsManager.PREFERENCES_NAME);
      console.info('[SettingsManager] 初始化成功');
    } catch (error) {
      console.error('[SettingsManager] 初始化失败，将使用默认设置', error);
      // 不抛出错误，允许应用继续运行，使用默认值
      this.preferencesStore = null;
    }
  }
  
  /**
   * 保存曝光参数设置（带防抖）
   * @param settings 曝光参数
   */
  saveSettings(settings: ExposureSettings): void {
    // 清除之前的定时器
    if (this.saveTimer !== null) {
      clearTimeout(this.saveTimer);
    }
    
    // 设置新的定时器，延迟保存
    this.saveTimer = setTimeout(async () => {
      await this.saveSettingsImmediate(settings);
      this.saveTimer = null;
    }, SettingsManager.DEBOUNCE_DELAY);
  }
  
  /**
   * 立即保存曝光参数设置（内部方法）
   * @param settings 曝光参数
   */
  private async saveSettingsImmediate(settings: ExposureSettings): Promise<void> {
    if (!this.preferencesStore) {
      console.warn('[SettingsManager] Preferences未初始化，无法保存设置');
      return;
    }
    
    try {
      await this.preferencesStore.put(SettingsManager.KEY_ISO, settings.iso);
      await this.preferencesStore.put(SettingsManager.KEY_APERTURE, settings.aperture);
      await this.preferencesStore.put(SettingsManager.KEY_SHUTTER_SPEED, settings.shutterSpeed);
      await this.preferencesStore.flush();
      console.debug('[SettingsManager] 设置保存成功');
    } catch (error) {
      console.error('[SettingsManager] 保存设置失败，但不影响应用运行', error);
      // 不抛出错误，允许应用继续运行
    }
  }
  
  /**
   * 加载曝光参数设置
   * @returns 曝光参数，如果不存在则返回默认值
   */
  async loadSettings(): Promise<ExposureSettings> {
    if (!this.preferencesStore) {
      console.warn('[SettingsManager] Preferences未初始化，使用默认设置');
      return this.getDefaultSettings();
    }
    
    try {
      const iso = await this.preferencesStore.get(SettingsManager.KEY_ISO, SettingsManager.DEFAULT_ISO) as number;
      const aperture = await this.preferencesStore.get(SettingsManager.KEY_APERTURE, SettingsManager.DEFAULT_APERTURE) as number;
      const shutterSpeed = await this.preferencesStore.get(SettingsManager.KEY_SHUTTER_SPEED, SettingsManager.DEFAULT_SHUTTER_SPEED) as number;
      
      console.info('[SettingsManager] 设置加载成功');
      return {
        iso,
        aperture,
        shutterSpeed
      };
    } catch (error) {
      console.error('[SettingsManager] 加载设置失败，使用默认设置', error);
      return this.getDefaultSettings();
    }
  }
  
  /**
   * 保存计算模式（带防抖）
   * @param mode 计算模式
   */
  saveMode(mode: CalculationMode): void {
    // 清除之前的定时器
    if (this.saveTimer !== null) {
      clearTimeout(this.saveTimer);
    }
    
    // 设置新的定时器，延迟保存
    this.saveTimer = setTimeout(async () => {
      await this.saveModeImmediate(mode);
      this.saveTimer = null;
    }, SettingsManager.DEBOUNCE_DELAY);
  }
  
  /**
   * 立即保存计算模式（内部方法）
   * @param mode 计算模式
   */
  private async saveModeImmediate(mode: CalculationMode): Promise<void> {
    if (!this.preferencesStore) {
      console.warn('[SettingsManager] Preferences未初始化，无法保存模式');
      return;
    }
    
    try {
      await this.preferencesStore.put(SettingsManager.KEY_MODE, mode);
      await this.preferencesStore.flush();
      console.debug('[SettingsManager] 模式保存成功');
    } catch (error) {
      console.error('[SettingsManager] 保存模式失败，但不影响应用运行', error);
      // 不抛出错误，允许应用继续运行
    }
  }
  
  /**
   * 加载计算模式
   * @returns 计算模式，如果不存在则返回默认值
   */
  async loadMode(): Promise<CalculationMode> {
    if (!this.preferencesStore) {
      console.warn('[SettingsManager] Preferences未初始化，使用默认模式');
      return SettingsManager.DEFAULT_MODE;
    }
    
    try {
      const mode = await this.preferencesStore.get(SettingsManager.KEY_MODE, SettingsManager.DEFAULT_MODE) as string;
      console.info('[SettingsManager] 模式加载成功');
      return mode as CalculationMode;
    } catch (error) {
      console.error('[SettingsManager] 加载模式失败，使用默认模式', error);
      return SettingsManager.DEFAULT_MODE;
    }
  }
  
  /**
   * 获取默认设置
   * @returns 默认曝光参数
   */
  private getDefaultSettings(): ExposureSettings {
    return {
      iso: SettingsManager.DEFAULT_ISO,
      aperture: SettingsManager.DEFAULT_APERTURE,
      shutterSpeed: SettingsManager.DEFAULT_SHUTTER_SPEED
    };
  }
  
  /**
   * 清理资源
   */
  dispose(): void {
    if (this.saveTimer !== null) {
      clearTimeout(this.saveTimer);
      this.saveTimer = null;
    }
    this.preferencesStore = null;
  }
}
