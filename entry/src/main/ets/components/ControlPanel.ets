/**
 * 控制面板组件
 * 提供模式切换、ISO/光圈/快门速度选择功能
 */

import { CalculationMode } from '../models/CalculationMode';
import { STANDARD_APERTURES, STANDARD_SHUTTER_SPEEDS, SHUTTER_SPEED_NAMES, APERTURE_NAMES, ISO_MIN, ISO_MAX } from '../models/ExposureConstants';

@Component
export struct ControlPanel {
  // 当前计算模式
  @Link mode: CalculationMode;
  
  // 曝光参数
  @Link iso: number;
  @Link aperture: number;
  @Link shutterSpeed: number;
  
  // 回调函数
  onModeSwitch?: () => void;
  onISOChange?: (value: number) => void;
  onApertureChange?: (value: number) => void;
  onShutterSpeedChange?: (value: number) => void;
  
  build() {
    Column({ space: 12 }) {
      // 模式切换按钮
      Row({ space: 12 }) {
        Text('计算模式:')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        Button(this.mode === CalculationMode.CALCULATE_SHUTTER ? '计算快门' : '计算光圈')
          .fontSize(14)
          .height(36)
          .padding({ left: 16, right: 16 })
          .backgroundColor(this.mode === CalculationMode.CALCULATE_SHUTTER ? '#007DFF' : '#3366DD')
          .borderRadius(18)
          .onClick(() => {
            if (this.onModeSwitch) {
              this.onModeSwitch();
            }
          })
          .animation({
            duration: 300,
            curve: Curve.EaseInOut
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      
      Divider()
        .color('#E5E5E5')
        .strokeWidth(1)
      
      // ISO选择器
      this.buildISOSelector()
      
      // 光圈选择器（计算快门模式时显示）
      if (this.mode === CalculationMode.CALCULATE_SHUTTER) {
        this.buildApertureSelector()
          .transition({
            type: TransitionType.Insert,
            opacity: 0,
            translate: { y: -20 }
          })
          .transition({
            type: TransitionType.Delete,
            opacity: 0,
            translate: { y: 20 }
          })
      }
      
      // 快门速度选择器（计算光圈模式时显示）
      if (this.mode === CalculationMode.CALCULATE_APERTURE) {
        this.buildShutterSpeedSelector()
          .transition({
            type: TransitionType.Insert,
            opacity: 0,
            translate: { y: -20 }
          })
          .transition({
            type: TransitionType.Delete,
            opacity: 0,
            translate: { y: 20 }
          })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(Color.White)
    .borderRadius(16)
    .shadow({ radius: 8, color: 'rgba(0, 0, 0, 0.08)', offsetY: 2 })
  }

  /**
   * ISO选择器
   */
  @Builder
  buildISOSelector() {
    Column({ space: 8 }) {
      Row() {
        Text('ISO:')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        Text(this.iso.toString())
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#007DFF')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      
      Slider({
        value: this.iso,
        min: ISO_MIN,
        max: ISO_MAX,
        step: 50,
        style: SliderStyle.OutSet
      })
        .blockColor('#007DFF')
        .trackColor('#E5E5E5')
        .selectedColor('#007DFF')
        .trackThickness(4)
        .showSteps(false)
        .showTips(true)
        .onChange((value: number) => {
          if (this.onISOChange) {
            this.onISOChange(Math.round(value));
          }
        })
    }
    .width('100%')
  }
  
  /**
   * 光圈选择器
   */
  @Builder
  buildApertureSelector() {
    Column({ space: 8 }) {
      Text('光圈:')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .width('100%')
      
      Select(STANDARD_APERTURES.map(a => ({
        value: APERTURE_NAMES.get(a) || `f/${a}`
      })))
        .selected(STANDARD_APERTURES.indexOf(this.aperture))
        .value(APERTURE_NAMES.get(this.aperture) || `f/${this.aperture}`)
        .font({ size: 16, weight: FontWeight.Medium })
        .selectedOptionFont({ size: 16 })
        .optionFont({ size: 16 })
        .fontColor('#333333')
        .selectedOptionBgColor('#F0F8FF')
        .optionBgColor('#FFFFFF')
        .onSelect((index: number) => {
          const selectedAperture = STANDARD_APERTURES[index];
          if (this.onApertureChange) {
            this.onApertureChange(selectedAperture);
          }
        })
    }
    .width('100%')
  }
  
  /**
   * 快门速度选择器
   */
  @Builder
  buildShutterSpeedSelector() {
    Column({ space: 8 }) {
      Text('快门速度:')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .width('100%')
      
      Select(STANDARD_SHUTTER_SPEEDS.map(s => ({
        value: SHUTTER_SPEED_NAMES.get(s) || `${s}s`
      })))
        .selected(STANDARD_SHUTTER_SPEEDS.indexOf(this.shutterSpeed))
        .value(SHUTTER_SPEED_NAMES.get(this.shutterSpeed) || `${this.shutterSpeed}s`)
        .font({ size: 16, weight: FontWeight.Medium })
        .selectedOptionFont({ size: 16 })
        .optionFont({ size: 16 })
        .fontColor('#333333')
        .selectedOptionBgColor('#F0F8FF')
        .optionBgColor('#FFFFFF')
        .onSelect((index: number) => {
          const selectedShutter = STANDARD_SHUTTER_SPEEDS[index];
          if (this.onShutterSpeedChange) {
            this.onShutterSpeedChange(selectedShutter);
          }
        })
    }
    .width('100%')
  }
}
