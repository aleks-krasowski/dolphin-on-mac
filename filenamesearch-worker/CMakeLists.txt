# Standalone build of KDE's filenamesearch KIO worker (kio-extras 26.08.3) for macOS.
# kio-extras skips this worker on Apple platforms and without D-Bus; on macOS the worker only
# uses D-Bus to load an optional kded module, and that call fails quietly.
cmake_minimum_required(VERSION 3.20)
project(kio_filenamesearch_macos LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(ECMQtDeclareLoggingCategory)

find_package(Qt6 REQUIRED COMPONENTS Core Network DBus)
find_package(KF6 REQUIRED COMPONENTS KIO I18n DBusAddons CoreAddons)

add_definitions(-DTRANSLATION_DOMAIN=\"kio6_filenamesearch\")

kcoreaddons_add_plugin(kio_filenamesearch INSTALL_NAMESPACE "kf6/kio")
target_sources(kio_filenamesearch PRIVATE kio_filenamesearch.cpp)

ecm_qt_declare_logging_category(kio_filenamesearch
    HEADER kio_filenamesearch_debug.h
    IDENTIFIER KIO_FILENAMESEARCH
    CATEGORY_NAME kf.kio.workers.filenamesearch
    DESCRIPTION "KIO filenamesearch")

target_link_libraries(kio_filenamesearch KF6::KIOCore KF6::DBusAddons KF6::I18n Qt6::Network Qt6::DBus)
