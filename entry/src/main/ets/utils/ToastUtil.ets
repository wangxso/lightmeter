/**
 * Toast工具类
 * 提供统一的Toast提示功能
 */

import promptAction from '@ohos.promptAction';

/**
 * Toast工具类
 */
export class ToastUtil {
  /**
   * 显示成功提示
   * @param message - 提示消息
   */
  static showSuccess(message: string): void {
    promptAction.showToast({
      message: message,
      duration: 2000,
      bottom: 100
    });
  }
  
  /**
   * 显示错误提示
   * @param message - 错误消息
   */
  static showError(message: string): void {
    promptAction.showToast({
      message: message,
      duration: 3000,
      bottom: 100
    });
  }
  
  /**
   * 显示警告提示
   * @param message - 警告消息
   */
  static showWarning(message: string): void {
    promptAction.showToast({
      message: message,
      duration: 2500,
      bottom: 100
    });
  }
  
  /**
   * 显示普通提示
   * @param message - 提示消息
   * @param duration - 持续时间（毫秒），默认2000ms
   */
  static show(message: string, duration: number = 2000): void {
    promptAction.showToast({
      message: message,
      duration: duration,
      bottom: 100
    });
  }
}
