// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "MKLoRaWAN-SM",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(name: "MKLoRaWAN-SMSDK", targets: ["MKLoRaWAN-SMSDK"]),
        .library(name: "MKLoRaWAN-SM", targets: ["MKLoRaWAN-SM"]),
    ],
    dependencies: [
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseModuleLibrary.git", from: "2.2.19"),
        .package(url: "https://github.com/ccgus/fmdb.git", from: "2.7.0"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseBleModule.git", from: "1.1.6"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKCustomUIModule.git", from: "2.1.17"),
        .package(url: "git@120.27.8.241:MokoTest/MKIoTDM_iOS.git", from: "0.1.9"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKFilterPagesModule.git", from: "0.0.19"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/LoRaCommonModule.git", from: "0.1.59"),
    ],
    targets: [
        .target(
            name: "MKLoRaWAN-SMSDK",
            dependencies: ["MKBaseBleModule"],
            path: "MKLoRaWAN-SM/Classes/SDK",
            publicHeadersPath: ".",
            linkerSettings: [.linkedFramework("CoreBluetooth")]
        ),
        .target(
            name: "MKLoRaWAN-SM",
            dependencies: [
                "MKLoRaWAN-SMSDK",
                "MKBaseBleModule",
                "MKBaseModuleLibrary",
                "MKCustomUIModule",
                .product(name: "FMDB", package: "fmdb"),
                .product(name: "MKIotDMApp", package: "mkiotdm_ios"),
                "MKFilterPagesModule",
                .product(name: "MKLoRaCommonModule", package: "LoRaCommonModule"),
            ],
            path: "MKLoRaWAN-SM",
            exclude: ["Classes/SDK"],
            sources: ["Classes"],
            resources: [.process("Assets")],
            cSettings: [
                .headerSearchPath("Classes/CTMediator"),
                .headerSearchPath("Classes/ConnectModule"),
                .headerSearchPath("Classes/SDK"),
                .headerSearchPath("Classes/Target"),
                .headerSearchPath("Classes/DatabaseManager/SyncDatabase"),
                .headerSearchPath("Classes/Expand/MsgInfoCell"),
                .headerSearchPath("Classes/Expand/TextButtonCell"),
                .headerSearchPath("Classes/Expand/FilterCell/FilterBeaconCell"),
                .headerSearchPath("Classes/Expand/FilterCell/FilterByRawDataCell"),
                .headerSearchPath("Classes/Expand/FilterCell/FilterEditSectionHeaderView"),
                .headerSearchPath("Classes/Expand/FilterCell/FilterNormalTextFieldCell"),
                .headerSearchPath("Classes/Functions/BleSettingsPage/Controller"),
                .headerSearchPath("Classes/Functions/BleSettingsPage/Model"),
                .headerSearchPath("Classes/Functions/BleSettingsPage/View"),
                .headerSearchPath("Classes/Functions/DeviceInfoPage/Controller"),
                .headerSearchPath("Classes/Functions/DeviceInfoPage/Model"),
                .headerSearchPath("Classes/Functions/DeviceSettingPage/Controller"),
                .headerSearchPath("Classes/Functions/DeviceSettingPage/Model"),
                .headerSearchPath("Classes/Functions/GeneralPage/Controller"),
                .headerSearchPath("Classes/Functions/GeneralPage/Model"),
                .headerSearchPath("Classes/Functions/MessageTypePage/Controller"),
                .headerSearchPath("Classes/Functions/MessageTypePage/Model"),
                .headerSearchPath("Classes/Functions/OnOffSettingsPage/Controller"),
                .headerSearchPath("Classes/Functions/OnOffSettingsPage/Model"),
                .headerSearchPath("Classes/Functions/ParkAdvancedSettingsPage/Controller"),
                .headerSearchPath("Classes/Functions/ParkAdvancedSettingsPage/Model"),
                .headerSearchPath("Classes/Functions/ParkSettingsPage/Controller"),
                .headerSearchPath("Classes/Functions/ParkSettingsPage/Model"),
                .headerSearchPath("Classes/Functions/ScanPage/Controller"),
                .headerSearchPath("Classes/Functions/ScanPage/Model"),
                .headerSearchPath("Classes/Functions/ScanPage/View"),
                .headerSearchPath("Classes/Functions/SelftestPage/Controller"),
                .headerSearchPath("Classes/Functions/SelftestPage/Model"),
                .headerSearchPath("Classes/Functions/SelftestPage/View"),
                .headerSearchPath("Classes/Functions/SlaveUpdatePage/Controller"),
                .headerSearchPath("Classes/Functions/SlaveUpdatePage/Model"),
                .headerSearchPath("Classes/Functions/TabBarPage/Controller"),
                .headerSearchPath("Classes/Functions/TabBarPage/Model"),
            ],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("CoreBluetooth"),
            ]
        )
    ]
)
