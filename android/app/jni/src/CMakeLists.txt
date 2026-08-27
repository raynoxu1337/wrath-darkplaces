cmake_minimum_required(VERSION 3.12)

project(WRATHPLACES C)

# The actual DarkPlaces/Wrathplaces engine sources live at the repo root,
# four directories up from here (android/app/jni/src/).
get_filename_component(WRATH_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/../../../.." ABSOLUTE)

# ---------------------------------------------------------------------------
# Source list
#
# This mirrors makefile.inc's OBJ_COMMON + OBJ_MENU + OBJ_SDL object lists,
# translated to a client-only (non-dedicated-server) Android build:
#   - all Win32/WGL/GLX/macOS/legacy-audio backends are dropped
#   - CD audio uses the null backend (cd_sdl.c is an SDL1.2-only no-op on
#     SDL2 anyway; cd_null.c is the equivalent of building with DP_CDDA=disabled)
#   - video capture (cap_avi.c/cap_ogg.c) is left out; every call site is
#     guarded by CONFIG_VIDEO_CAPTURE, which is simply not defined below
#   - crypto-keygen-standalone.c is a separate offline tool, never part of
#     the client build
# ---------------------------------------------------------------------------

set(WRATH_COMMON_SOURCES
    bih.c
    crypto.c
    cl_collision.c
    cl_demo.c
    cl_dyntexture.c
    cl_input.c
    cl_main.c
    cl_parse.c
    cl_particles.c
    cl_screen.c
    cl_steam.c
    cl_video.c
    clvm_cmds.c
    cmd.c
    collision.c
    common.c
    console.c
    csprogs.c
    curves.c
    cvar.c
    dpsoftrast.c
    dpvsimpledecode.c
    filematch.c
    fractalnoise.c
    fs.c
    ft2.c
    utf8lib.c
    gl_backend.c
    gl_draw.c
    gl_rmain.c
    gl_rsurf.c
    gl_textures.c
    hmac.c
    host.c
    host_cmd.c
    image.c
    image_png.c
    jpeg.c
    keys.c
    lhnet.c
    libcurl.c
    mathlib.c
    matrixlib.c
    mdfour.c
    meshqueue.c
    mod_skeletal_animatevertices_sse.c
    mod_skeletal_animatevertices_generic.c
    model_alias.c
    model_brush.c
    model_shared.c
    model_sprite.c
    netconn.c
    nodegraph.c
    palette.c
    polygon.c
    portals.c
    protocol.c
    prvm_cmds.c
    prvm_edict.c
    prvm_exec.c
    r_explosion.c
    r_lerpanim.c
    r_lightning.c
    r_modules.c
    r_shadow.c
    r_sky.c
    r_sprites.c
    sbar.c
    sv_demo.c
    sv_main.c
    sv_move.c
    sv_phys.c
    sv_user.c
    svbsp.c
    svvm_cmds.c
    sys_shared.c
    vid_shared.c
    view.c
    wad.c
    world.c
    zone.c
)

set(WRATH_MENU_SOURCES
    menu.c
    mvm_cmds.c
)

set(WRATH_CD_SOURCES
    cd_shared.c
    cd_null.c
)

set(WRATH_SND_SOURCES
    snd_main.c
    snd_mem.c
    snd_mix.c
    snd_ogg.c
    snd_wav.c
    snd_sdl.c
)

set(WRATH_SDL_SOURCES
    builddate.c
    sys_sdl.c
    vid_sdl.c
    thread_sdl.c
)

set(WRATH_SOURCES
    ${WRATH_COMMON_SOURCES}
    ${WRATH_MENU_SOURCES}
    ${WRATH_CD_SOURCES}
    ${WRATH_SND_SOURCES}
    ${WRATH_SDL_SOURCES}
)

list(TRANSFORM WRATH_SOURCES PREPEND "${WRATH_ROOT}/")

add_library(main SHARED ${WRATH_SOURCES})

target_include_directories(main PRIVATE ${WRATH_ROOT})

target_compile_definitions(main PRIVATE
    USE_GLES2
    CONFIG_MENU
    CONFIG_CD
    _FILE_OFFSET_BITS=64
    __KERNEL_STRICT_NAMES
    # This build only ever ships WRATH, and SDL's Android Java glue passes no
    # argv by default (SDLActivity.getArguments() returns an empty array, and
    # argv[0] never contains "wrath"), so COM_InitGameType's normal
    # filename/cmdline detection (common.c:1486) would silently default to
    # plain Quake (gamedir "id1") instead of WRATH (gamedir "kp1"). Force it.
    FORCEGAME=\"wrath\"
)

# NOTE: quakedef.h forces LINK_TO_ZLIB / LINK_TO_LIBVORBIS /
# DP_FREETYPE_STATIC under __ANDROID__ (unlike every other platform, where
# these ride the dlopen-with-graceful-fallback path) -- so on Android these
# three need to actually be linked in as real libraries. libogg/libvorbis/
# freetype come from vcpkg (arm64-android triplet, static by default);
# zlib is provided by the NDK sysroot itself.
find_package(Freetype REQUIRED)
find_package(Ogg CONFIG REQUIRED)
find_package(Vorbis CONFIG REQUIRED)

# SDL2 is a CMake target created by add_subdirectory(SDL) in the parent
# CMakeLists.txt (android/app/jni/CMakeLists.txt), not a system library --
# link it directly by target name rather than via find_library().
find_library(ANDROID_LOG log)
find_library(ANDROID_LIB android)
find_library(GLES2_LIB GLESv2)
find_library(EGL_LIB EGL)
find_library(Z_LIB z)
find_library(M_LIB m)

target_link_libraries(main
    SDL2
    Freetype::Freetype
    Vorbis::vorbis
    Vorbis::vorbisfile
    Vorbis::vorbisenc
    Ogg::ogg
    ${ANDROID_LOG}
    ${ANDROID_LIB}
    ${GLES2_LIB}
    ${EGL_LIB}
    ${Z_LIB}
    ${M_LIB}
)
