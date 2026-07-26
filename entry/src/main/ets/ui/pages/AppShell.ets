import { AppColors } from '../theme/Tokens';
import { AppThemeId } from '../theme/Tokens';
import { HomePage } from './HomePage';
import { applyAppTheme } from '../theme/Tokens';
import { HistoryPage } from './HistoryPage';
import { FavoritesPage } from './FavoritesPage';
import { ProfilePage } from './ProfilePage';
import common from '@ohos.app.ability.common';

import { UnitConverterPage } from './UnitConverterPage';
import { ConcentrationConverterPage } from './ConcentrationConverterPage';
import { MediaPropertyPage } from './MediaPropertyPage';
import { PipeSpecLookupPage } from './PipeSpecLookupPage';
import { GasDensityPage } from './GasDensityPage';
import { SolutionPreparationPage } from './SolutionPreparationPage';
import { PhCalculatorPage } from './PhCalculatorPage';
import { PipeDiameterPage } from './PipeDiameterPage';
import { StandardDNPage } from './StandardDNPage';
import { ReynoldsNumberPage } from './ReynoldsNumberPage';
import { VelocityReferencePage } from './VelocityReferencePage';
import { PipePressureDropPage } from './PipePressureDropPage';
import { FittingResistancePage } from './FittingResistancePage';
import { GravityFlowPage } from './GravityFlowPage';
import { HydraulicGradientPage } from './HydraulicGradientPage';
import { PipeWallThicknessPage } from './PipeWallThicknessPage';
import { PipeSeriesParallelPage } from './PipeSeriesParallelPage';
import { WaterHammerPage } from './WaterHammerPage';
import { PumpPowerPage } from './PumpPowerPage';
import { PumpHeadPage } from './PumpHeadPage';
import { HeadPressurePage } from './HeadPressurePage';
import { NpshaPage } from './NpshaPage';
import { PumpAffinityPage } from './PumpAffinityPage';
import { FanPowerPage } from './FanPowerPage';
import { NpshMarginPage } from './NpshMarginPage';
import { VerticalTankPage } from './VerticalTankPage';
import { HorizontalTankPage } from './HorizontalTankPage';
import { SphericalTankPage } from './SphericalTankPage';
import { RectangularTankPage } from './RectangularTankPage';
import { TankWallThicknessPage } from './TankWallThicknessPage';
import { ControlValveCvPage } from './ControlValveCvPage';
import { ChokedFlowPage } from './ChokedFlowPage';
import { OrificeMeterPage } from './OrificeMeterPage';
import { SafetyValveReliefPage } from './SafetyValveReliefPage';
import { PrvSizingPage } from './PrvSizingPage';
import { HeatConductionPage } from './HeatConductionPage';
import { ConvectionHtPage } from './ConvectionHtPage';
import { ExchangerAreaPage } from './ExchangerAreaPage';
import { LmtdCalcPage } from './LmtdCalcPage';
import { NtuEffectivenessPage } from './NtuEffectivenessPage';
import { InsulationThicknessPage } from './InsulationThicknessPage';
import { HtCoefficientLookupPage } from './HtCoefficientLookupPage';
import { FinTubeHtPage } from './FinTubeHtPage';
import { HeatLossPage } from './HeatLossPage';
import { LmtdCorrectionPage } from './LmtdCorrectionPage';
import { RadiationHtPage } from './RadiationHtPage';
import { SaturatedSteamPage } from './SaturatedSteamPage';
import { SuperheatedSteamPage } from './SuperheatedSteamPage';
import { SteamConsumptionPage } from './SteamConsumptionPage';
import { CondensateLoadPage } from './CondensateLoadPage';
import { appStateStore, AppStateSnapshot } from '../../storage/AppStateStore';

