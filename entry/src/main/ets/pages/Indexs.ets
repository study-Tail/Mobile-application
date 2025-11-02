import http from '@ohos.net.http';
import promptAction from '@ohos.promptAction';
class j{
  token:string = '';
  stations: any | null = null
  async go(){
    await this.getToken()
    this.stations = (await this.q()).result
  }
  getToken(){
    const my = http.createHttp()
    return my.request("http://124.93.196.45:10001/dev-api/login",{
      method:http.RequestMethod.POST,
      header:{
        "Content-Type":"application/json"
      },
      expectDataType:http.HttpDataType.OBJECT,
      extraData:{
        username:"16618792645",
        password:"123456"
      }
    }).then((a)=>{
      this.token = a.result["token"]
    })
  }
  q(){
    const my =http.createHttp()
    return my.request("http://124.93.196.45:10001/dev-api/bs-home-charging-station/homestation/list",{
      method:http.RequestMethod.GET,
      header:{
        "Authorization":"Bearer "+this.token
      }
    })
  }
}

export const j2 = new j()


@Entry
@Component
struct Index {
  @State stations: any | null = null;
  @State curIndex: number = 0;
  @State Pdang:boolean = false;//P档
  @State Image:boolean = true;
  @State changIn:boolean = false;//逻辑
  @State initial:number = 20;
  @State changeTimer:number= -1;

  aboutToAppear(){
    j2.go().then(()=>{
      this.stations = JSON.parse(j2.stations)
    })

    if (this.changeTimer !== -1) {
      clearInterval(this.changeTimer);
    }
  }


  Nodang(){
    promptAction.showToast({
      message: '车辆未处于P档',     // 提示内容
      duration: 2000           // 显示时长（毫秒），可选：2000 / 3500
    });
  }


  build() {
    Column() {
      Tabs({ index: this.curIndex, barPosition: BarPosition.End }) {
        TabContent() {
          this.home()
        }.tabBar(this.tabBuilder(0, '首页'))

        TabContent() {
          Text('订单界面').fontSize(30)
        }.tabBar(this.tabBuilder(1, '订单'))

        TabContent() {
          Text('个人中心界面').fontSize(25)
        }.tabBar(this.tabBuilder(2, '个人中心'))
      }
      .animationDuration(99)
      .onChange((index: number) => {
        this.curIndex = index
      })
    }
  }
  @Builder
  tabBuilder(index: number, title: string) {
    Text(title)
      .fontSize(16)
      .fontColor(this.curIndex === index ? '#ff5dacf8' : '#808080')
  }

  /**
   * 首页
   */
  @Builder
  home() {
    Column() {
      Row() {
        Text('首页')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
      }
      .justifyContent(FlexAlign.Center)
      .height(44)
      .width('100%')
      .backgroundColor('#ffffff')

      //内容
      Scroll() {
        Column() {
          //车辆图片
          this.carImage()

          //车辆信息
          this.carIn()

          //充电状态
          if (this.Pdang){
            this.condition()
          }

          //功能按钮
          this.FButton()
        }
        .padding({left:16,right:16,bottom:20})
      }
    }
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  /**
   * 车辆图片
   */
  @Builder
  carImage() {
    Column() {
      Stack() {
        Column() {
          Image( this.Image ? $r('app.media.car') : $r('app.media.carleft')).onClick(()=>{
            this.Image = ! this.Image
          })
            .margin({ bottom: 8 })
        }
        .justifyContent(FlexAlign.Center)
        .width('100%')
        .height(230)
        .backgroundColor('#f8f8f8')
        .borderRadius(12)
        .border({
          width: 2,
          color: '#ffd5d7d6',
          style: BorderStyle.Solid
        })
      }
      .margin({top:16,bottom:20})
    }
  }

  /**
   *车辆信息
   */
  @Builder
  carIn() {
    Column() {
      this.Info('车牌', '粤123456')
      this.Info('品牌', '比亚迪')
      this.Info('型号', '秦PLUS')
      this.Info('剩余里程', '45km')
    }
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .margin({bottom:20})
  }

  @Builder
  Info(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(16)
        .fontColor('#333333')
        .width(80)

      Text(value)
        .fontSize(16)
        .layoutWeight(1)
        .fontColor('#666666')
    }.height(40).width('100%').alignItems(VerticalAlign.Center)
  }

