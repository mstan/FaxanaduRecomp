cmake_minimum_required(VERSION 3.20)
project(FaxanaduRecomp C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)

set(NESRECOMP_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/nesrecomp" CACHE PATH "NESRecomp engine checkout")

# nesrecomp/ and recomp-ui/ are git submodules (see .gitmodules); the pinned
# commits are the gitlinks recorded in this repo. Clone with --recursive, or run
# `git submodule update --init --recursive` after cloning.

set(NESRECOMP_ROM "" CACHE FILEPATH "Original ROM image (not distributed)")
set(NESRECOMP_CYCLE_SEEDS "${CMAKE_CURRENT_SOURCE_DIR}/cyc_seeds.txt" CACHE FILEPATH "Cycle coverage seeds")
set(NESRECOMP_HOST_COMPILER "" CACHE FILEPATH "Optional prebuilt host compiler")
if(NOT EXISTS "${NESRECOMP_ROM}")
    message(FATAL_ERROR "Set NESRECOMP_ROM to the original Faxanadu ROM")
endif()
find_package(Python3 3.11 REQUIRED COMPONENTS Interpreter)
execute_process(COMMAND "${Python3_EXECUTABLE}" "${NESRECOMP_ROOT}/tools/verify_usa_rom.py"
    --rom "${NESRECOMP_ROM}" --crc 57DD23D1 --mapper 1 --title "Faxanadu"
    RESULT_VARIABLE _usa_rom_result)
if(NOT _usa_rom_result EQUAL 0)
    message(FATAL_ERROR "The North American ROM profile is required for this build")
endif()
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
    "${NESRECOMP_ROOT}/tools/verify_usa_rom.py" "${NESRECOMP_ROM}")
include("${NESRECOMP_ROOT}/runner/cyc/project.cmake")
nesrecomp_add_cycle_game(FaxanaduRecomp
    ROM "${NESRECOMP_ROM}"
    GAME_CONFIG "${CMAKE_CURRENT_SOURCE_DIR}/game.toml"
    RECOMPILER "${NESRECOMP_HOST_COMPILER}"
    SEED_FILE "${NESRECOMP_CYCLE_SEEDS}"
    HOST_EXTRAS "${CMAKE_CURRENT_SOURCE_DIR}/cyc_extras.c" fax_world.c
        mods/zelda2/link_controller.c mods/zelda2/fax_link.c mods/zelda2/link_assets.c
    GAME_ID "faxanadu-usa"
    PLAYERS 1 REGION NTSC PASSWORD_SAVE "faxanadu.srm" PASSWORD_SAVE_LABEL "Mantra"
    BOXART "${CMAKE_CURRENT_SOURCE_DIR}/boxart.tga")
nesrecomp_add_cycle_components(FaxanaduRecomp foreign_controller mod_audio chr_override)
target_sources(FaxanaduRecomp PRIVATE override_text.c)
target_include_directories(FaxanaduRecomp PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
target_compile_definitions(FaxanaduRecomp PRIVATE CYC_CONTENT_TOOLS)
add_custom_command(TARGET FaxanaduRecomp POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${CMAKE_CURRENT_SOURCE_DIR}/mods/preloaded" "$<TARGET_FILE_DIR:FaxanaduRecomp>/mods"
    COMMAND "${Python3_EXECUTABLE}" "${CMAKE_CURRENT_SOURCE_DIR}/tools/package_link_mod.py"
        --out "$<TARGET_FILE_DIR:FaxanaduRecomp>/Play-as-Link.nesmod")
