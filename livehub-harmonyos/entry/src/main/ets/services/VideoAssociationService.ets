import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { dataSharePredicates } from '@kit.ArkData';
import { Logger } from '../utils/Logger';

export class VideoAssociationService {
  static async findAssociatedVideo(context: Context, photoUri: string): Promise<string | undefined> {
    try {
      const helper = photoAccessHelper.getPhotoAccessHelper(context);
      const fetchOptions: photoAccessHelper.FetchOptions = {
        fetchColumns: [photoAccessHelper.PhotoKeys.URI, photoAccessHelper.PhotoKeys.PHOTO_SUBTYPE],
        predicates: new dataSharePredicates.DataSharePredicates(),
      };

      const fetchResult = await helper.getAssets(fetchOptions);
      if (fetchResult === undefined) {
        Logger.error('Failed to get photo assets');
        return undefined;
      }

      const photoAsset = await fetchResult.getFirstObject();
      if (photoAsset === undefined) {
        Logger.error(`Photo asset not found for URI: ${photoUri}`);
        return undefined;
      }

      const subtype = photoAsset.get(photoAccessHelper.PhotoKeys.PHOTO_SUBTYPE);
      if (subtype === photoAccessHelper.PhotoSubtype.MOVING_PHOTO) {
        try {
          const companionUri = photoAsset.get('companionAssetUri');
          if (typeof companionUri === 'string' && companionUri.length > 0) {
            Logger.info(`Found associated video via companion: ${companionUri}`);
            return companionUri;
          }
        } catch (e) {
          Logger.warn(`companionAssetUri not available: ${e}`);
        }
      }

      const baseName = photoUri.replace(/\.[^.]+$/, '');
      const videoPath = baseName + '.mp4';
      Logger.info(`Fallback video path: ${videoPath}`);
      return videoPath;
    } catch (e) {
      Logger.error(`Failed to find associated video: ${e}`);
      return undefined;
    }
  }
}