const ROUTED_TOOL_IDS: string[] = [
  'unit-converter',
  'concentration-converter',
  'media-property-query',
  'pipe-spec-lookup',
  'gas-density',
  'solution-preparation',
  'ph-calculator',
  'pipe-diameter-calculation',
  'standard-dn-recommend',
  'reynolds-number',
  'velocity-reference',
  'pipe-pressure-drop',
  'fitting-resistance',
  'gravity-flow',
  'hydraulic-gradient',
  'pipe-wall-thickness',
  'pipe-series-parallel',
  'water-hammer',
  'pump-power',
  'pump-head',
  'head-pressure',
  'npsha',
  'pump-affinity',
  'fan-power',
  'npsh-margin',
  'vertical-tank',
  'horizontal-tank',
  'spherical-tank',
  'rectangular-tank',
  'tank-wall-thickness',
  'control-valve-cv',
  'choked-flow',
  'orifice-meter',
  'safety-valve-relief',
  'prv-sizing',
  'heat-conduction',
  'convection-ht',
  'exchanger-area',
  'lmtd-calc',
  'ntu-effectiveness',
  'insulation-thickness',
  'ht-coefficient-lookup',
  'fin-tube-ht',
  'heat-loss',
  'lmtd-correction',
  'radiation-ht',
  'saturated-steam',
  'superheated-steam',
  'steam-consumption',
  'condensate-load'
];

const AUDITED_TOOL_IDS: string[] = [
  'unit-converter',
  'concentration-converter',
  'media-property-query',
  'pipe-spec-lookup',
  'gas-density',
  'solution-preparation',
  'ph-calculator',
  'pipe-diameter-calculation',
  'standard-dn-recommend',
  'reynolds-number',
  'velocity-reference',
  'pipe-pressure-drop',
  'fitting-resistance',
  'gravity-flow',
  'hydraulic-gradient',
  'pipe-wall-thickness',
  'pipe-series-parallel',
  'water-hammer',
  'pump-power',
  'pump-head',
  'head-pressure',
  'npsha',
  'pump-affinity',
  'fan-power',
  'npsh-margin',
  'vertical-tank',
  'horizontal-tank',
  'spherical-tank',
  'rectangular-tank',
  'tank-wall-thickness',
  'control-valve-cv',
  'choked-flow',
  'orifice-meter',
  'safety-valve-relief',
  'prv-sizing',
  'heat-conduction',
  'convection-ht',
  'exchanger-area',
  'lmtd-calc',
  'ntu-effectiveness',
  'insulation-thickness',
  'ht-coefficient-lookup',
  'fin-tube-ht',
  'heat-loss',
  'lmtd-correction',
  'radiation-ht',
  'saturated-steam',
  'superheated-steam',
  'steam-consumption',
  'condensate-load'
];

const SWIPE_BACK_EDGE_WIDTH: number = 96;
const SWIPE_BACK_DISTANCE: number = 72;
const SWIPE_BACK_VERTICAL_LIMIT: number = 48;

@Component
export struct AppShell {
  @State activeToolId: string = '';
  @State appState: AppStateSnapshot = appStateStore.getSnapshot();
  @State activeTheme: AppThemeId = appStateStore.getSnapshot().theme;

  private stateSubscribed: boolean = false;
  private swipeBackStartedInEdge: boolean = false;

  aboutToAppear(): void {
    applyAppTheme(this.activeTheme);
    if (!this.stateSubscribed) {
      this.stateSubscribed = true;
      appStateStore.subscribe((snapshot: AppStateSnapshot) => {
        applyAppTheme(snapshot.theme);
        this.activeTheme = snapshot.theme;
        this.appState = snapshot;
      });
    }
  }

  private openTool(toolId: string): void {
    if (!AUDITED_TOOL_IDS.includes(toolId) || !ROUTED_TOOL_IDS.includes(toolId)) {
      return;
    }
    this.appState = appStateStore.addRecentTool(toolId);
    this.activeToolId = toolId;
  }

  private closeTool(): void {
    this.activeToolId = '';
    this.appState = appStateStore.getSnapshot();
  }

  private acceptDisclaimer(): void {
    this.appState = appStateStore.acceptDisclaimer();
  }

  private clearHistory(): void {
    this.appState = appStateStore.clearHistory();
  }

