import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { HabitRepository } from '../data/HabitRepository';

const DOMAIN = 0x0001;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (e) {
      hilog.warn(DOMAIN, 'LumiStreak', 'setColorMode warning: %{public}s', JSON.stringify(e));
    }
    const isDark = this.context.config.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
    AppStorage.setOrCreate('systemIsDark', isDark);
    hilog.info(DOMAIN, 'LumiStreak', 'EntryAbility onCreate');
  }

  onConfigurationUpdate(newConfig: Configuration): void {
    const isDark = newConfig.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
    AppStorage.setOrCreate('systemIsDark', isDark);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    HabitRepository.getInstance().init(this.context).then(() => {
      windowStage.loadContent('pages/Index', (err) => {
        if (err.code) {
          hilog.error(DOMAIN, 'LumiStreak', 'loadContent failed: %{public}s', JSON.stringify(err));
          return;
        }
        hilog.info(DOMAIN, 'LumiStreak', 'LumiStreak loaded successfully.');
      });
    }).catch((err: Error) => {
      hilog.error(DOMAIN, 'LumiStreak', 'Repository init error: %{public}s', err.message);
      windowStage.loadContent('pages/Index');
    });
  }
}
