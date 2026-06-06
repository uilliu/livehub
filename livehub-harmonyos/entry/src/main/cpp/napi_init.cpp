#include <napi/native_api.h>
#include <hilog/log.h>

extern napi_value InitLiveHubNative(napi_env env, napi_value exports);

static napi_module livehub_module = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = InitLiveHubNative,
    .nm_modname = "livehub_native",
    .nm_priv = nullptr,
    .reserved = {0}
};

extern "C" __attribute__((constructor)) void RegisterLiveHubModule() {
    napi_module_register(&livehub_module);
}
