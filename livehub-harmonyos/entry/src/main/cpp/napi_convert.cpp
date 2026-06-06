#include <napi/native_api.h>
#include <hilog/log.h>
#include "livehub/converter.h"
#include "livehub/detector.h"

static constexpr const char* TAG = "LiveHub";

napi_value CreateErrorResult(napi_env env, int32_t code, const std::string& message);
napi_value CreateSuccessResult(napi_env env, napi_value data);

napi_value ConvertTo(napi_env env, napi_callback_info info) {
    size_t argc = 3;
    napi_value args[3];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    livehub::FormatDetectionResult detection;

    napi_value format_val;
    napi_get_named_property(env, args[0], "format", &format_val);
    int32_t format_int;
    napi_get_value_int32(env, format_val, &format_int);
    detection.format = static_cast<livehub::MotionPhotoFormat>(format_int);

    napi_value mode_val;
    napi_get_named_property(env, args[0], "fileMode", &mode_val);
    int32_t mode_int;
    napi_get_value_int32(env, mode_val, &mode_int);
    detection.file_mode = static_cast<livehub::FileMode>(mode_int);

    size_t len = 0;
    napi_value img_val;
    napi_get_named_property(env, args[0], "imagePath", &img_val);
    napi_get_value_string_utf8(env, img_val, nullptr, 0, &len);
    detection.image_path.resize(len);
    napi_get_value_string_utf8(env, img_val, &detection.image_path[0], len + 1, &len);

    napi_value vid_prop;
    napi_get_named_property(env, args[0], "videoPath", &vid_prop);
    napi_valuetype vid_type;
    napi_typeof(env, vid_prop, &vid_type);
    if (vid_type == napi_string) {
        size_t vlen = 0;
        napi_get_value_string_utf8(env, vid_prop, nullptr, 0, &vlen);
        detection.video_path.resize(vlen);
        napi_get_value_string_utf8(env, vid_prop, &detection.video_path[0], vlen + 1, &vlen);
    }

    napi_value offset_val;
    napi_get_named_property(env, args[0], "videoOffset", &offset_val);
    napi_get_value_int64(env, offset_val, &detection.video_offset);

    napi_value length_val;
    napi_get_named_property(env, args[0], "videoLength", &length_val);
    napi_get_value_int64(env, length_val, &detection.video_length);

    size_t olen = 0;
    napi_get_value_string_utf8(env, args[2], nullptr, 0, &olen);
    std::string outputPath(olen, '\0');
    napi_get_value_string_utf8(env, args[2], &outputPath[0], olen + 1, &olen);

    try {
        auto result = livehub::convertToGoogleMotionPhoto(detection, outputPath);
        if (result != livehub::SUCCESS) {
            OH_LOG_ERROR(LOG_APP, "LiveHub: convertTo failed: %{public}d", result);
            return CreateErrorResult(env, result, "Conversion failed");
        }

        napi_value data;
        napi_create_string_utf8(env, outputPath.c_str(), outputPath.size(), &data);
        return CreateSuccessResult(env, data);

    } catch (const livehub::Error& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Error %{public}d: %{public}s", e.code(), e.what());
        return CreateErrorResult(env, e.code(), e.what());
    } catch (const std::exception& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: std::exception: %{public}s", e.what());
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, e.what());
    } catch (...) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Unknown error in ConvertTo");
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, "Unknown error");
    }
}
