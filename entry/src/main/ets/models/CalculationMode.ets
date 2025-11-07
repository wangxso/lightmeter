/**
 * 计算模式枚举
 * 定义测光表应用支持的两种计算模式
 */
export enum CalculationMode {
  /** 计算快门速度模式 - 用户输入ISO和光圈，计算快门速度 */
  CALCULATE_SHUTTER = 'shutter',
  
  /** 计算光圈模式 - 用户输入ISO和快门速度，计算光圈 */
  CALCULATE_APERTURE = 'aperture'
}
