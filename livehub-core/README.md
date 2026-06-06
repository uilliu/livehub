# livehub-core

Cross-platform C++ engine for motion photo format detection and conversion.

## Build

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
```

## Test

```bash
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Debug -DLIVEHUB_ENABLE_TESTS=ON
make -j$(nproc)
ctest --output-on-failure
```

## Phase 1 Scope

- Input: Huawei Moving Photo (single/dual framework)
- Output: Google Motion Photo
- No third-party dependencies