  /**
   * 中部功能按钮
   */
  @Builder
  FButton(){
      Row({space:12}){
        Button('添加充电桩').fontSize(16).fontColor('#333333').backgroundColor('#ffffff')
        Button('添加车辆').fontSize(16).fontColor('#333333').backgroundColor('#ffffff')
        Button('一键充电').fontSize(16).fontColor('#333333').backgroundColor('#ffffff').onClick(()=>{
          if (this.Pdang) {
            this.changIn = ! this.changIn
          }else {
            promptAction.showToast({
              message: '车辆未处于P档',     // 提示内容
              duration: 1000           // 显示时长（毫秒），可选：2000 / 3500
            });
          }
        })
      }.justifyContent(FlexAlign.SpaceBetween).padding({left:16,right:16}).margin({bottom:20})
    Column(){
      Button(this.Pdang ? '处于P档' : '未处于P档').fontSize(16).onClick(()=>{
        this.Pdang = ! this.Pdang
        console.log('1')
      })
    }
  }

  /**
   * 充电信息
   */
  @Builder
  condition(){
    Column({space:8}){
      Row(){
        Row(){
          Circle({width:8,height:8}).fill(this.changIn ? '#00AA5A' : '#FF9500').margin({right:6})
          Text(this.changIn ? '充电中' : '待充电')
            .fontSize(16)
            .fontColor(this.changIn ? '#00AA5A' : '#FF9500')
            .fontWeight(FontWeight.Medium)
        }
        Blank()

        Text(this.changIn ? '45KW' : '').fontSize(14).fontColor('#999999')
      }
      .width('100%')
      .height(40)
      .padding({left:16,right:16})
      .backgroundColor(this.changIn ? '#ffd6ffed' : '#fffff3e2')
      .borderRadius(8)
      .margin({bottom:16})

      Row(){
        Text('充电桩名称').fontSize(14).fontColor('#999999').width(100)
        Text('1号充电桩').fontSize(14).fontColor('#333333').layoutWeight(1)
      }.width('100%').margin({bottom:12,left:16})

      Row(){
        Text('电池电量')
          .fontSize(14)
          .fontColor("#999999")
          .width(100)

        Text(`${this.initial}%`)

        Blank()

        if (this.changIn && this.Pdang){
          Row(){
            LoadingProgress()
              .width(20)
              .height(20)
              .color('#00AA5A')
              .margin({right:4})

            Text('充电中').fontSize(12).fontColor('#00AA5A')
          }
        }
      }.width("100%").margin({bottom:12,left:16}).padding({right:30})

      if (this.changIn && this.Pdang){
        Column(){
          Row(){
            Text('充电功率').fontSize(14).fontColor('#999999').width(100)
            Text('45KW').fontSize(14).fontColor('#999999').layoutWeight(1)
          }.width('100%').margin({bottom:12,left:16})

          Row(){
            Text('充电电量').fontSize(14).fontColor('#999999').width(100)
            Text('10%').fontSize(14).fontColor('#999999').layoutWeight(1)
          }.width('100%').margin({bottom:12,left:16})

          Row(){
            Text('预计剩余时间').fontSize(14).fontColor('#999999').width(100)
            Text('2小时23分钟').fontSize(14).fontColor('#999999').layoutWeight(1)
          }.width('100%').margin({bottom:12,left:16})

        }.width('100%').margin({bottom:6})
      }

      Button(this.changIn ? '停止充电' : '开始充电')
        .backgroundColor(this.changIn ? '#fff38f8f' : '#ff57a3c8')
        .margin({bottom:16})
        .onClick(()=>{
          this.changIn = !this.changIn
          if (!this.changIn) {
            promptAction.showToast({
              message: '数据同步成功',  
              duration: 1000         
            });
          }
        })
    }
  }
  chongdian(){
    this.changeTimer = setInterval(()=>{
      if (this.initial <100) {
        this.initial +=0.5
      }
    },1000)
  }

}

