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


import { LiveEventBus } from '@ohos/liveeventbus'

const KEY_TEST_ACTIVE_LEVEL_SINGLE: string = "key_test_active_level_single";
const KEY_TEST_ACTIVE_LEVEL: string = "key_test_active_level";

@Entry
@Component
struct ObserverAbilityLevel {
  aboutToAppear() {
    LiveEventBus.getObservableConfig(KEY_TEST_ACTIVE_LEVEL_SINGLE)
      .lifecycleObserverAlwaysActive(false);
  }

  build() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center }) {
      Text($r('app.string.Test_the_active_level_of_the_observer'))
        .fontSize(50)
        .fontWeight(FontWeight.Bold)
      Button($r('app.string.Send_a_message_to_a_stopped_ability')).onClick((event) => {
        this.sendMsgToPrevent()
      })
      Button($r('app.string.Send_a_message_to_a_stopped_ability')).onClick((event) => {
        this.sendMsgToPreventSingle()
      })
    }
    .width('100%')
    .height('100%')
  }

  public sendMsgToPrevent() {
    LiveEventBus
      .get<string>(KEY_TEST_ACTIVE_LEVEL)
      .post("Send Msg To Observer Stopped");
  }

  public sendMsgToPreventSingle() {
    LiveEventBus
      .get<string>(KEY_TEST_ACTIVE_LEVEL_SINGLE)
      .post("Send Msg To Observer Stopped");
  }
}
