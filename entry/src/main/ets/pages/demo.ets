/*
 * Copyright (C) 2022 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */


import { LiveEventBus, Observer } from '@ohos/liveeventbus'
import { Lifecycle } from '@ohos/liveeventbus'
import { State } from '@ohos/liveeventbus'
import router from '@ohos.router';
import prompt from '@system.prompt';


const showToast = (str: string) => {
  console.log('showToast:' + str)
  try {
    prompt.showToast({
      message: str,
      duration: 2000,
    });
  } catch (err) {
    console.log('showToast err:' + err)
  }

}


const observer: Observer<string> = {
  onChanged(s: string) {
    showToast(s)
  }
};

const observerInApp: Observer<string> = {
  onChanged(s: string) {
    showToast(s)
  }
};

function startService() {
  LiveEventBus.get<string>(KEY_TEST_BROADCAST)
    .observeForever(observer);
  LiveEventBus
    .get<string>(KEY_TEST_BROADCAST_IN_APP)
    .observeForever(observerInApp);
  LiveEventBus
    .get<string>(KEY_TEST_BROADCAST_GLOBAL)
    .observeForever(observer);
}

function destroyService() {
  LiveEventBus
    .get<string>(KEY_TEST_BROADCAST)
    .removeObserver(observer);
  LiveEventBus
    .get<string>(KEY_TEST_BROADCAST_IN_APP)
    .removeObserver(observerInApp);
  LiveEventBus
    .get<string>(KEY_TEST_BROADCAST_GLOBAL)
    .removeObserver(observer);
}

const KEY_TEST_OBSERVE = "key_test_observe";
const KEY_TEST_OBSERVE_FOREVER = "key_test_observe_forever";
const KEY_TEST_STICKY = "key_test_sticky";
const KEY_TEST_MULTI_THREAD_POST = "key_test_multi_thread_post";
const KEY_TEST_CLOSE_ALL_PAGE = "key_test_close_all_page";
const KEY_TEST_ACTIVE_LEVEL = "key_test_active_level";
const KEY_TEST_ACTIVE_LEVEL_SINGLE = "key_test_active_level_single";
const KEY_TEST_BROADCAST = "key_test_broadcast";
const KEY_TEST_BROADCAST_IN_APP = "key_test_broadcast_in_app";
const KEY_TEST_BROADCAST_GLOBAL = "key_test_broadcast_global";
const KEY_TEST_DELAY_LIFE = "key_test_delay_life";


@Entry
@Component
struct Demo {
  private mLifecycle: Lifecycle = new Lifecycle(State.STARTED);
  scroller: Scroller = new Scroller()
  sendCount: number = 0;
  receiveCount: number = 0;
  randomKey: string = "";
  observer: Observer<string> = {
    onChanged(s: string) {
      showToast(s);
    }
  };

  aboutToAppear() {
    LiveEventBus
      .get<string>(KEY_TEST_OBSERVE)
      .observe(this, this.observer);
    LiveEventBus
      .get<string>(KEY_TEST_OBSERVE_FOREVER)
      .observeForever(this.observer);
    let observerCloseAllPage: Observer<boolean> = {
      onChanged(b: boolean) {
        if (b) {
          console.log('action ---> close all')
          router.clear()
          router.back()
        }
      }
    };
    LiveEventBus
      .get<boolean>(KEY_TEST_CLOSE_ALL_PAGE)
      .observe(this, observerCloseAllPage);
    let observerMultiThreadPost: Observer<string> = {
      onChanged(s: string) {
        this.receiveCount++;
      }
    };
    LiveEventBus
      .get<string>(KEY_TEST_MULTI_THREAD_POST)
      .observe(this, observerMultiThreadPost);
    let observerActiveLevel: Observer<string> = {
      onChanged(s: string) {
        showToast("Receive message: " + s);
      }
    };
    LiveEventBus
      .get<string>(KEY_TEST_ACTIVE_LEVEL)
      .observe(this, observerActiveLevel);
    let observerActiveLevelSingle: Observer<string> = {
      onChanged(s: string) {
        showToast("Receive message: " + s);
      }
    };
    LiveEventBus
      .get<string>(KEY_TEST_ACTIVE_LEVEL_SINGLE)
      .observe(this, observerActiveLevelSingle);
    let observerDelayLife: Observer<string> = {
      onChanged(s: string) {
        showToast("Receive message: " + s);
      }
    };
    LiveEventBus
      .get<string>(KEY_TEST_DELAY_LIFE)
      .observe(this, observerDelayLife);
    let observerDemoEvent: Observer<string> = {
      onChanged(demoEvent) {
        console.log('DemoEvent:' + JSON.stringify(demoEvent))
        let event: DemoEvent = JSON.parse(demoEvent)
        showToast("Receive message: " + event.content);
      }
    };
    
    LiveEventBus.get<string>('DemoEvent')
      .observe(this, observerDemoEvent);

    startService()
  }

  aboutToDisappear() {
    destroyService()
    this.mLifecycle.markState(State.DESTROYED)
  }

  getLifecycle(): Lifecycle {
    return this.mLifecycle
  }

