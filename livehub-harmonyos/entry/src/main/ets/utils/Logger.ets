import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0001;
const TAG = 'LiveHub';

export class Logger {
  static info(msg: string): void {
    hilog.info(DOMAIN, TAG, msg);
  }
  static warn(msg: string): void {
    hilog.warn(DOMAIN, TAG, msg);
  }
  static error(msg: string): void {
    hilog.error(DOMAIN, TAG, msg);
  }
  static debug(msg: string): void {
    hilog.debug(DOMAIN, TAG, msg);
  }
}
