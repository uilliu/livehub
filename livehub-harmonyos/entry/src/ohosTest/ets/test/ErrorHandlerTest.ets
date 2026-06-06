import { describe, it, expect } from '@ohos/hypium';
import { ErrorHandler, HandlingStrategy } from '../../../../main/ets/utils/ErrorHandler';

export default class ErrorHandlerTest {
  static tests() {
    describe('ErrorHandler', () => {
      it('getStrategy_shouldReturnSkip_forCode1001', 0, () => {
        expect(ErrorHandler.getStrategy(1001)).assertEqual(HandlingStrategy.SKIP);
      });

      it('getStrategy_shouldReturnSkip_forCode2003', 0, () => {
        expect(ErrorHandler.getStrategy(2003)).assertEqual(HandlingStrategy.SKIP);
      });

      it('getStrategy_shouldReturnRetryOnce_forCode3002', 0, () => {
        expect(ErrorHandler.getStrategy(3002)).assertEqual(HandlingStrategy.RETRY_ONCE);
      });

      it('getStrategy_shouldReturnRetryOnce_forCode3001', 0, () => {
        expect(ErrorHandler.getStrategy(3001)).assertEqual(HandlingStrategy.RETRY_ONCE);
      });

      it('getStrategy_shouldReturnAbort_forCode4001', 0, () => {
        expect(ErrorHandler.getStrategy(4001)).assertEqual(HandlingStrategy.ABORT);
      });

      it('getStrategy_shouldReturnAbort_forCode1007', 0, () => {
        expect(ErrorHandler.getStrategy(1007)).assertEqual(HandlingStrategy.ABORT);
      });

      it('getStrategy_shouldReturnDefaultSkip_forUnknownCode', 0, () => {
        expect(ErrorHandler.getStrategy(9999)).assertEqual(HandlingStrategy.SKIP);
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode1001', 0, () => {
        expect(ErrorHandler.getUserMessage(1001)).assertEqual('文件不存在');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode1005', 0, () => {
        expect(ErrorHandler.getUserMessage(1005)).assertEqual('没有文件访问权限');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode2003', 0, () => {
        expect(ErrorHandler.getUserMessage(2003)).assertEqual('该照片不是动态照片');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode2002', 0, () => {
        expect(ErrorHandler.getUserMessage(2002)).assertEqual('无法识别该动态照片格式');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode3002', 0, () => {
        expect(ErrorHandler.getUserMessage(3002)).assertEqual('转换失败');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode4001', 0, () => {
        expect(ErrorHandler.getUserMessage(4001)).assertEqual('内存不足，请减少照片数量');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode1007', 0, () => {
        expect(ErrorHandler.getUserMessage(1007)).assertEqual('存储空间不足');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode6001', 0, () => {
        expect(ErrorHandler.getUserMessage(6001)).assertEqual('相册访问权限已失效');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode6002', 0, () => {
        expect(ErrorHandler.getUserMessage(6002)).assertEqual('任务暂停，已保存进度');
      });

      it('getUserMessage_shouldReturnCorrectMessage_forCode6003', 0, () => {
        expect(ErrorHandler.getUserMessage(6003)).assertEqual('目标应用无法接收此文件');
      });

      it('getUserMessage_shouldReturnDefault_forUnknownCode', 0, () => {
        expect(ErrorHandler.getUserMessage(9999)).assertEqual('未知错误');
      });
    });
  }
}