  build() {
    Column({ space: 10 }) {
      Text('LiveEventBus Demo')
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
      Scroll() {
        Flex({ wrap: FlexWrap.Wrap}) {
          Button($r('app.string.Send_a_message')).onClick(event => {
            this.sendMsgByPostValue()
          })
          Button($r('app.string.Send_a_message_to_a_subscriber_registered_with_observeForever')).onClick(event => {
            this.sendMsgToForeverObserver()
          })
          Button($r('app.string.Unregister_observeForever')).onClick(event => {
            this.cancelForeverObserver()
          })
          Button($r('app.string.Reregister_observeForever')).onClick(event => {
            this.registerForeverObserver()
          })
          Button($r('app.string.Start_a_new_ability_to_test_close_all')).onClick(event => {
            this.startNewAbility()
          })
          Button($r('app.string.Close_all_abilities')).onClick(event => {
            this.closeAll()
          })
          Button($r('app.string.Send_a_message_to_Sticky_Receiver')).onClick(event => {
            this.sendMsgToStickyReceiver()
          })
          Button($r('app.string.Start_Sticky_Ability_Test_Sticky')).onClick(event => {
            this.startStickyAbility()
          })
          Button($r('app.string.Test_the_issue_of_PostValue_losing_messages')).onClick(event => {
            this.postValueCountTest()
          })
          Button($r('app.string.Test_the_issue_of_dynamically_registering_an_observer')).onClick(event => {
            this.testMessageSetBefore()
          })
          Button($r('app.string.Send_a_message_to_the_previously_dynamically_registered_observer')).onClick(event => {
            this.sendMessageSetBefore()
          })
          Button($r('app.string.Test_the_active_level_of_the_observer')).onClick(event => {
            this.testObserverAbilityLevel()
          })
          Button($r('app.string.Test_cross_process_message_sending')).onClick(event => {
            this.testBroadcast()
          })
          Button($r('app.string.Test_deferred_sending_with_lifecycle')).onClick(event => {
            this.testDelayLife()
          })
          Button($r('app.string.Send_an_in_app_broadcast')).onClick(event => {
            this.testBroadcastInApp()
          })
          Button($r('app.string.Send_a_global_broadcast')).onClick(event => {
            this.testBroadcastGlobal()
          })
          Button($r('app.string.Cancel_an_in_app_broadcast')).onClick(event => {
            this.testUnsubscribeInApp()
          })
          Button($r('app.string.Send_a_demo_event')).onClick(event => {
            this.sendDemoEvent()
          })
        }.width('100%')
        .margin({ bottom: 150 })

      }
      .scrollable(ScrollDirection.Vertical).scrollBar(BarState.On)
      .scrollBarColor(Color.Gray).scrollBarWidth(30)
    }

  }

  sendMsgByPostValue() {
    console.log('click sendMsgByPostValue')

    LiveEventBus.get<string>(KEY_TEST_OBSERVE)
      .post("Message By PostValue: " + nextInt(100));
  }

  sendMsgToForeverObserver() {
    LiveEventBus.get<string>(KEY_TEST_OBSERVE_FOREVER)
      .post("Message To ForeverObserver: " + nextInt(100));
  }

  registerForeverObserver() {
    LiveEventBus
      .get<string>(KEY_TEST_OBSERVE_FOREVER)
      .observeForever(this.observer);
  }

  cancelForeverObserver() {
    LiveEventBus.get<string>(KEY_TEST_OBSERVE_FOREVER)
      .removeObserver(this.observer);
  }

  startNewAbility() {
    router.pushUrl({
      url: 'pages/demo',
      params: {},
    });
  }

  closeAll() {
    LiveEventBus.get<boolean>(KEY_TEST_CLOSE_ALL_PAGE).post(true);
  }

  sendMsgToStickyReceiver() {
    LiveEventBus.get<string>(KEY_TEST_STICKY)
      .post("Message Sticky: " + nextInt(100));
  }

  startStickyAbility() {
    router.pushUrl({ url: 'pages/Sticky' });
  }

  postValueCountTest() {
    this.sendCount = 1000;
    this.receiveCount = 0;
    for (let i = 0; i < this.sendCount; i++) {
      LiveEventBus.get<string>(KEY_TEST_MULTI_THREAD_POST).post("test_data");
    }

    setTimeout(() => {
      showToast("sendCount: " + this.sendCount + " | receiveCount: " + this.receiveCount)
    }, 1000)
  }

  testMessageSetBefore() {
    //先动态生成一个key
    this.randomKey = "key_random_" + nextInt(100);
    //然后发出一个消息
    LiveEventBus.get<string>(this.randomKey).post("msg set before");
    //然后订阅这个消息
    LiveEventBus
      .get<string>(this.randomKey)
      .observe(this, this.observer);
  }

  sendMessageSetBefore() {
    LiveEventBus.get<string>(this.randomKey).post("msg set after");
  }

  testObserverAbilityLevel() {
    router.pushUrl({ url: 'pages/ObserverAbilityLevel' });
  }

  testBroadcast() {
    LiveEventBus
      .get<string>(KEY_TEST_BROADCAST)
      .postAcrossApp("broadcast msg");
  }

  testDelayLife() {
    router.pushUrl({
      url: 'pages/PostDelay',
      params: {},
    });
  }

  testBroadcastInApp() {
    LiveEventBus
      .get<string>(KEY_TEST_BROADCAST_IN_APP)
      .broadcast("broadcast msg in app");
  }

  testUnsubscribeInApp() {
    LiveEventBus
      .get<string>(KEY_TEST_BROADCAST_IN_APP)
      .unsubscribe(observerInApp);
  }

  testBroadcastGlobal() {
    LiveEventBus
      .get<string>(KEY_TEST_BROADCAST_GLOBAL)
      .postAcrossApp("broadcast msg global");
  }

  sendDemoEvent() {
    LiveEventBus
      .get<string>('DemoEvent')
      .post(JSON.stringify(new DemoEvent("Hello world")));
  }
}

class DemoEvent {
  content: string

  constructor(content: string) {
    this.content = content
  }
}

const nextInt = (num: number): number => {
  return getRandomNumInt(0, num)
}
const getRandomNumInt = (min: number, max: number): number => {
  let Range = max - min;
  let Rand = Math.random(); //获取[0-1）的随机数
  return (min + Math.round(Rand * Range)); //放大取整
}
