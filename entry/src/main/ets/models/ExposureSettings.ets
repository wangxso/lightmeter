/**
 * 曝光参数设置接口
 * 定义曝光三角的三个核心参数
 */
export interface ExposureSettings {
  /** ISO感光度值，范围: 50-6400 */
  iso: number;
  
  /** 光圈值 (f-number)，范围: 1.4-22 */
  aperture: number;
  
  /** 快门速度，单位: 秒 */
  shutterSpeed: number;
}
