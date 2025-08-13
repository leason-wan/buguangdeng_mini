import { window } from '@kit.ArkUI'

// 定义颜色主题的接口
interface ColorTheme {
  name: string
  color: string
}

// HSL颜色转RGB
function hslToRgb(h: number, s: number, l: number): string {
  let r: number, g: number, b: number

  if (s === 0) {
    r = g = b = l // 灰度
  } else {
    const hue2rgb = (p: number, q: number, t: number) => {
      if (t < 0) t += 1
      if (t > 1) t -= 1
      if (t < 1/6) return p + (q - p) * 6 * t
      if (t < 1/2) return q
      if (t < 2/3) return p + (q - p) * (2/3 - t) * 6
      return p
    }

    const q = l < 0.5 ? l * (1 + s) : l + s - l * s
    const p = 2 * l - q
    r = hue2rgb(p, q, h + 1/3)
    g = hue2rgb(p, q, h)
    b = hue2rgb(p, q, h - 1/3)
  }

  return `#${Math.round(r * 255).toString(16).padStart(2, '0')}${
  Math.round(g * 255).toString(16).padStart(2, '0')}${
  Math.round(b * 255).toString(16).padStart(2, '0')}`
}

interface IHsl { h: number, s: number, l: number }

// 在HSL转RGB函数后添加RGB转HSL函数
function rgbToHsl(hex: string): IHsl {
  // 将hex转为rgb
  const r = parseInt(hex.slice(1, 3), 16) / 255
  const g = parseInt(hex.slice(3, 5), 16) / 255
  const b = parseInt(hex.slice(5, 7), 16) / 255

  const max = Math.max(r, g, b)
  const min = Math.min(r, g, b)
  let h: number
  let s: number
  const l = (max + min) / 2

  if (max === min) {
    h = s = 0 // 灰色
  } else {
    const d = max - min
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min)
    switch (max) {
      case r:
        h = (g - b) / d + (g < b ? 6 : 0)
        break
      case g:
        h = (b - r) / d + 2
        break
      case b:
        h = (r - g) / d + 4
        break
      default:
        h = 0
    }
    h /= 6
  }

  return { h, s, l }
}

@Entry
@Component
struct Index {
  @State lightness: number = 1 // 屏幕亮度
  @State topHue: number = 0.5 // 上半部分色相
  @State topSaturation: number = 1 // 上半部分饱和度
  @State bottomHue: number = 0.5 // 下半部分色相
  @State bottomSaturation: number = 1 // 下半部分饱和度
  @State selectedTopColor: string = '#FFFFFF' // 上半部分背景色
  @State selectedBottomColor: string = '#FFFFFF' // 下半部分背景色
  @State currentPart: 'top' | 'bottom' = 'top' // 当前选中的部分
  @State isPanelVisible: boolean = true // 控制面板显示状态

  // 预设的颜色主题
  private colorThemes: ColorTheme[] = [
    { name: '少女', color: '#FFB6C1' },
    { name: '磨皮', color: '#8A2BE2' },
    { name: '冷白', color: '#B4E4E4' },
    { name: '百搭', color: '#FFFFFF' }
  ]

  // 生成渐变色数组
  private getGradientColors(): [string, number][] {
    // 生成6个基础颜色点：红、黄、绿、青、蓝、洋红
    return [
      [hslToRgb(0, 1, 0.5), 0],      // 红色
      [hslToRgb(1/6, 1, 0.5), 0.2],  // 黄色
      [hslToRgb(2/6, 1, 0.5), 0.4],  // 绿色
      [hslToRgb(3/6, 1, 0.5), 0.6],  // 青色
      [hslToRgb(4/6, 1, 0.5), 0.8],  // 蓝色
      [hslToRgb(5/6, 1, 0.5), 0.9],  // 洋红色
      [hslToRgb(1, 1, 0.5), 1]       // 回到红色
    ]
  }

  // 更新选中的颜色
  private updateSelectedColor() {
    if (this.currentPart === 'top') {
      this.selectedTopColor = hslToRgb(this.topHue, this.topSaturation, 0.5)
    } else {
      this.selectedBottomColor = hslToRgb(this.bottomHue, this.bottomSaturation, 0.5)
    }
  }

  // 设置屏幕亮度
  setLightness(value: number) {
    this.lightness = value
    window.getLastWindow(getContext(this)).then(win => {
      win.setWindowBrightness(this.lightness, (err) => {
        if (err.code) {
          console.error('设置亮度失败：' + JSON.stringify(err))
          return
        }
        console.info('设置亮度成功')
      })
    })
  }

