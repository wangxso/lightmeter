/**
 * 测光表应用主页面
 * 组合CameraPreview、ControlPanel、ResultDisplay组件
 * 实现完整的测光和曝光计算功能
 */

import { CameraPreview } from '../components/CameraPreview';
import { ControlPanel } from '../components/ControlPanel';
import { ResultDisplay } from '../components/ResultDisplay';
import { LightMeterViewModel } from '../viewmodels/LightMeterViewModel';
import { ToastUtil } from '../utils/ToastUtil';
import abilityAccessCtrl, { Permissions } from '@ohos.abilityAccessCtrl';
import common from '@ohos.app.ability.common';
import bundleManager from '@ohos.bundle.bundleManager';

@Entry
@Component
struct MainPage {
  // ViewModel实例
  private viewModel?: LightMeterViewModel;
  
  // 状态变量 - 绑定到ViewModel
  @State currentEV: number = 0;
  @State iso: number = 400;
  @State aperture: number = 5.6;
  @State shutterSpeed: number = 1 / 125;
  @State mode: string = 'shutter';
  @State calculatedValue: string = '--';
  @State isWarning: boolean = false;
  
  // UI状态
  @State isLoading: boolean = true;
  @State errorMessage: string = '';
  @State showPermissionDialog: boolean = false;
  
  // 摄像头surface ID
  private surfaceId: string = '';
  
  /**
   * 页面即将显示时调用
   */
  async aboutToAppear(): Promise<void> {
    console.info('[MainPage] aboutToAppear');
    
    try {
      // 检查并请求摄像头权限
      const hasPermission = await this.checkAndRequestPermission();
      
      if (!hasPermission) {
        this.showPermissionDialog = true;
        this.isLoading = false;
        ToastUtil.showWarning('需要摄像头权限才能使用测光功能');
        return;
      }
      
      // 初始化ViewModel
      await this.initializeViewModel();
      
    } catch (error) {
      console.error('[MainPage] aboutToAppear failed:', error);
      const errorMsg = error instanceof Error ? error.message : '初始化失败，请重试';
      this.errorMessage = errorMsg;
      this.isLoading = false;
    }
  }
  
  /**
   * 页面即将销毁时调用
   */
  async aboutToDisappear(): Promise<void> {
    console.info('[MainPage] aboutToDisappear');
    
    // 清理ViewModel资源
    if (this.viewModel) {
      await this.viewModel.dispose();
    }
  }
  
  /**
   * 页面显示时调用
   * 在页面从后台返回前台时重新启动摄像头预览
   */
  onPageShow(): void {
    console.info('[MainPage] onPageShow');
    
    // 如果已经初始化且有surfaceId，重新启动预览
    if (this.viewModel && this.surfaceId && !this.isLoading && !this.errorMessage) {
      this.viewModel.startPreview(this.surfaceId).catch((error) => {
        console.error('[MainPage] Restart preview failed:', error);
        const errorMsg = error instanceof Error ? error.message : '重启预览失败';
        ToastUtil.showError(errorMsg);
      });
    }
  }
  
  /**
   * 页面隐藏时调用
   * 在页面进入后台时停止摄像头预览以节省资源
   */
  onPageHide(): void {
    console.info('[MainPage] onPageHide');
    
    // 停止摄像头预览
    if (this.viewModel) {
      this.viewModel.stopPreview();
    }
  }
  
  /**
   * 返回键按下时调用
   * 释放资源并允许页面返回
   * @returns true表示拦截返回事件，false表示允许返回
   */
  onBackPress(): boolean | void {
    console.info('[MainPage] onBackPress');
    
    // 释放资源
    if (this.viewModel) {
      this.viewModel.dispose().catch((error) => {
        console.error('[MainPage] Dispose on back press failed:', error);
      });
    }
    
    // 返回false允许页面正常返回
    return false;
  }
  
