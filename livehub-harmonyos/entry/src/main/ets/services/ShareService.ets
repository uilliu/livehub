import { common, Want } from '@kit.AbilityKit';
import { Logger } from '../utils/Logger';

export class ShareService {
  static async shareFile(context: common.UIAbilityContext, filePath: string): Promise<void> {
    try {
      const want: Want = {
        action: 'ohos.want.action.send',
        type: 'image/jpeg',
        parameters: {
          'ohos.extra.param.key.streamUri': filePath,
        } as Record<string, Object>,
      };
      await context.startAbility(want);
      Logger.info(`Shared file: ${filePath}`);
    } catch (e) {
      Logger.error(`Share failed: ${e}`);
    }
  }

  static async shareFiles(context: common.UIAbilityContext, filePaths: string[]): Promise<void> {
    for (const path of filePaths) {
      await ShareService.shareFile(context, path);
    }
  }
}
