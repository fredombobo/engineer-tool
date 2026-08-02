import { AppColors } from '../theme/Tokens';
import { AppThemeId, getAppThemeColors } from '../theme/Tokens';
import { HomePage } from './HomePage';
import { applyAppTheme } from '../theme/Tokens';
import { HistoryPage } from './HistoryPage';
import { FavoritesPage } from './FavoritesPage';
import { ProfilePage } from './ProfilePage';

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
import { GasReducerPressureDropPage } from './GasReducerPressureDropPage';
import { FittingResistancePage } from './FittingResistancePage';
import { GravityFlowPage } from './GravityFlowPage';
import { HydraulicGradientPage } from './HydraulicGradientPage';
import { PipeWallThicknessPage } from './PipeWallThicknessPage';
import { PipeThermalExpansionPage } from './PipeThermalExpansionPage';
import { PipeSeriesParallelPage } from './PipeSeriesParallelPage';
import { WaterHammerPage } from './WaterHammerPage';
import { CompressedAirReceiverPage } from './CompressedAirReceiverPage';
import { PumpPowerPage } from './PumpPowerPage';
import { PumpHeadPage } from './PumpHeadPage';
import { HeadPressurePage } from './HeadPressurePage';
import { NpshaPage } from './NpshaPage';
import { PumpAffinityPage } from './PumpAffinityPage';
import { FanPowerPage } from './FanPowerPage';
import { NpshMarginPage } from './NpshMarginPage';
import { PumpSystemCurvePage } from './PumpSystemCurvePage';
import { ThreePhasePowerPage } from './ThreePhasePowerPage';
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
import { HumidAirPropertiesPage } from './HumidAirPropertiesPage';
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
  'gas-reducer-pressure-drop',
  'fitting-resistance',
  'gravity-flow',
  'hydraulic-gradient',
  'pipe-wall-thickness',
  'pipe-thermal-expansion',
  'pipe-series-parallel',
  'water-hammer',
  'compressed-air-receiver',
  'pump-power',
  'pump-head',
  'head-pressure',
  'npsha',
  'pump-affinity',
  'fan-power',
  'npsh-margin',
  'pump-system-curve',
  'three-phase-power',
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
  'humid-air-properties',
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
  'gas-reducer-pressure-drop',
  'fitting-resistance',
  'gravity-flow',
  'hydraulic-gradient',
  'pipe-wall-thickness',
  'pipe-thermal-expansion',
  'pipe-series-parallel',
  'water-hammer',
  'compressed-air-receiver',
  'pump-power',
  'pump-head',
  'head-pressure',
  'npsha',
  'pump-affinity',
  'fan-power',
  'npsh-margin',
  'pump-system-curve',
  'three-phase-power',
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
  'humid-air-properties',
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

  private clearHistory(): void {
    this.appState = appStateStore.clearHistory();
  }

  private removeFavorite(toolId: string): void {
    this.appState = appStateStore.removeFavorite(toolId);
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
    } else if (this.activeToolId === 'gas-reducer-pressure-drop') {
      GasReducerPressureDropPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pipe-thermal-expansion') {
      PipeThermalExpansionPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'compressed-air-receiver') {
      CompressedAirReceiverPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'pump-system-curve') {
      PumpSystemCurvePage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'three-phase-power') {
      ThreePhasePowerPage({
        onBack: () => this.closeTool(),
        onStateChange: () => {
          this.appState = appStateStore.getSnapshot();
        }
      })
    } else if (this.activeToolId === 'humid-air-properties') {
      HumidAirPropertiesPage({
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
        .tabBar(SubTabBarStyle.of('首页').labelStyle({
          selectedColor: getAppThemeColors(this.activeTheme).brand,
          unselectedColor: getAppThemeColors(this.activeTheme).textSecondary
        }))

        TabContent() {
          HistoryPage({
            records: this.appState.historyRecords,
            theme: this.activeTheme,
            activeToolId: $activeToolId
          })
        }
        .tabBar(SubTabBarStyle.of('历史').labelStyle({
          selectedColor: getAppThemeColors(this.activeTheme).brand,
          unselectedColor: getAppThemeColors(this.activeTheme).textSecondary
        }))

        TabContent() {
          FavoritesPage({
            favoriteToolIds: this.appState.favoriteTools,
            theme: this.activeTheme,
            activeToolId: $activeToolId
          })
        }
        .tabBar(SubTabBarStyle.of('收藏').labelStyle({
          selectedColor: getAppThemeColors(this.activeTheme).brand,
          unselectedColor: getAppThemeColors(this.activeTheme).textSecondary
        }))

        TabContent() {
          ProfilePage({
            theme: this.activeTheme,
            onThemeChange: (themeId) => {
              this.appState = appStateStore.setTheme(themeId);
            }
          })
        }
        .tabBar(SubTabBarStyle.of('我的').labelStyle({
          selectedColor: getAppThemeColors(this.activeTheme).brand,
          unselectedColor: getAppThemeColors(this.activeTheme).textSecondary
        }))
    }
    .backgroundColor(AppColors.background)
    .barBackgroundColor(getAppThemeColors(this.activeTheme).surface)
  }
}
