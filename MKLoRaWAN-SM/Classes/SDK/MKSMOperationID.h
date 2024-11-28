
typedef NS_ENUM(NSInteger, mk_sm_taskOperationID) {
    mk_sm_defaultTaskOperationID,
    
#pragma mark - Read
    mk_sm_taskReadDeviceModelOperation,        //读取产品型号
    mk_sm_taskReadFirmwareOperation,           //读取固件版本
    mk_sm_taskReadHardwareOperation,           //读取硬件类型
    mk_sm_taskReadSoftwareOperation,           //读取软件版本
    mk_sm_taskReadManufacturerOperation,       //读取厂商信息
    mk_sm_taskReadDeviceTypeOperation,         //读取产品类型
    
#pragma mark - 系统参数读取
    mk_sm_taskReadTimeZoneOperation,            //读取时区
    mk_sm_taskReadMacAddressOperation,              //读取mac地址
    mk_sm_taskReadSelftestStatusOperation,          //读取自检故障原因
    mk_sm_taskReadPCBAStatusOperation,              //读取产测状态
    mk_sm_taskReadBatteryVoltageOperation,          //读取电池电量
    mk_sm_taskReadShutdownPayloadStatusOperation,   //读取关机信息上报状态
    mk_sm_taskReadLowPowerPayloadStatusOperation,   //读取低电触发心跳开关状态
    mk_sm_taskReadHeartbeatIntervalOperation,   //读取设备心跳间隔
    mk_sm_taskReadParkingDetectionPackageOperation,        //读取停车检测包上报类型
    mk_sm_taskReadBlePositioningTimeoutOperation,   //读取蓝牙定位超时时间
    mk_sm_taskReadBlePositioningNumberOfMacOperation,   //读取蓝牙定位成功MAC数量
    mk_sm_taskReadCalibrationStatusOperation,           //读取无车校准状态
    mk_sm_taskReadSlaveSystemInfoOperation,             //读取从机版本

#pragma mark - 蓝牙参数读取
    mk_sm_taskReadConnectationNeedPasswordOperation,    //读取连接是否需要密码
    mk_sm_taskReadPasswordOperation,                    //读取连接密码
    mk_sm_taskReadBroadcastTimeoutOperation,            //读取蓝牙广播超时时间
    mk_sm_taskReadTxPowerOperation,                     //读取蓝牙TX Power
    mk_sm_taskReadDeviceNameOperation,                  //读取广播名称
    mk_sm_taskReadAdvIntervalOperation,                 //读取广播间隔
    
#pragma mark - 车位检测功能参数
    mk_sm_taskReadParkingPartStatusOperation,               //读取从机工作状态
    mk_sm_taskReadParkingDetectionSensitivityOperation,     //读取停车检测灵敏度
    mk_sm_taskReadParkingDetectionAlogorithmsOperation,     //读取停车检测模式
    mk_sm_taskReadParkingDetectionCycleOperation,           //读取停车检测周期
    mk_sm_taskReadParkingDetectionConfirmationDurationOperation,     //读取停车检测确认周期
    mk_sm_taskReadParkingDetectionThresholdOperation,       //读取停车检测阈值
    mk_sm_taskReadParkingSlotTypeOperation,                 //读取车位类型
    mk_sm_taskReadSelfCalibrationSwitchOperation,           //读取自校准功能开关
    mk_sm_taskReadSelfCalibrationTriggerValueOperation,     //读取自校准触发值
    mk_sm_taskReadSelfCalibrationDelayTimeOperation,        //读取自校准延时采样时间
    mk_sm_taskReadParkingSystemLogsOperation,               //读取从机日志开关
    
#pragma mark - 蓝牙扫描过滤参数读取
    mk_sm_taskReadScanningPHYTypeOperation,             //读取蓝牙扫描PHY选择
    mk_sm_taskReadRssiFilterValueOperation,             //读取RSSI过滤规则
    mk_sm_taskReadFilterRelationshipOperation,          //读取广播内容过滤逻辑
    mk_sm_taskReadFilterByMacPreciseMatchOperation, //读取精准过滤MAC开关
    mk_sm_taskReadFilterByMacReverseFilterOperation,    //读取反向过滤MAC开关
    mk_sm_taskReadFilterMACAddressListOperation,        //读取MAC过滤列表
    mk_sm_taskReadFilterByAdvNamePreciseMatchOperation, //读取精准过滤ADV Name开关
    mk_sm_taskReadFilterByAdvNameReverseFilterOperation,    //读取反向过滤ADV Name开关
    mk_sm_taskReadFilterAdvNameListOperation,           //读取ADV Name过滤列表
    mk_sm_taskReadFilterTypeStatusOperation,            //读取过滤设备类型开关
    mk_sm_taskReadFilterByBeaconStatusOperation,        //读取iBeacon类型过滤开关
    mk_sm_taskReadFilterByBeaconMajorRangeOperation,    //读取iBeacon类型Major范围
    mk_sm_taskReadFilterByBeaconMinorRangeOperation,    //读取iBeacon类型Minor范围
    mk_sm_taskReadFilterByBeaconUUIDOperation,          //读取iBeacon类型UUID
    mk_sm_taskReadFilterByUIDStatusOperation,                //读取UID类型过滤开关
    mk_sm_taskReadFilterByUIDNamespaceIDOperation,           //读取UID类型过滤的Namespace ID
    mk_sm_taskReadFilterByUIDInstanceIDOperation,            //读取UID类型过滤的Instance ID
    mk_sm_taskReadFilterByURLStatusOperation,               //读取URL类型过滤开关
    mk_sm_taskReadFilterByURLContentOperation,              //读取URL过滤的内容
    mk_sm_taskReadFilterByTLMStatusOperation,               //读取TLM过滤开关
    mk_sm_taskReadFilterByTLMVersionOperation,              //读取TLM过滤类型
    mk_sm_taskReadFilterByBXPBeaconStatusOperation,      //读取BXP-iBeacon类型过滤开关
    mk_sm_taskReadFilterByBXPBeaconMajorRangeOperation,    //读取BXP-iBeacon类型Major范围
    mk_sm_taskReadFilterByBXPBeaconMinorRangeOperation,    //读取BXP-iBeacon类型Minor范围
    mk_sm_taskReadFilterByBXPBeaconUUIDOperation,          //读取BXP-iBeacon类型UUID
    mk_sm_taskReadBXPButtonFilterStatusOperation,           //读取BXP-Button过滤条件开关
    mk_sm_taskReadBXPButtonAlarmFilterStatusOperation,      //读取BXP-Button报警过滤开关
    mk_sm_taskReadFilterByBXPTagIDStatusOperation,         //读取BXP-TagID类型开关
    mk_sm_taskReadPreciseMatchTagIDStatusOperation,        //读取BXP-TagID类型精准过滤tagID开关
    mk_sm_taskReadReverseFilterTagIDStatusOperation,    //读取读取BXP-TagID类型反向过滤tagID开关
    mk_sm_taskReadFilterBXPTagIDListOperation,             //读取BXP-TagID过滤规则
    mk_sm_taskReadFilterByPirStatusOperation,           //读取PIR过滤开关
    mk_sm_taskReadFilterByPirDetectionStatusOperation,  //读取PIR设备过滤sensor_detection_status
    mk_sm_taskReadFilterByPirSensorSensitivityOperation,    //读取PIR设备过滤sensor_sensitivity
    mk_sm_taskReadFilterByPirDoorStatusOperation,           //读取PIR设备过滤door_status
    mk_sm_taskReadFilterByPirDelayResponseStatusOperation,  //读取PIR设备过滤delay_response_status
    mk_sm_taskReadFilterByPirMajorRangeOperation,           //读取PIR设备Major过滤范围
    mk_sm_taskReadFilterByPirMinorRangeOperation,           //读取PIR设备Minor过滤范围
    mk_sm_taskReadFilterByOtherStatusOperation,         //读取Other过滤条件开关
    mk_sm_taskReadFilterByOtherRelationshipOperation,   //读取Other过滤条件的逻辑关系
    mk_sm_taskReadFilterByOtherConditionsOperation,     //读取Other的过滤条件列表
    
#pragma mark - 设备控制参数配置
    mk_sm_taskPowerOffOperation,                        //关机
    mk_sm_taskRestartDeviceOperation,                   //配置设备重新入网
    mk_sm_taskFactoryResetOperation,                    //设备恢复出厂设置
    mk_sm_taskConfigDeviceTimeOperation,                //配置时间戳
    mk_sm_taskConfigTimeZoneOperation,                  //配置时区
    mk_sm_taskConfigShutdownPayloadStatusOperation,     //配置关机信息上报状态
    mk_sm_taskConfigLowPowerPayloadStatusOperation,     //配置低电触发心跳开关状态
    mk_sm_taskConfigHeartbeatIntervalOperation,         //配置设备心跳间隔
    mk_sm_taskConfigParkingDetectionPackageOperation,  //配置停车检测包上报类型
    mk_sm_taskConfigBlePositioningTimeoutOperation,     //配置蓝牙定位超时时间
    mk_sm_taskConfigBlePositioningNumberOfMacOperation,     //配置蓝牙定位mac数量

#pragma mark - 蓝牙参数配置
    mk_sm_taskConfigNeedPasswordOperation,              //配置是否需要连接密码
    mk_sm_taskConfigPasswordOperation,                  //配置连接密码
    mk_sm_taskConfigBroadcastTimeoutOperation,          //配置蓝牙广播超时时间
    mk_sm_taskConfigTxPowerOperation,                   //配置蓝牙TX Power
    mk_sm_taskConfigDeviceNameOperation,                //配置蓝牙广播名称
    mk_sm_taskConfigAdvIntervalOperation,               //配置蓝牙广播间隔
    
#pragma mark - 车位检测功能参数
    mk_sm_taskNoParkingCalibrationOperation,            //无车校准
    mk_sm_taskReadParkingDetectionTimesOperation,       //读取触发停车检测次数
    mk_sm_taskConfigParkingDetectionSensitivityOperation,   //配置停车检测灵敏度
    mk_sm_taskConfigParkingDetectionAlogorithmsOperation,   //配置停车检测模式
    mk_sm_taskConfigParkingDetectionCycleOperation,         //配置停车检测周期
    mk_sm_taskConfigParkingDetectionConfirmationDurationOperation,       //配置停车检测确认周期
    mk_sm_taskConfigParkingDetectionThresholdOperation,     //配置停车检测阈值
    mk_sm_taskConfigParkingSlotTypeOperation,               //配置车位类型
    mk_sm_taskConfigSelfCalibrationSwitchOperation,         //配置自校准功能开关
    mk_sm_taskConfigSelfCalibrationTriggerValueOperation,   //配置自校准触发值
    mk_sm_taskConfigSelfCalibrationDelayTimeOperation,      //配置自校准延时采样时间
    mk_sm_taskConfigParkingSystemLogsOperation,             //配置从机日志开关
    
#pragma mark - 蓝牙扫描过滤参数配置
    mk_sm_taskConfigRssiFilterValueOperation,           //配置rssi过滤规则
    mk_sm_taskConfigFilterRelationshipOperation,        //配置广播内容过滤逻辑
    mk_sm_taskConfigFilterByMacPreciseMatchOperation,   //配置精准过滤MAC开关
    mk_sm_taskConfigFilterByMacReverseFilterOperation,  //配置反向过滤MAC开关
    mk_sm_taskConfigFilterMACAddressListOperation,      //配置MAC过滤规则
    mk_sm_taskConfigFilterByAdvNamePreciseMatchOperation,   //配置精准过滤Adv Name开关
    mk_sm_taskConfigFilterByAdvNameReverseFilterOperation,  //配置反向过滤Adv Name开关
    mk_sm_taskConfigFilterAdvNameListOperation,             //配置Adv Name过滤规则
    mk_sm_taskConfigFilterByBeaconStatusOperation,          //配置iBeacon类型过滤开关
    mk_sm_taskConfigFilterByBeaconMajorOperation,           //配置iBeacon类型过滤的Major范围
    mk_sm_taskConfigFilterByBeaconMinorOperation,           //配置iBeacon类型过滤的Minor范围
    mk_sm_taskConfigFilterByBeaconUUIDOperation,            //配置iBeacon类型过滤的UUID
    mk_sm_taskConfigFilterByUIDStatusOperation,                 //配置UID类型过滤的开关状态
    mk_sm_taskConfigFilterByUIDNamespaceIDOperation,            //配置UID类型过滤的Namespace ID
    mk_sm_taskConfigFilterByUIDInstanceIDOperation,             //配置UID类型过滤的Instance ID
    mk_sm_taskConfigFilterByURLStatusOperation,                 //配置URL类型过滤的开关状态
    mk_sm_taskConfigFilterByURLContentOperation,                //配置URL类型过滤的内容
    mk_sm_taskConfigFilterByTLMStatusOperation,                 //配置TLM过滤开关
    mk_sm_taskConfigFilterByTLMVersionOperation,                //配置TLM过滤数据类型
    mk_sm_taskConfigFilterByBXPBeaconStatusOperation,          //配置BXP-iBeacon类型过滤开关
    mk_sm_taskConfigFilterByBXPBeaconMajorOperation,           //配置BXP-iBeacon类型过滤的Major范围
    mk_sm_taskConfigFilterByBXPBeaconMinorOperation,           //配置BXP-iBeacon类型过滤的Minor范围
    mk_sm_taskConfigFilterByBXPBeaconUUIDOperation,            //配置BXP-iBeacon类型过滤的UUID
    mk_sm_taskConfigFilterByBXPDeviceInfoStatusOperation,       //配置BXP-DeviceInfo过滤开关
    mk_sm_taskConfigBXPAccFilterStatusOperation,            //配置BeaconX Pro-ACC设备过滤开关
    mk_sm_taskConfigBXPTHFilterStatusOperation,             //配置BeaconX Pro-TH设备过滤开关
    mk_sm_taskConfigFilterByBXPButtonStatusOperation,           //配置BXP-Button过滤开关
    mk_sm_taskConfigFilterByBXPButtonAlarmStatusOperation,      //配置BXP-Button类型过滤内容
    mk_sm_taskConfigFilterByBXPTagIDStatusOperation,            //配置BXP-TagID类型过滤开关
    mk_sm_taskConfigPreciseMatchTagIDStatusOperation,           //配置BXP-TagID类型精准过滤Tag-ID开关
    mk_sm_taskConfigReverseFilterTagIDStatusOperation,          //配置BXP-TagID类型反向过滤Tag-ID开关
    mk_sm_taskConfigFilterBXPTagIDListOperation,                //配置BXP-TagID过滤规则
    mk_sm_taskConfigFilterByPirStatusOperation,             //配置PIR设备过滤开关
    mk_sm_taskConfigFilterByPirDetectionStatusOperation,    //配置PIR设备过滤sensor_detection_status
    mk_sm_taskConfigFilterByPirSensorSensitivityOperation,  //配置PIR设备过滤sensor_sensitivity
    mk_sm_taskConfigFilterByPirDoorStatusOperation,         //配置PIR设备过滤door_status
    mk_sm_taskConfigFilterByPirDelayResponseStatusOperation,    //配置PIR设备过滤delay_response_status
    mk_sm_taskConfigFilterByPirMajorOperation,                  //配置PIR设备Major过滤范围
    mk_sm_taskConfigFilterByPirMinorOperation,                  //配置PIR设备Minor过滤范围
    mk_sm_taskConfigFilterByOtherStatusOperation,           //配置Other过滤关系开关
    mk_sm_taskConfigFilterByOtherRelationshipOperation,     //配置Other过滤条件逻辑关系
    mk_sm_taskConfigFilterByOtherConditionsOperation,       //配置Other过滤条件列表
    


#pragma mark - 密码特征
    mk_sm_connectPasswordOperation,             //连接设备时候发送密码
    
#pragma mark - 设备LoRa参数读取
    mk_sm_taskReadLorawanNetworkStatusOperation,    //读取LoRaWAN网络状态
    mk_sm_taskReadLorawanRegionOperation,           //读取LoRaWAN频段
    mk_sm_taskReadLorawanModemOperation,            //读取LoRaWAN入网类型
    mk_sm_taskReadLorawanDEVEUIOperation,           //读取LoRaWAN DEVEUI
    mk_sm_taskReadLorawanAPPEUIOperation,           //读取LoRaWAN APPEUI
    mk_sm_taskReadLorawanAPPKEYOperation,           //读取LoRaWAN APPKEY
    mk_sm_taskReadLorawanDEVADDROperation,          //读取LoRaWAN DEVADDR
    mk_sm_taskReadLorawanAPPSKEYOperation,          //读取LoRaWAN APPSKEY
    mk_sm_taskReadLorawanNWKSKEYOperation,          //读取LoRaWAN NWKSKEY
    mk_sm_taskReadLorawanCHOperation,               //读取LoRaWAN CH
    mk_sm_taskReadLorawanDROperation,               //读取LoRaWAN DR
    mk_sm_taskReadLorawanUplinkStrategyOperation,   //读取LoRaWAN数据发送策略
    mk_sm_taskReadLorawanDutyCycleStatusOperation,  //读取dutycyle
    mk_sm_taskReadLorawanADRACKLimitOperation,              //读取ADR_ACK_LIMIT
    mk_sm_taskReadLorawanADRACKDelayOperation,              //读取ADR_ACK_DELAY
    mk_sm_taskReadLorawanDevTimeSyncIntervalOperation,  //读取同步时间同步间隔
    mk_sm_taskReadLorawanNetworkCheckIntervalOperation, //读取网络确认间隔
    mk_sm_taskReadHeartbeatPayloadDataOperation,        //读取心跳数据包上行配置
    mk_sm_taskReadParkingInfoPayloadDataOperation,       //车位信息包上行配置
    mk_sm_taskReadBeaconPayloadDataOperation,         //读取车位Beacon信息包上行配置
    mk_sm_taskReadLowPowerPayloadDataOperation,         //读取低电状态数据包上行配置
    mk_sm_taskReadShutDownPayloadDataOperation,      //读取关机信息包上行配置
    mk_sm_taskReadEventPayloadDataOperation,            //读取事件信息包上行配置
    
#pragma mark - 设备LoRa参数配置
    mk_sm_taskConfigRegionOperation,                    //配置LoRaWAN的region
    mk_sm_taskConfigModemOperation,                     //配置LoRaWAN的入网类型
    mk_sm_taskConfigDEVEUIOperation,                    //配置LoRaWAN的devEUI
    mk_sm_taskConfigAPPEUIOperation,                    //配置LoRaWAN的appEUI
    mk_sm_taskConfigAPPKEYOperation,                    //配置LoRaWAN的appKey
    mk_sm_taskConfigDEVADDROperation,                   //配置LoRaWAN的DevAddr
    mk_sm_taskConfigAPPSKEYOperation,                   //配置LoRaWAN的APPSKEY
    mk_sm_taskConfigNWKSKEYOperation,                   //配置LoRaWAN的NwkSKey
    mk_sm_taskConfigCHValueOperation,                   //配置LoRaWAN的CH值
    mk_sm_taskConfigDRValueOperation,                   //配置LoRaWAN的DR值
    mk_sm_taskConfigUplinkStrategyOperation,            //配置LoRaWAN数据发送策略
    mk_sm_taskConfigDutyCycleStatusOperation,           //配置LoRaWAN的duty cycle
    mk_sm_taskConfigLorawanADRACKLimitOperation,        //配置ADR_ACK_LIMIT
    mk_sm_taskConfigLorawanADRACKDelayOperation,        //配置ADR_ACK_DELAY
    mk_sm_taskConfigTimeSyncIntervalOperation,          //配置LoRaWAN的同步指令间隔
    mk_sm_taskConfigNetworkCheckIntervalOperation,      //配置LoRaWAN的LinkCheckReq间隔
    mk_sm_taskConfigHeartbeatPayloadOperation,          //配置心跳数据包上行参数
    mk_sm_taskConfigParkingInfoPayloadOperation,         //配置车位信息包上行参数
    mk_sm_taskConfigBeaconPayloadOperation,           //配置车位Beacon信息包上行参数
    mk_sm_taskConfigLowPowerPayloadOperation,           //配置低电状态数据包上行参数
    mk_sm_taskConfigShutDownPayloadOperation,        //配置关机信息包上行参数
    mk_sm_taskConfigEventPayloadOperation,              //配置事件信息包上行参数
    
#pragma mark - 从机固件升级
    mk_sm_taskSlaveStartUpdateOperation,            //触发从机固件升级
    mk_sm_taskSendSlaveUpdateFileDataOperation,     //从机固件数据包
};
