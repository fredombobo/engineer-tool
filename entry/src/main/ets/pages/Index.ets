import { AppShell } from '../ui/pages/AppShell';

@Entry
@Component
struct Index {
  build() {
    Column() {
      AppShell()
    }
    .width('100%')
    .height('100%')
  }
}
