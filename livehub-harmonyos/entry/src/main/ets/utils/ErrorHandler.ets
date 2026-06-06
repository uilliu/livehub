export enum HandlingStrategy {
  SKIP,
  RETRY_ONCE,
  ABORT,
}

export class ErrorHandler {
  private static USER_MESSAGES: Map<number, string> = new Map([
    [1001, '文件不存在'],
    [1005, '没有文件访问权限'],
    [2003, '该照片不是动态照片'],
    [2002, '无法识别该动态照片格式'],
    [3002, '转换失败'],
    [4001, '内存不足，请减少照片数量'],
    [1007, '存储空间不足'],
    [6001, '相册访问权限已失效'],
    [6002, '任务暂停，已保存进度'],
    [6003, '目标应用无法接收此文件'],
  ]);

  private static STRATEGY: Map<number, HandlingStrategy> = new Map([
    [1001, HandlingStrategy.SKIP],
    [2003, HandlingStrategy.SKIP],
    [3002, HandlingStrategy.RETRY_ONCE],
    [3001, HandlingStrategy.RETRY_ONCE],
    [4001, HandlingStrategy.ABORT],
    [1007, HandlingStrategy.ABORT],
  ]);

  static getUserMessage(code: number): string {
    return ErrorHandler.USER_MESSAGES.get(code) ?? '未知错误';
  }

  static getStrategy(code: number): HandlingStrategy {
    return ErrorHandler.STRATEGY.get(code) ?? HandlingStrategy.SKIP;
  }
}
