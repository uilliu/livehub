#include <napi/native_api.h>
#include <hilog/log.h>
#include "livehub/detector.h"

static constexpr const char* TAG = "LiveHub";

napi_value CreateErrorResult(napi_env env, int32_t code, const std::string& message);
napi_value CreateSuccessResult(napi_env env, napi_value data);

napi_value DetectFormat(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    size_t len = 0;
    napi_get_value_string_utf8(env, args[0], nullptr, 0, &len);
    std::string imagePath(len, '\0');
    napi_get_value_string_utf8(env, args[0], &imagePath[0], len + 1, &len);

    std::string videoPath;
    if (argc >= 2) {
        napi_valuetype type;
        napi_typeof(env, args[1], &type);
        if (type == napi_string) {
            size_t vlen = 0;
            napi_get_value_string_utf8(env, args[1], nullptr, 0, &vlen);
            videoPath.resize(vlen);
            napi_get_value_string_utf8(env, args[1], &videoPath[0], vlen + 1, &vlen);
        }
    }

    try {
        auto result = livehub::detectFormat(imagePath, videoPath);
        if (!result.has_value()) {
            OH_LOG_ERROR(LOG_APP, "LiveHub: detectFormat failed: %{public}d", result.err().code());
            return CreateErrorResult(env, result.err().code(), result.err().what());
        }

        auto& det = result.value();
        napi_value data;
        napi_create_object(env, &data);

        napi_value format_val;
        napi_create_int32(env, static_cast<int32_t>(det.format), &format_val);
        napi_set_named_property(env, data, "format", format_val);

        napi_value file_mode_val;
        napi_create_int32(env, static_cast<int32_t>(det.file_mode), &file_mode_val);
        napi_set_named_property(env, data, "fileMode", file_mode_val);

        napi_value img_val;
        napi_create_string_utf8(env, det.image_path.c_str(), det.image_path.size(), &img_val);
        napi_set_named_property(env, data, "imagePath", img_val);

        if (!det.video_path.empty()) {
            napi_value vid_val;
            napi_create_string_utf8(env, det.video_path.c_str(), det.video_path.size(), &vid_val);
            napi_set_named_property(env, data, "videoPath", vid_val);
        }

        napi_value offset_val;
        napi_create_int64(env, det.video_offset, &offset_val);
        napi_set_named_property(env, data, "videoOffset", offset_val);

        napi_value length_val;
        napi_create_int64(env, det.video_length, &length_val);
        napi_set_named_property(env, data, "videoLength", length_val);

        return CreateSuccessResult(env, data);

    } catch (const livehub::Error& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Error %{public}d: %{public}s", e.code(), e.what());
        return CreateErrorResult(env, e.code(), e.what());
    } catch (const std::exception& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: std::exception: %{public}s", e.what());
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, e.what());
    } catch (...) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Unknown error in DetectFormat");
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, "Unknown error");
    }
}
