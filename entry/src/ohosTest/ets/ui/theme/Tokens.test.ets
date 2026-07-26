import { describe, expect, it } from '@ohos/hypium';
import { applyAppTheme, AppColors } from '../../../../main/ets/ui/theme/Tokens';

export default function themeTokensTest() {
  describe('themeTokens', () => {
    it('applies the berry gray theme', 0, () => {
      applyAppTheme('berryGray');
      expect(AppColors.brand).assertEqual('#A51482');
      expect(AppColors.background).assertEqual('#F6F4F6');
      expect(AppColors.surfaceSubtle).assertEqual('#EFEBF0');
    });

    it('applies the night theme and restores the default theme', 0, () => {
      applyAppTheme('night');
      expect(AppColors.brand).assertEqual('#14B8A6');
      expect(AppColors.background).assertEqual('#101417');
      expect(AppColors.textPrimary).assertEqual('#F1F5F9');

      applyAppTheme('teal');
      expect(AppColors.brand).assertEqual('#0F766E');
      expect(AppColors.background).assertEqual('#F6F8FA');
    });
  });
}
