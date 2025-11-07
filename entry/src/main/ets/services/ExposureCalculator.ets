/**
 * 曝光计算服务
 * 实现曝光三角（ISO、光圈、快门速度）的计算逻辑
 */

import {
  STANDARD_APERTURES,
  STANDARD_SHUTTER_SPEEDS,
  SHUTTER_SPEED_NAMES,
  APERTURE_NAMES
} from '../models';

/**
 * 曝光计算结果接口
 */
export interface CalculationResult {
  /** 计算得到的原始数值 */
  value: number;
  /** 转换为标准档位后的数值 */
  standardValue: number;
  /** 显示名称 */
  displayName: string;
  /** 是否超出标准范围 */
  isOutOfRange: boolean;
}

/**
 * 曝光计算器类
 * 提供EV值与曝光参数之间的转换计算
 */
export class ExposureCalculator {
  /**
   * 根据EV值、ISO和光圈计算快门速度
   * 
   * 公式: EV = log2(N² / t) - log2(ISO / 100)
   * 推导: t = (N² * 100) / (ISO * 2^EV)
   * 
   * @param ev - 曝光值
   * @param iso - ISO感光度 (50-6400)
   * @param aperture - 光圈值 (f-number)
   * @returns 快门速度（秒）
   */
  calculateShutterSpeed(ev: number, iso: number, aperture: number): number {
    // t = (N² * 100) / (ISO * 2^EV)
    const shutterSpeed = (aperture * aperture * 100) / (iso * Math.pow(2, ev));
    return shutterSpeed;
  }

  /**
   * 根据EV值、ISO和快门速度计算光圈
   * 
   * 公式: EV = log2(N² / t) - log2(ISO / 100)
   * 推导: N² = t * ISO * 2^EV / 100
   *       N = sqrt(t * ISO * 2^EV / 100)
   * 
   * @param ev - 曝光值
   * @param iso - ISO感光度 (50-6400)
   * @param shutterSpeed - 快门速度（秒）
   * @returns 光圈值 (f-number)
   */
  calculateAperture(ev: number, iso: number, shutterSpeed: number): number {
    // N = sqrt(t * ISO * 2^EV / 100)
    const apertureSquared = (shutterSpeed * iso * Math.pow(2, ev)) / 100;
    const aperture = Math.sqrt(apertureSquared);
    return aperture;
  }

  /**
   * 将快门速度转换为最接近的标准档位
   * 
   * @param speed - 快门速度（秒）
   * @returns 计算结果对象
   */
  toStandardShutter(speed: number): CalculationResult {
    // 查找最接近的标准档位
    let closestSpeed = STANDARD_SHUTTER_SPEEDS[0];
    let minDiff = Math.abs(Math.log2(speed) - Math.log2(closestSpeed));

    for (const standardSpeed of STANDARD_SHUTTER_SPEEDS) {
      const diff = Math.abs(Math.log2(speed) - Math.log2(standardSpeed));
      if (diff < minDiff) {
        minDiff = diff;
        closestSpeed = standardSpeed;
      }
    }

    // 检查是否超出范围
    const minSpeed = STANDARD_SHUTTER_SPEEDS[0];
    const maxSpeed = STANDARD_SHUTTER_SPEEDS[STANDARD_SHUTTER_SPEEDS.length - 1];
    const isOutOfRange = speed < minSpeed || speed > maxSpeed;

    // 获取显示名称
    const displayName = SHUTTER_SPEED_NAMES.get(closestSpeed) || `${closestSpeed.toFixed(4)}s`;

    return {
      value: speed,
      standardValue: closestSpeed,
      displayName: displayName,
      isOutOfRange: isOutOfRange
    };
  }

  /**
   * 将光圈值转换为最接近的标准档位
   * 
   * @param aperture - 光圈值 (f-number)
   * @returns 计算结果对象
   */
  toStandardAperture(aperture: number): CalculationResult {
    // 查找最接近的标准档位
    let closestAperture = STANDARD_APERTURES[0];
    let minDiff = Math.abs(Math.log2(aperture) - Math.log2(closestAperture));

    for (const standardAperture of STANDARD_APERTURES) {
      const diff = Math.abs(Math.log2(aperture) - Math.log2(standardAperture));
      if (diff < minDiff) {
        minDiff = diff;
        closestAperture = standardAperture;
      }
    }

    // 检查是否超出范围
    const minAperture = STANDARD_APERTURES[0];
    const maxAperture = STANDARD_APERTURES[STANDARD_APERTURES.length - 1];
    const isOutOfRange = aperture < minAperture || aperture > maxAperture;

    // 获取显示名称
    const displayName = APERTURE_NAMES.get(closestAperture) || `f/${closestAperture.toFixed(1)}`;

    return {
      value: aperture,
      standardValue: closestAperture,
      displayName: displayName,
      isOutOfRange: isOutOfRange
    };
  }
}
