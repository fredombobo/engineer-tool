import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import UIAbility from '@ohos.app.ability.UIAbility';
import Want from '@ohos.app.ability.Want';
import hilog from '@ohos.hilog';
import window from '@ohos.window';
import { appStateStore } from '../storage/AppStateStore';

const DOMAIN = 0x0001;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'EntryAbility', 'Ability created');
    appStateStore.initialize(this.context);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'EntryAbility', `Failed to load page: ${JSON.stringify(err)}`);
        return;
      }
      hilog.info(DOMAIN, 'EntryAbility', 'Main page loaded');
    });
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'EntryAbility', 'Ability destroyed');
  }
}
