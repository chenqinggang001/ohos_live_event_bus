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


import { LiveEventBus, Lifecycle, MState, Observer, LifecycleOwner } from '@ohos/liveeventbus'


const KEY_TEST_STICKY = "key_test_sticky";

@Entry
@Component
struct Sticky {
  private mLifecycle: Lifecycle = new Lifecycle(MState.STARTED);
  @State sticky1: MyStickyOne = new MyStickyOne();
  @State sticky2: MyStickyTwo = new MyStickyTwo();

  aboutToAppear() {
    console.log(getContext().resourceManager.getStringByNameSync('Sticky_page_initialization'))

    let lifecycleOwner: LifecycleOwner = new MyLifecycleOwner(this.mLifecycle);
    LiveEventBus
      .get<string>(KEY_TEST_STICKY)
      .observeSticky(lifecycleOwner, this.sticky1);
    LiveEventBus
      .get<string>(KEY_TEST_STICKY)
      .observeStickyForever(this.sticky2);
  }

  aboutToDisappear() {
    this.mLifecycle.markState(MState.DESTROYED)
  }

  build() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Start }) {
      Text('Sticky Test Demo')
        .fontSize(50)
        .fontWeight(FontWeight.Bold)
      Text(this.sticky1.sticky1)
        .fontSize(30)
      Text(this.sticky2.sticky2)
        .fontSize(30)
    }
    .width('100%')
    .height('100%')
  }
}


class MyLifecycleOwner implements LifecycleOwner {
  private mLifecycle: Lifecycle;

  constructor(mLifecycle: Lifecycle) {
    this.mLifecycle = mLifecycle;
  }

  getLifecycle(): Lifecycle {
    return this.mLifecycle;
  }
}

@Observed
class MyStickyOne implements Observer<string> {
  sticky1: string = '';

  onChanged(s: string) {
    console.log('sticky onChange2:' + s);
    this.sticky1 = getContext().resourceManager.getStringByNameSync('Message_received_by_the_observer_registered_with_observeSticky') + s;
  }
}

@Observed
class MyStickyTwo implements Observer<string> {
  sticky2: string = '';

  onChanged(s: string) {
    console.log('sticky onChange:' + s);
    this.sticky2 = getContext().resourceManager.getStringByNameSync('Message_received_by_the_observer_registered_with_observeStickyForever') + s;
  }
}