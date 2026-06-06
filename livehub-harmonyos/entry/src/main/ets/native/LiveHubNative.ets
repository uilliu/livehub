import livehub_native from 'liblivehub_native.so';

export enum MotionPhotoFormat {
  UNKNOWN = 0,
  STATIC_IMAGE = 1,
  HUAWEI_SINGLE = 2,
  HUAWEI_DUAL = 3,
  GOOGLE_MOTION_PHOTO = 4,
}

export enum FileMode {
  SEPARATE = 0,
  EMBEDDED = 1,
}

export interface FormatDetectionResult {
  format: MotionPhotoFormat;
  fileMode: FileMode;
  imagePath: string;
  videoPath?: string;
  videoOffset: number;
  videoLength: number;
}

export interface NapiResult<T> {
  code: number;
  message: string;
  data?: T;
}

export class LiveHubNative {
  static detectFormat(imagePath: string, videoPath?: string): Promise<NapiResult<FormatDetectionResult>> {
    return livehub_native.detectFormat(imagePath, videoPath ?? '');
  }

  static convertTo(detection: FormatDetectionResult, outputFormat: string, outputPath: string): Promise<NapiResult<string>> {
    return livehub_native.convertTo(detection, outputFormat, outputPath);
  }

  static getTestData(name: string): Promise<NapiResult<ArrayBuffer>> {
    return livehub_native.getTestData(name);
  }
}
