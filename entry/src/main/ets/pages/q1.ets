// import { http } from "@kit.NetworkKit"
import http from '@ohos.net.http';

class j {
  token:string = ""
  stations: any | null = null

  async init(){
    await this.getToken()

    this.stations = (await this.q()).result

    console.log(JSON.stringify(this.stations))
  }

  getToken(){
    const iiii = http.createHttp()
    return iiii.request("http://124.93.196.45:10001/dev-api/login",{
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
      console.log(JSON.stringify(a.result))
      this.token = a.result["token"]
    })

  }

  q(){
    const iiii = http.createHttp()
    return iiii.request("http://124.93.196.45:10001/dev-api/bs-home-charging-station/homestation/list",{
      method:http.RequestMethod.GET,
      header:{
        // "Content-Type":"application/json",
        "Authorization":"Bearer " + this.token
      }
    })

  }
}


export const j2 = new j()

@Entry
@Component
struct Index {
  @State message: string = 'Hello World';
  @State stations: any | null = null


  aboutToAppear(){
    j2.init().then(()=>{
      this.stations = JSON.parse(j2.stations)

      console.log("页面内",JSON.stringify(this.stations))
    })
  }

  build() {
    Column() {


      // Text(JSON.stringify(this.stations["rows"]))


      if (this.stations !== null){
        Text(JSON.stringify(this.stations["rows"][0].chargingPileAddr))

        List({ space: 20 }) {
          ForEach(this.stations["rows"], (item, index) => {
            ListItem() {
              Text(JSON.stringify(item.chargingPileAddr)) // ✅ 改2：取具体字段，不是整个对象
            }
            .margin({ left: 10, right: 10 })
          }, (item, index) => index.toString())
        }
      }


      }
    }
  }