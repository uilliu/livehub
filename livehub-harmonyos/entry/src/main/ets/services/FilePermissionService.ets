import { abilityAccessCtrl, bundleManager, Permissions } from '@kit.AbilityKit';
import { Logger } from '../utils/Logger';

const REQUIRED_PERMISSIONS: Permissions[] = [
  'ohos.permission.READ_IMAGEVIDEO',
  'ohos.permission.WRITE_IMAGEVIDEO',
];

export class FilePermissionService {
  static async checkAndRequestPermissions(context: Context): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT);
      const tokenId: number = bundleInfo.appInfo.accessTokenId;

      for (const permission of REQUIRED_PERMISSIONS) {
        const grantStatus = await atManager.checkAccessToken(tokenId, permission);
        if (grantStatus !== abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
          const result = await atManager.requestPermissionsFromUser(context, [permission]);
          if (result.authResults[0] !== 0) {
            Logger.error(`Permission denied: ${permission}`);
            return false;
          }
        }
      }

      Logger.info('All permissions granted');
      return true;
    } catch (e) {
      Logger.error(`Permission check failed: ${e}`);
      return false;
    }
  }

  static async hasReadPermission(context: Context): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT);
      const tokenId: number = bundleInfo.appInfo.accessTokenId;
      const grantStatus = await atManager.checkAccessToken(tokenId, 'ohos.permission.READ_IMAGEVIDEO');
      return grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (e) {
      Logger.error(`Read permission check failed: ${e}`);
      return false;
    }
  }
}
