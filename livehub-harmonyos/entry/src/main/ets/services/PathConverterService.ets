import { common } from '@kit.AbilityKit';
import { Logger } from '../utils/Logger';

export class PathConverterService {
  static photoAssetUriToSandboxPath(context: common.UIAbilityContext, uri: string, displayName: string): string {
    const dir = context.filesDir;
    return `${dir}/${displayName}`;
  }

  static getOutputDir(context: common.UIAbilityContext): string {
    const dir = `${context.filesDir}/livehub_output`;
    return dir;
  }
}
