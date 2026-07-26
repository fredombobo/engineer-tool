import { UIContext } from '@ohos.arkui.UIContext';
import promptAction from '@ohos.promptAction';

/**
 * Presents a consistent confirmation before clearing locally persisted user data.
 */
export function confirmDestructiveAction(
  uiContext: UIContext,
  title: string,
  message: string,
  onConfirm: () => void
): void {
  uiContext.getPromptAction().showDialog({
    title: title,
    message: message,
    buttons: [
      { text: '取消', color: '#526174' },
      { text: '确认清空', color: '#C53535' }
    ]
  }).then((response: promptAction.ShowDialogSuccessResponse): void => {
    if (response.index === 1) {
      onConfirm();
    }
  }).catch((): void => {});
}