  private removeFavorite(toolId: string): void {
    this.appState = appStateStore.removeFavorite(toolId);
  }

  @Builder
  private ConsentSection(title: string, body: string) {
    Column({ space: 4 }) {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textPrimary)
      Text(body)
        .fontSize(13)
        .fontColor(AppColors.textSecondary)
        .lineHeight(20)
        .textAlign(TextAlign.Start)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
  }

  private handleSwipeBackStart(event: GestureEvent): void {
    let startedInEdge = false;
    if (event.fingerList.length > 0) {
      const localX = event.fingerList[0].localX;
      startedInEdge = localX >= 0 && localX <= SWIPE_BACK_EDGE_WIDTH;
    }
    this.swipeBackStartedInEdge = startedInEdge;
  }

  private handleSwipeBackEnd(event: GestureEvent): void {
    const movedRight = event.offsetX >= SWIPE_BACK_DISTANCE;
    const mostlyHorizontal = Math.abs(event.offsetY) <= SWIPE_BACK_VERTICAL_LIMIT;
    if (this.swipeBackStartedInEdge && movedRight && mostlyHorizontal) {
      this.swipeBackStartedInEdge = false;
      this.closeTool();
      return;
    }
    this.swipeBackStartedInEdge = false;
  }

  build() {
    if (this.activeToolId !== '') {
      Stack() {
        if (this.activeToolId === 'unit-converter') {
          UnitConverterPage({
            onBack: () => this.closeTool(),
            onStateChange: () => {
              this.appState = appStateStore.getSnapshot();
            }
          })
        } else if (this.activeToolId === 'concentration-converter') {
      ConcentrationConverterPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'media-property-query') {
      MediaPropertyPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pipe-spec-lookup') {
      PipeSpecLookupPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'gas-density') {
      GasDensityPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'solution-preparation') {
      SolutionPreparationPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'ph-calculator') {
      PhCalculatorPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pipe-diameter-calculation') {
      PipeDiameterPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'standard-dn-recommend') {
      StandardDNPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'reynolds-number') {
      ReynoldsNumberPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'velocity-reference') {
      VelocityReferencePage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pipe-pressure-drop') {
      PipePressureDropPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'fitting-resistance') {
      FittingResistancePage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'gravity-flow') {
      GravityFlowPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'hydraulic-gradient') {
      HydraulicGradientPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pipe-wall-thickness') {
      PipeWallThicknessPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pipe-series-parallel') {
      PipeSeriesParallelPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'water-hammer') {
      WaterHammerPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pump-power') {
      PumpPowerPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pump-head') {
      PumpHeadPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'head-pressure') {
      HeadPressurePage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'npsha') {
      NpshaPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pump-affinity') {
      PumpAffinityPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'fan-power') {
      FanPowerPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'npsh-margin') {
      NpshMarginPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'vertical-tank') {
      VerticalTankPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'horizontal-tank') {
      HorizontalTankPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'spherical-tank') {
      SphericalTankPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'rectangular-tank') {
      RectangularTankPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'tank-wall-thickness') {
      TankWallThicknessPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'control-valve-cv') {
      ControlValveCvPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'choked-flow') {
      ChokedFlowPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'orifice-meter') {
      OrificeMeterPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'safety-valve-relief') {
      SafetyValveReliefPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'prv-sizing') {
      PrvSizingPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'heat-conduction') {
      HeatConductionPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'convection-ht') {
      ConvectionHtPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'exchanger-area') {
      ExchangerAreaPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'lmtd-calc') {
      LmtdCalcPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'ntu-effectiveness') {
      NtuEffectivenessPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'insulation-thickness') {
      InsulationThicknessPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'ht-coefficient-lookup') {
      HtCoefficientLookupPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'fin-tube-ht') {
      FinTubeHtPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'heat-loss') {
      HeatLossPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'lmtd-correction') {
      LmtdCorrectionPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'radiation-ht') {
      RadiationHtPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'saturated-steam') {
      SaturatedSteamPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'superheated-steam') {
      SuperheatedSteamPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'steam-consumption') {
      SteamConsumptionPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'condensate-load') {
      CondensateLoadPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else {
      Blank()
    }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppColors.background)
      .priorityGesture(
        PanGesture({ fingers: 1, direction: PanDirection.Horizontal, distance: 8 })
          .onActionStart((event: GestureEvent) => {
            this.handleSwipeBackStart(event);
          })
          .onActionEnd((event: GestureEvent) => {
            this.handleSwipeBackEnd(event);
          })
          .onActionCancel(() => {
            this.swipeBackStartedInEdge = false;
          })
      )
    } else if (!this.appState.disclaimerAccepted) {
      Column() {
        Scroll() {
          Column({ space: 16 }) {
            Text('隐私政策与免责声明')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.textPrimary)
            Text('工程计算工具箱 2.0.0')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)

            Divider()
              .strokeWidth(1)
              .color(AppColors.border)

            Text('隐私政策')
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)

            this.ConsentSection('数据范围',
              '本应用仅在当前设备保存历史、收藏、最近使用和免责声明确认状态。')
            this.ConsentSection('作用与存储',
              '本地数据用于常用工具入口、历史回看和免责声明状态记忆，不会上传到云端。')
            this.ConsentSection('权限与共享',
              '当前版本不声明敏感权限，不接入登录、广告、云同步或第三方分析服务。')
            this.ConsentSection('用户控制',
              '你可以在历史、收藏和我的页面清理本地数据；数据不在设备之间同步。')

            Divider()
              .strokeWidth(1)
              .color(AppColors.border)

            Text('工程免责声明')
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)

            this.ConsentSection('工程参考',
              '计算结果仅供工程技术参考，不构成最终设计复核、设备选型或投运结论。')
            this.ConsentSection('使用边界',
              '正式设计和关键工程决策应结合规范、现场校验、设备资料和专业人员复核。')
            this.ConsentSection('用户责任',
              '使用者和所属组织应对输入数据、计算适用性、现场条件和最终工程决策负责。')
          }
          .width('100%')
          .padding(20)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)

