#include <napi/native_api.h>
#include <hilog/log.h>
#include <string>
#include "livehub/test_data_provider.h"

static constexpr const char* TAG = "LiveHub";

napi_value CreateErrorResult(napi_env env, int32_t code, const std::string& message);
napi_value CreateSuccessResult(napi_env env, napi_value data);

napi_value GetTestData(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    size_t len = 0;
    napi_get_value_string_utf8(env, args[0], nullptr, 0, &len);
    std::string name(len, '\0');
    napi_get_value_string_utf8(env, args[0], &name[0], len + 1, &len);

    std::string output_dir;
    if (argc >= 2) {
        napi_valuetype type;
        napi_typeof(env, args[1], &type);
        if (type == napi_string) {
            size_t dlen = 0;
            napi_get_value_string_utf8(env, args[1], nullptr, 0, &dlen);
            output_dir.resize(dlen);
            napi_get_value_string_utf8(env, args[1], &output_dir[0], dlen + 1, &dlen);
        }
    }

    if (output_dir.empty()) {
        output_dir = "/data/local/tmp/livehub_test";
    }

    try {
        if (name == "huawei_single") {
            auto result = livehub::generateHuaweiSingleTestData(output_dir);
            if (!result.has_value()) {
                OH_LOG_ERROR(LOG_APP, "LiveHub: generateHuaweiSingleTestData failed");
                return CreateErrorResult(env, result.err().code(), result.err().what());
            }
            auto& set = result.value();
            napi_value data;
            napi_create_object(env, &data);

            napi_value img_val;
            napi_create_string_utf8(env, set.image_path.c_str(), set.image_path.size(), &img_val);
            napi_set_named_property(env, data, "imagePath", img_val);

            napi_value vid_val;
            napi_create_string_utf8(env, set.video_path.c_str(), set.video_path.size(), &vid_val);
            napi_set_named_property(env, data, "videoPath", vid_val);

            return CreateSuccessResult(env, data);

        } else if (name == "huawei_dual") {
            auto result = livehub::generateHuaweiDualTestData(output_dir);
            if (!result.has_value()) {
                OH_LOG_ERROR(LOG_APP, "LiveHub: generateHuaweiDualTestData failed");
                return CreateErrorResult(env, result.err().code(), result.err().what());
            }
            napi_value data;
            napi_create_string_utf8(env, result.value().c_str(), result.value().size(), &data);
            return CreateSuccessResult(env, data);

        } else if (name == "static") {
            auto result = livehub::generateStaticImageTestData(output_dir);
            if (!result.has_value()) {
                OH_LOG_ERROR(LOG_APP, "LiveHub: generateStaticImageTestData failed");
                return CreateErrorResult(env, result.err().code(), result.err().what());
            }
            napi_value data;
            napi_create_string_utf8(env, result.value().c_str(), result.value().size(), &data);
            return CreateSuccessResult(env, data);

        } else if (name == "google") {
            auto result = livehub::generateGoogleMotionPhotoTestData(output_dir);
            if (!result.has_value()) {
                OH_LOG_ERROR(LOG_APP, "LiveHub: generateGoogleMotionPhotoTestData failed");
                return CreateErrorResult(env, result.err().code(), result.err().what());
            }
            napi_value data;
            napi_create_string_utf8(env, result.value().c_str(), result.value().size(), &data);
            return CreateSuccessResult(env, data);

        } else {
            OH_LOG_ERROR(LOG_APP, "LiveHub: unknown test data name: %{public}s", name.c_str());
            return CreateErrorResult(env, livehub::ERR_INVALID_PARAMETER, "unknown test data name: " + name);
        }

    } catch (const livehub::Error& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Error %{public}d: %{public}s", e.code(), e.what());
        return CreateErrorResult(env, e.code(), e.what());
    } catch (const std::exception& e) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: std::exception: %{public}s", e.what());
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, e.what());
    } catch (...) {
        OH_LOG_ERROR(LOG_APP, "LiveHub: Unknown error in GetTestData");
        return CreateErrorResult(env, livehub::ERR_UNKNOWN, "Unknown error");
    }
}
