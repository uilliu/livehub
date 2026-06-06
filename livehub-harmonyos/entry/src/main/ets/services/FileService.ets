import { fileIo } from '@kit.CoreFileKit';
import { Logger } from '../utils/Logger';

export class FileService {
  static async copyToSandbox(srcUri: string, destPath: string): Promise<void> {
    const srcFile = fileIo.openSync(srcUri, fileIo.OpenMode.READ_ONLY);
    const destFile = fileIo.openSync(destPath, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
    const buf = new ArrayBuffer(4096);
    let readLen = fileIo.readSync(srcFile.fd, buf);
    while (readLen > 0) {
      fileIo.writeSync(destFile.fd, buf, { length: readLen });
      readLen = fileIo.readSync(srcFile.fd, buf);
    }
    fileIo.closeSync(srcFile);
    fileIo.closeSync(destFile);
    Logger.info(`Copied ${srcUri} to ${destPath}`);
  }

  static ensureDir(dirPath: string): void {
    if (!fileIo.accessSync(dirPath)) {
      fileIo.mkdirSync(dirPath, true);
    }
  }

  static cleanupDir(dirPath: string): void {
    if (fileIo.accessSync(dirPath)) {
      fileIo.rmdirSync(dirPath);
    }
  }
}
