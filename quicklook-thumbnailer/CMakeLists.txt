cmake_minimum_required(VERSION 3.20)
project(quicklookthumbnail VERSION 0.1.0 LANGUAGES CXX OBJCXX)

find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)

find_package(Qt6 REQUIRED COMPONENTS Core Gui)
find_package(KF6 REQUIRED COMPONENTS KIO CoreAddons)

kcoreaddons_add_plugin(quicklookthumbnail
    SOURCES quicklookcreator.cpp quicklookcreator.h quicklook.mm quicklook.h
    INSTALL_NAMESPACE "kf6/thumbcreator")

set_source_files_properties(quicklook.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")

target_link_libraries(quicklookthumbnail PRIVATE
    KF6::KIOGui
    Qt6::Gui
    "-framework Foundation"
    "-framework CoreGraphics"
    "-framework QuickLookThumbnailing")
