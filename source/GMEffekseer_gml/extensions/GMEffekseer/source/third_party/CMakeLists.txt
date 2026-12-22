cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: Effekseer's C++ runtime 1.80.8 (MIT), as tools/vendor.sh takes it from the official release, unchanged.
#  - the runtime, the common renderer, Direct3D 11 on Windows, OpenGL / OpenGL ES everywhere else, stb_image.
#  - an OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb the
#    static libraries they link.
#  - left out: sound players (GML plays the sounds), Effekseer's network link to its editor, Vulkan, Metal, Direct3D 9 / 12.
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)
set(EFK "${CMAKE_CURRENT_LIST_DIR}/effekseer")

set(_IOS OFF)
if(APPLE AND CMAKE_OSX_SYSROOT MATCHES "iphone")
  set(_IOS ON)
endif()

# what Effekseer's headers have to be told: the same for Effekseer and for our code
set(_EFK_DEFINES $<$<NOT:$<CONFIG:Debug>>:NDEBUG>)
if(WIN32)
  list(APPEND _EFK_DEFINES _CRT_SECURE_NO_WARNINGS NOMINMAX WIN32_LEAN_AND_MEAN)
elseif(ANDROID OR _IOS)
  list(APPEND _EFK_DEFINES __EFFEKSEER_RENDERER_GLES3__)
endif()

file(GLOB_RECURSE _SRC CONFIGURE_DEPENDS
  "${EFK}/Effekseer/*.cpp"
  "${EFK}/EffekseerRendererCommon/*.cpp"
  "${EFK}/EffekseerMaterialCompiler/Common/*.cpp")
if(WIN32)
  file(GLOB_RECURSE _R CONFIGURE_DEPENDS "${EFK}/EffekseerRendererDX11/*.cpp" "${EFK}/EffekseerMaterialCompiler/HLSLGenerator/*.cpp" "${EFK}/EffekseerMaterialCompiler/DirectX11/*.cpp")
else()
  file(GLOB_RECURSE _R CONFIGURE_DEPENDS "${EFK}/EffekseerRendererGL/*.cpp" "${EFK}/EffekseerMaterialCompiler/GLSLGenerator/*.cpp" "${EFK}/EffekseerMaterialCompiler/OpenGL/*.cpp")
endif()
list(APPEND _SRC ${_R})
list(FILTER _SRC EXCLUDE REGEX "/Effekseer/Network/")

set(_INCLUDES "${EFK}/Effekseer" "${EFK}/EffekseerRendererCommon" "${EFK}/3rdParty/stb_effekseer" "${EFK}")
if(WIN32)
  list(APPEND _INCLUDES "${EFK}/EffekseerRendererDX11")
else()
  list(APPEND _INCLUDES "${EFK}/EffekseerRendererGL")
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
add_library(tp_effekseer OBJECT ${_SRC})
target_include_directories(tp_effekseer PRIVATE ${_INCLUDES})
target_compile_definitions(tp_effekseer PRIVATE ${_EFK_DEFINES})
set_target_properties(tp_effekseer PROPERTIES POSITION_INDEPENDENT_CODE ON CXX_STANDARD 17 CXX_STANDARD_REQUIRED ON)
if(MSVC)
  target_compile_options(tp_effekseer PRIVATE /W0 /O2 /Gy /bigobj /MP4 /utf-8 /Zc:__cplusplus /experimental:deterministic "/pathmap:${CMAKE_SOURCE_DIR}=.")
else()
  target_compile_options(tp_effekseer PRIVATE -w -O2 -ffunction-sections -fdata-sections "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=.")
endif()
if(_IOS)
  set_target_properties(tp_effekseer PROPERTIES C_VISIBILITY_PRESET hidden CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON)
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_effekseer>)

target_compile_definitions(ext_third_party INTERFACE ${_EFK_DEFINES})
target_include_directories(ext_third_party SYSTEM INTERFACE ${_INCLUDES})
if(WIN32)
  target_link_libraries(ext_third_party INTERFACE d3d11 d3dcompiler)
elseif(ANDROID)
  target_link_libraries(ext_third_party INTERFACE EGL GLESv3 log android)
elseif(_IOS)
  target_link_libraries(ext_third_party INTERFACE "-framework OpenGLES" "-framework Foundation")
elseif(APPLE)
  target_link_libraries(ext_third_party INTERFACE "-framework OpenGL")
else()
  target_link_libraries(ext_third_party INTERFACE GL m pthread dl)
endif()
