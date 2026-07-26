import { AppColors, AppColorTokens, AppThemeId, getAppThemeColors } from '../theme/Tokens';

export type ActionButtonTone = 'primary' | 'secondary' | 'danger';

@Component
export struct ActionButton {
  @Prop label: string = '';
  @Prop tone: ActionButtonTone = 'secondary';
  @Prop buttonHeight: number = 36;
  @Prop isEnabled: boolean = true;
  @Prop theme: AppThemeId | undefined = undefined;
  onAction: () => void = () => {};

  private colors(): AppColorTokens {
    return this.theme === undefined ? AppColors : getAppThemeColors(this.theme);
  }

  private backgroundForTone(): string {
    if (this.tone === 'primary') {
      return this.colors().brand;
    }
    if (this.tone === 'danger') {
      return this.colors().dangerSurface;
    }
    return this.colors().surfaceSubtle;
  }

  private foregroundForTone(): string {
    if (this.tone === 'primary') {
      return '#FFFFFF';
    }
    if (this.tone === 'danger') {
      return this.colors().danger;
    }
    return this.colors().brandDark;
  }

  private borderForTone(): string {
    if (this.tone === 'primary') {
      return this.colors().brand;
    }
    if (this.tone === 'danger') {
      return this.colors().danger;
    }
    return this.colors().border;
  }

  build() {
    Button(this.label)
      .height(this.buttonHeight)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.foregroundForTone())
      .backgroundColor(this.backgroundForTone())
      .border({ width: 1, color: this.borderForTone() })
      .borderRadius(6)
      .enabled(this.isEnabled)
      .onClick(() => this.onAction())
  }
}