  @Builder
  SettingPanel() {
    // 控制面板
    Column() {
      // 添加一个半透明背景遮罩
      Column() {
        // 颜色主题选择区
        Row({ space: 12 }) {
          ForEach(this.colorThemes, (item: ColorTheme) => {
            Column() {
              Circle({ width: 50, height: 50 })
                .fill(item.color)
                .onClick(() => {
                  const hsl = rgbToHsl(item.color)
                  if (this.currentPart === 'top') {
                    this.selectedTopColor = item.color
                    this.topHue = hsl.h
                    this.topSaturation = hsl.s
                  } else {
                    this.selectedBottomColor = item.color
                    this.bottomHue = hsl.h
                    this.bottomSaturation = hsl.s
                  }
                })
              Text(item.name)
                .fontSize(12)
                .margin({ top: 8 })
                .fontColor(Color.White)
            }
          })
        }
        .width('90%')
        .margin({ bottom: 24 })

        // 屏幕亮度调节
        Column({ space: 12 }) {
          Text('屏幕亮度')
            .fontSize(14)
            .opacity(0.6)
          Slider({
            value: this.lightness,
            min: 0,
            max: 1,
            step: 0.01,
            style: SliderStyle.OutSet
          })
            .width('90%')
            .trackThickness(12)
            .showTips(false)
            .onChange((value: number) => {
              this.setLightness(value)
            })
        }
        .width('100%')
        .height(40)
        .margin({ top: 20, bottom: 20 })

        // 色相调节
        Column({ space: 12 }) {
          Text(`${this.currentPart === 'top' ? '上部' : '下部'}色相`)
            .fontSize(14)
            .opacity(0.6)
          Slider({
            value: this.currentPart === 'top' ? this.topHue : this.bottomHue,
            min: 0,
            max: 1,
            step: 0.01,
            style: SliderStyle.OutSet
          })
            .width('90%')
            .height(32)
            .trackThickness(12)
            .showTips(false)
            .borderRadius(20)
            .trackColor('transparent')
            .selectedColor('transparent')
            .linearGradient({
              angle: 90,
              colors: this.getGradientColors()
            })
            .onChange((value: number) => {
              if (this.currentPart === 'top') {
                this.topHue = value
                this.selectedTopColor = hslToRgb(this.topHue, this.topSaturation, 0.5)
              } else {
                this.bottomHue = value
                this.selectedBottomColor = hslToRgb(this.bottomHue, this.bottomSaturation, 0.5)
              }
            })
        }
        .width('100%')
        .margin({ top: 24, bottom: 24 })

        // 饱和度调节
        Column({ space: 12 }) {
          Text(`${this.currentPart === 'top' ? '上部' : '下部'}饱和度`)
            .fontSize(14)
            .opacity(0.6)
          Slider({
            value: this.currentPart === 'top' ? this.topSaturation : this.bottomSaturation,
            min: 0,
            max: 1,
            step: 0.01,
            style: SliderStyle.OutSet
          })
            .width('90%')
            .height(32)
            .trackThickness(12)
            .showTips(false)
            .borderRadius(20)
            .onChange((value: number) => {
              if (this.currentPart === 'top') {
                this.topSaturation = value
                this.selectedTopColor = hslToRgb(this.topHue, this.topSaturation, 0.5)
              } else {
                this.bottomSaturation = value
                this.selectedBottomColor = hslToRgb(this.bottomHue, this.bottomSaturation, 0.5)
              }
            })
        }
        .width('100%')
        .margin({ top: 10, bottom: 68 })
      }
      .width('100%')
      .padding(20)
    }
    .width('100%')
    .transition({ type: TransitionType.Insert, translate: { y: 100 } })
    .transition({ type: TransitionType.Delete, translate: { y: 100 } })
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        // 上半部分背景
        Column() {
          Text('点击切换到上半部分')
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor(this.selectedTopColor)
        .onClick(() => {
          this.currentPart = 'top'
        })

        // 下半部分背景
        Column() {
          Text('点击切换到下半部分')
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor(this.selectedBottomColor)
        .onClick(() => {
          this.currentPart = 'bottom'
        })
      }
      .width('100%')
      .height('100%')

      Column() {
        // 控制面板显示/隐藏按钮
        Row() {
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            Image($r('app.media.arrow_up'))
              .width(24)
              .height(24)
          }
          .width(40)
          .height(40)
          .backgroundColor('#F5F5F5')
          .onClick(() => {
            this.isPanelVisible = !this.isPanelVisible
          })
          .bindSheet($$this.isPanelVisible, this.SettingPanel(), {
            preferType: SheetType.BOTTOM,
            height: 400
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 12 })

      }
    }
    .width('100%')
    .height('100%')
  }
}