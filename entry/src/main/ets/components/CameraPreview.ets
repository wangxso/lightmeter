/**
 * 摄像头预览组件
 * 使用XComponent创建摄像头预览表面，并显示当前EV值
 */

@Component
export struct CameraPreview {
  // 当前EV值
  @Link currentEV: number;
  
  // 回调函数：当XComponent准备好时，返回surfaceId
  onSurfaceCreated?: (surfaceId: string) => void;
  
  // XComponent控制器
  private xComponentController: XComponentController = new XComponentController();
  
  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 摄像头预览表面
      XComponent({
        id: 'camera_preview',
        type: XComponentType.SURFACE,
        controller: this.xComponentController
      })
        .onLoad(() => {
          console.info('[CameraPreview] XComponent loaded');
          
          // 获取surfaceId并通知父组件
          const surfaceId = this.xComponentController.getXComponentSurfaceId();
          console.info(`[CameraPreview] Surface ID: ${surfaceId}`);
          
          if (this.onSurfaceCreated) {
            this.onSurfaceCreated(surfaceId);
          }
        })
        .width('100%')
        .height('100%')
      
      // EV值显示叠加层
      Column() {
        Row({ space: 8 }) {
          Image($r('sys.symbol.light_max'))
            .width(20)
            .height(20)
            .fillColor(Color.White)
          
          Text(`EV ${this.currentEV.toFixed(1)}`)
            .fontSize(22)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
        }
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        .backgroundColor('rgba(0, 0, 0, 0.6)')
        .borderRadius(20)
        .margin({ top: 24, left: 20 })
        .shadow({ radius: 8, color: 'rgba(0, 0, 0, 0.3)', offsetY: 2 })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }
}