        Row({ space: 12 }) {
          Button('暂不同意')
            .layoutWeight(1)
            .height(44)
            .fontColor(AppColors.brandDark)
            .backgroundColor(AppColors.surfaceSubtle)
            .border({ width: 1, color: AppColors.border })
            .borderRadius(8)
            .onClick(() => {
              try {
                let ctx = getContext(this) as common.UIAbilityContext;
                ctx.terminateSelf();
              } catch (e) {
                console.error('exitApp failed: ' + JSON.stringify(e));
              }
            })
          Button('同意并继续')
            .layoutWeight(1)
            .height(44)
            .fontColor('#FFFFFF')
            .backgroundColor(AppColors.brand)
            .border({ width: 1, color: AppColors.brand })
            .borderRadius(8)
            .onClick(() => {
              this.acceptDisclaimer();
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 16 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppColors.background)
    } else {
      this.renderTabs()
    }
  }

  @Builder
  private renderTabs() {
    Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          HomePage({
            recentToolIds: this.appState.recentTools,
            theme: this.activeTheme,
            activeToolId: $activeToolId
          })
        }
        .tabBar('首页')

        TabContent() {
          HistoryPage({
            records: this.appState.historyRecords,
            theme: this.activeTheme,
            activeToolId: $activeToolId
          })
        }
        .tabBar('历史')

        TabContent() {
          FavoritesPage({
            favoriteToolIds: this.appState.favoriteTools,
            theme: this.activeTheme,
            activeToolId: $activeToolId
          })
        }
        .tabBar('收藏')

        TabContent() {
          ProfilePage({
            disclaimerAccepted: this.appState.disclaimerAccepted,
            theme: this.activeTheme,
            onAcceptDisclaimer: () => {
              this.appState = appStateStore.acceptDisclaimer();
            },
            onThemeChange: (themeId) => {
              this.appState = appStateStore.setTheme(themeId);
            }
          })
        }
        .tabBar('我的')
    }
    .backgroundColor(AppColors.background)
  }
}
