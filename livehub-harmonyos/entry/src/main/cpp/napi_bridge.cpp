#include <napi/native_api.h>
#include <hilog/log.h>
#include <string>

static constexpr const char* TAG = "LiveHub";

napi_value CreateErrorResult(napi_env env, int32_t code, const std::string& message) {
    napi_value result;
    napi_create_object(env, &result);

    napi_value code_val;
    napi_create_int32(env, code, &code_val);
    napi_set_named_property(env, result, "code", code_val);

    napi_value msg_val;
    napi_create_string_utf8(env, message.c_str(), message.size(), &msg_val);
    napi_set_named_property(env, result, "message", msg_val);

    return result;
}

napi_value CreateSuccessResult(napi_env env, napi_value data) {
    napi_value result;
    napi_create_object(env, &result);

    napi_value code_val;
    napi_create_int32(env, 0, &code_val);
    napi_set_named_property(env, result, "code", code_val);

    napi_value msg_val;
    napi_create_string_utf8(env, "success", 7, &msg_val);
    napi_set_named_property(env, result, "message", msg_val);

    napi_set_named_property(env, result, "data", data);

    return result;
}

extern napi_value GetTestData(napi_env env, napi_callback_info info);

extern napi_value DetectFormat(napi_env env, napi_callback_info info);
extern napi_value ConvertTo(napi_env env, napi_callback_info info);

extern napi_value InitLiveHubNative(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        { "detectFormat", nullptr, DetectFormat, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "convertTo", nullptr, ConvertTo, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "getTestData", nullptr, GetTestData, nullptr, nullptr, nullptr, napi_default, nullptr },
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
