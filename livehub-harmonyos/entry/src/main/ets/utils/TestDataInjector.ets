import { common } from '@kit.AbilityKit';
import { LiveHubNative } from '../native/LiveHubNative';
import { FileService } from '../services/FileService';
import { Logger } from './Logger';
import { fileIo } from '@kit.CoreFileKit';

export class TestDataInjector {
  static async injectTestData(context: common.UIAbilityContext): Promise<string> {
    const sandboxDir = `${context.filesDir}/test_data/`;
    FileService.ensureDir(sandboxDir);

    const testFiles = [
      'huawei_dual/normal_v3.jpg',
      'huawei_dual/normal_v6_c.jpg',
      'huawei_single/image.jpg',
      'huawei_single/video.mp4',
      'static/normal.jpg',
    ];

    for (const file of testFiles) {
      try {
        const result = await LiveHubNative.getTestData(file);
        if (result.code === 0 && result.data) {
          const dir = sandboxDir + file.substring(0, file.lastIndexOf('/'));
          FileService.ensureDir(dir);
          const filePath = sandboxDir + file;
          const f = fileIo.openSync(filePath, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
          fileIo.writeSync(f.fd, result.data);
          fileIo.closeSync(f);
        }
      } catch (e) {
        Logger.warn(`Failed to inject test data: ${file}: ${e}`);
      }
    }

    Logger.info(`Test data injected to ${sandboxDir}`);
    return sandboxDir;
  }
}
