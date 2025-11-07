/**
 * 计算结果显示组件
 * 显示计算出的快门速度或光圈值，并在超出范围时显示警告
 */

import { CalculationMode } from '../models/CalculationMode';

@Component
export struct ResultDisplay {
  // 当前计算模式
  @Link mode: CalculationMode;
  
  // 计算结果
  @Link calculatedValue: string;
  
  // 是否显示警告
  @Link isWarning: boolean;
  
  build() {
    Column({ space: 12 }) {
      // 结果标签
      Text(this.mode === CalculationMode.CALCULATE_SHUTTER ? '建议快门速度' : '建议光圈')
        .fontSize(13)
        .fontColor('#666666')
        .fontWeight(FontWeight.Regular)
        .letterSpacing(0.5)
      
      // 结果值显示
      Row({ space: 12 }) {
        Text(this.calculatedValue)
          .fontSize(44)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isWarning ? '#FF6B6B' : '#007DFF')
          .animation({
            duration: 300,
            curve: Curve.EaseInOut
          })
        
        // 警告图标（带动画效果）
        if (this.isWarning) {
          Image($r('sys.symbol.exclamationmark_triangle_fill'))
            .width(28)
            .height(28)
            .fillColor('#FF6B6B')
            .animation({
              duration: 300,
              curve: Curve.EaseInOut
            })
        }
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      
      // 警告提示文字（带背景色和圆角）
      if (this.isWarning) {
        Row({ space: 8 }) {
          Image($r('sys.symbol.info_circle_fill'))
            .width(14)
            .height(14)
            .fillColor('#FF6B6B')
          
          Text('结果超出标准范围，建议调整其他参数')
            .fontSize(12)
            .fontColor('#FF6B6B')
            .textAlign(TextAlign.Center)
        }
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .backgroundColor('#FFE5E5')
        .borderRadius(12)
        .animation({
          duration: 300,
          curve: Curve.EaseInOut
        })
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 20, bottom: 20 })
    .backgroundColor(this.isWarning ? '#FFF5F5' : '#F8FBFF')
    .borderRadius(16)
    .justifyContent(FlexAlign.Center)
    .shadow({ radius: 8, color: 'rgba(0, 0, 0, 0.08)', offsetY: 2 })
    .animation({
      duration: 300,
      curve: Curve.EaseInOut
    })
  }
}
