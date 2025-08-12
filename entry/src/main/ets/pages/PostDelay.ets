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


import { LiveEventBus, Lifecycle, State, Observer } from '@ohos/liveeventbus'
import prompt from '@system.prompt';
import router from '@ohos.router';

const showToast = (str: string) => {
  prompt.showToast({
    message: str,
    duration: 2000,
  });
}
const KEY_TEST_DELAY_LIFE_LONG: string = "key_test_delay_life_long";
const KEY_TEST_DELAY_LIFE: string = "key_test_delay_life";

@Entry
@Component
struct PostDelay {
  private mLifecycle: Lifecycle = new Lifecycle(State.STARTED);
  sendCount: number = 100;
  receiveCount: string = '0';
  lastClickTime: number = 0;

  aboutToAppear() {
    let observer: Observer<string> = new MyObserver(this.receiveCount);
    LiveEventBus.get<string>(KEY_TEST_DELAY_LIFE_LONG)
      .observe(this, observer);
  }

  getLifecycle(): Lifecycle {
    return this.mLifecycle
  }

  build() {
    Column({ space: 5 }) {
      Button($r('app.string.Send_a_message_after_a_delay_of_2_seconds_without_a_lifecycle')).onClick((event) => {
        this.testDelayNoLife()
      })
      Button($r('app.string.Send_a_message_after_a_delay_of_2_seconds_with_a_lifecycle')).onClick((event) => {
        this.testDelayWithLife()
      })
      Button($r('app.string.Send_multiple_messages_after_a_delay_of_2_seconds_with_a_lifecycle')).onClick((event) => {
        this.testDelayWithLifeLast()
      })
    }
    .width('100%')
    .height('100%')
  }

  testDelayNoLife() {
    LiveEventBus
      .get<string>(KEY_TEST_DELAY_LIFE)
      .postDelay("Send Msg To Observer Delay 2s", 2000);
    router.back();
  }

  testDelayWithLife() {
    LiveEventBus
      .get<string>(KEY_TEST_DELAY_LIFE)
      .postDelay("Send Msg To Observer Delay 2s", 2000, this);
    router.back();
  }

  testDelayWithLifeLast() {
    let time = new Date().getTime();
    if (time - this.lastClickTime < 2000) {
      return;
    }
    this.lastClickTime = time;
    this.receiveCount = '0'
    for (let i = 0;i < this.sendCount; i++) {
      LiveEventBus
        .get<string>(KEY_TEST_DELAY_LIFE_LONG)
        .postDelay("Send " + i + " Msg To Observer Delay 2s", 2000, this);
    }
    console.log('[LiveEventBus] PostDelay send finish')
  }
}


class MyObserver implements Observer<string> {
  private receiveCount: string;

  constructor(receiveCount: string) {
    this.receiveCount = receiveCount
  }

  onChanged(s: string) {
    console.info('[LiveEventBus] PostDelay:' + s);
    let count: number = Number(this.receiveCount);
    count++;
    this.receiveCount = count + '';
    showToast("receiveCount: " + this.receiveCount);
  }
}