  /**
   * 检查并请求摄像头权限
   * @returns 是否已授权
   */
  private async checkAndRequestPermission(): Promise<boolean> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT);
      
      // 检查权限状态
      const permission: Permissions = 'ohos.permission.CAMERA';
      const grantStatus = await atManager.checkAccessToken(bundleInfo.appId, permission);
      
      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        console.info('[MainPage] Camera permission already granted');
        return true;
      }
      
      // 请求权限
      console.info('[MainPage] Requesting camera permission');
      const requestResult = await atManager.requestPermissionsFromUser(context, [permission]);
      
      if (requestResult.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        console.info('[MainPage] Camera permission granted');
        return true;
      } else {
        console.warn('[MainPage] Camera permission denied');
        return false;
      }
      
    } catch (error) {
      console.error('[MainPage] Check permission failed:', error);
      return false;
    }
  }
  
  /**
   * 初始化ViewModel
   */
  private async initializeViewModel(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      this.viewModel = new LightMeterViewModel(context);
      
      // 初始化ViewModel（加载设置、初始化摄像头）
      await this.viewModel.initialize();
      
      // 同步ViewModel状态到UI
      this.syncViewModelState();
      
      this.isLoading = false;
      console.info('[MainPage] ViewModel initialized successfully');
      
    } catch (error) {
      console.error('[MainPage] Initialize ViewModel failed:', error);
      const errorMsg = error instanceof Error ? error.message : '摄像头初始化失败';
      this.errorMessage = errorMsg;
      this.isLoading = false;
      ToastUtil.showError(errorMsg);
      throw error;
    }
  }
  
  /**
   * 同步ViewModel状态到UI
   * 设置定时器定期更新UI状态
   */
  private syncViewModelState(): void {
    if (!this.viewModel) {
      return;
    }
    
    // 立即同步一次
    this.updateStateFromViewModel();
    
    // 设置定时器，每100ms同步一次状态
    setInterval(() => {
      this.updateStateFromViewModel();
    }, 100);
  }
  
  /**
   * 从ViewModel更新UI状态
   */
  private updateStateFromViewModel(): void {
    if (!this.viewModel) {
      return;
    }
    
    this.currentEV = this.viewModel.currentEV;
    this.iso = this.viewModel.iso;
    this.aperture = this.viewModel.aperture;
    this.shutterSpeed = this.viewModel.shutterSpeed;
    this.mode = this.viewModel.mode;
    this.calculatedValue = this.viewModel.calculatedValue;
    this.isWarning = this.viewModel.isWarning;
  }
  
  /**
   * 处理XComponent surface创建
   * @param surfaceId - surface ID
   */
  private handleSurfaceCreated = async (surfaceId: string): Promise<void> => {
    console.info(`[MainPage] Surface created: ${surfaceId}`);
    this.surfaceId = surfaceId;
    
    // 启动摄像头预览
    if (this.viewModel) {
      try {
        await this.viewModel.startPreview(surfaceId);
        console.info('[MainPage] Preview started successfully');
      } catch (error) {
        console.error('[MainPage] Start preview failed:', error);
        const errorMsg = error instanceof Error ? error.message : '启动预览失败';
        this.errorMessage = errorMsg;
        ToastUtil.showError(errorMsg);
      }
    }
  }
  
  /**
   * 处理ISO变化
   */
  private handleISOChange = (value: number): void => {
    if (this.viewModel) {
      this.viewModel.updateISO(value);
    }
  }
  
  /**
   * 处理光圈变化
   */
  private handleApertureChange = (value: number): void => {
    if (this.viewModel) {
      this.viewModel.updateAperture(value);
    }
  }
  
  /**
   * 处理快门速度变化
   */
  private handleShutterSpeedChange = (value: number): void => {
    if (this.viewModel) {
      this.viewModel.updateShutterSpeed(value);
    }
  }
  
  /**
   * 处理模式切换
   */
  private handleModeSwitch = (): void => {
    if (this.viewModel) {
      this.viewModel.switchMode();
      const newMode = this.viewModel.mode === 'shutter' ? '计算快门速度' : '计算光圈';
      ToastUtil.show(`已切换到${newMode}模式`, 1500);
    }
  }
  
  /**
   * 重试初始化
   */
  private handleRetry = async (): Promise<void> => {
    this.isLoading = true;
    this.errorMessage = '';
    
    try {
      await this.initializeViewModel();
      ToastUtil.showSuccess('初始化成功');
    } catch (error) {
      console.error('[MainPage] Retry failed:', error);
      // 错误消息已在initializeViewModel中显示
    }
  }
  
  /**
   * 打开系统设置页面
   */
  private openSettings = (): void => {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      // 跳转到应用详情页面
      context.startAbility({
        bundleName: 'com.huawei.hmos.settings',
        abilityName: 'com.huawei.hmos.settings.MainAbility',
        uri: 'application_info_entry',
        parameters: {
          pushParams: context.abilityInfo.bundleName
        }
      });
    } catch (error) {
      console.error('[MainPage] Open settings failed:', error);
    }
  }
  
  build() {
    Column() {
      if (this.isLoading) {
        // 加载状态
        this.buildLoadingView();
      } else if (this.showPermissionDialog) {
        // 权限请求对话框
        this.buildPermissionView();
      } else if (this.errorMessage) {
        // 错误状态
        this.buildErrorView();
      } else {
        // 正常界面
        this.buildMainView();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8FBFF')
  }
  
  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    Column({ space: 28 }) {
      // 加载动画容器
      Column() {
        LoadingProgress()
          .width(56)
          .height(56)
          .color('#007DFF')
      }
      .width(120)
      .height(120)
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .justifyContent(FlexAlign.Center)
      .shadow({ radius: 16, color: 'rgba(0, 125, 255, 0.15)', offsetY: 4 })
      
      // 加载文字
      Column({ space: 8 }) {
        Text('正在初始化')
          .fontSize(20)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
          .letterSpacing(0.5)
        
        Text('正在启动摄像头和加载设置...')
          .fontSize(14)
          .fontColor('#999999')
          .opacity(0.8)
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#F8FBFF')
  }
  
  /**
   * 构建权限请求视图
   */
  @Builder
  buildPermissionView() {
    Column({ space: 32 }) {
      // 图标容器
      Column() {
        Image($r('sys.symbol.camera_fill'))
          .width(64)
          .height(64)
          .fillColor('#007DFF')
      }
      .width(120)
      .height(120)
      .backgroundColor('#F0F8FF')
      .borderRadius(60)
      .justifyContent(FlexAlign.Center)
      
      // 文字内容
      Column({ space: 12 }) {
        Text('需要摄像头权限')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .letterSpacing(0.5)
        
        Text('测光表需要使用摄像头测量环境光线，以计算准确的曝光参数。')
          .fontSize(15)
          .fontColor('#666666')
          .textAlign(TextAlign.Center)
          .lineHeight(24)
          .padding({ left: 32, right: 32 })
      }
      
      // 按钮
      Button('前往设置')
        .width(200)
        .height(48)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .backgroundColor('#007DFF')
        .borderRadius(24)
        .shadow({ radius: 12, color: 'rgba(0, 125, 255, 0.3)', offsetY: 4 })
        .onClick(() => {
          this.openSettings();
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .padding(24)
    .backgroundColor('#F8FBFF')
  }
  
  /**
   * 构建错误视图
   */
  @Builder
  buildErrorView() {
    Column({ space: 32 }) {
      // 错误图标容器
      Column() {
        Image($r('sys.symbol.exclamationmark_triangle_fill'))
          .width(64)
          .height(64)
          .fillColor('#FF6B6B')
      }
      .width(120)
      .height(120)
      .backgroundColor('#FFF5F5')
      .borderRadius(60)
      .justifyContent(FlexAlign.Center)
      
      // 错误信息
      Column({ space: 12 }) {
        Text('初始化失败')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .letterSpacing(0.5)
        
        Text(this.errorMessage)
          .fontSize(15)
          .fontColor('#666666')
          .textAlign(TextAlign.Center)
          .lineHeight(24)
          .padding({ left: 32, right: 32 })
      }
      
      // 重试按钮
      Button('重试')
        .width(200)
        .height(48)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .backgroundColor('#007DFF')
        .borderRadius(24)
        .shadow({ radius: 12, color: 'rgba(0, 125, 255, 0.3)', offsetY: 4 })
        .onClick(() => {
          this.handleRetry();
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .padding(24)
    .backgroundColor('#F8FBFF')
  }
  
  /**
   * 构建主视图
   */
  @Builder
  buildMainView() {
    Column() {
      // 摄像头预览区域（占据上半部分，使用flex布局适配不同屏幕）
      CameraPreview({
        currentEV: $currentEV,
        onSurfaceCreated: this.handleSurfaceCreated
      })
        .width('100%')
        .layoutWeight(1)
        .constraintSize({ minHeight: 200, maxHeight: '60%' })
      
      // 控制面板和结果显示区域（占据下半部分，使用flex布局）
      Column({ space: 12 }) {
        // 计算结果显示
        ResultDisplay({
          mode: $mode,
          calculatedValue: $calculatedValue,
          isWarning: $isWarning
        })
        
        // 控制面板
        ControlPanel({
          mode: $mode,
          iso: $iso,
          aperture: $aperture,
          shutterSpeed: $shutterSpeed,
          onModeSwitch: this.handleModeSwitch,
          onISOChange: this.handleISOChange,
          onApertureChange: this.handleApertureChange,
          onShutterSpeedChange: this.handleShutterSpeedChange
        })
      }
      .width('100%')
      .layoutWeight(1)
      .constraintSize({ minHeight: 300 })
      .padding({ left: 16, right: 16, top: 12, bottom: 16 })
      .backgroundColor('#FFFFFF')
    }
    .width('100%')
    .height('100%')
  }
}
